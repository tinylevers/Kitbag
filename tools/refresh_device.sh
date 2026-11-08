#!/bin/zsh
# Builds Kitbag (optimised, Release) signed for your iPhone or iPad and installs it over Wi-Fi or a cable, so that the
# seven-day signature of a free Apple ID is renewed without touching Xcode. Run it by hand, or let a launchd agent run it
# (tools/install_refresh_agent.sh).
#
#   tools/refresh_device.sh            renew when the last install is older than 4 days (what the agent runs)
#   tools/refresh_device.sh --force    renew now
#   tools/refresh_device.sh --check    say when it last ran and whether the device answers; change nothing
#   tools/refresh_device.sh --device <name or id> [--force|--check]    the device to use, by its name or its identifier
#   tools/refresh_device.sh --all [--force|--check]    every paired iPhone and iPad, one after the other, each on its own date
#
# Which device: the one you name (--device, or KITBAG_DEVICE: the name as `xcrun devicectl list devices` shows it, or its
# identifier). With none named it uses the only paired iPhone or iPad. With more than one it does nothing but say which they
# are: it never picks one for you, so an iPad is never renewed instead of the iPhone. The date of the last install is kept
# for each device, because each one holds its own copy of the signature.
#
# It makes no sound and shows nothing: the result goes to ~/Library/Logs/KitbagRefresh.log (set KITBAG_NOTIFY=1 for a
# macOS notification as well). What it needs: the device paired with this Mac, awake, and your team in Config/Local.xcconfig.
# It works over the local network (pair it once for network use: Xcode > Window > Devices and Simulators > "Connect via
# network"; the device and the Mac on the same Wi-Fi) and over a USB cable, which needs no network: plug the device in, unlock
# it, and the script uses whichever the system finds. A
# signature only gets a new seven days when Xcode asks Apple for a new provisioning profile, and it only does that when
# the old one is gone, so the profile of this app is moved aside first (to the folder below, never deleted).
set -u

# The device to renew: its name as `xcrun devicectl list devices` shows it, or its identifier. Left empty, the only paired
# iPhone or iPad is used; with more than one, nothing is chosen (see above).
DEVICE="${KITBAG_DEVICE:-}"
BUNDLE_ID="dev.kosuke.kitbag"
MAX_AGE_DAYS="${KITBAG_MAX_AGE_DAYS:-4}"

ROOT="${0:A:h:h}"
STATE_DIR="$HOME/Library/Application Support/KitbagRefresh"
LAST_FILE=""   # set once the device is known: one file for each device
ASIDE_DIR="$STATE_DIR/old-profiles"
LOG="$HOME/Library/Logs/KitbagRefresh.log"
PROFILES="$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"
DERIVED="$ROOT/build/DerivedDevice"
APP="$DERIVED/Build/Products/Release-iphoneos/Kitbag.app"

mkdir -p "$STATE_DIR" "$ASIDE_DIR" "${LOG:h}"

log() { print -r -- "$(date '+%Y-%m-%d %H:%M:%S') $*" | tee -a "$LOG"; }
# Silent by default: everything goes to the log. KITBAG_NOTIFY=1 also shows a macOS notification for each result.
notify() {
  [[ "${KITBAG_NOTIFY:-0}" == 1 ]] || return 0
  /usr/bin/osascript -e "display notification \"$1\" with title \"Kitbag\"" >/dev/null 2>&1 || true
}

mode="due"
all=0
while (( $# )); do
  case "$1" in
    --force) mode="force" ;;
    --check) mode="check" ;;
    --all) all=1 ;;
    --device)
      [[ -n "${2:-}" ]] || { print -r -- "--device needs a name or an identifier" >&2; exit 2; }
      DEVICE="$2"
      shift
      ;;
    *) print "usage: ${0:t} [--device <name or id> | --all] [--force|--check]" >&2; exit 2 ;;
  esac
  shift
done
if (( all )) && [[ -n "$DEVICE" ]]; then
  print -r -- "--all and --device (or KITBAG_DEVICE) do not go together: name one device, or take them all." >&2
  exit 2
fi
now="$(date +%s)"
last=0
age_days=0

# What this Mac knows about the paired devices, narrowed to the one asked for. Prints "<udid> <state> <transport> <kind> <name>",
# where the state is "unavailable" when the device is asleep, away from this network and not plugged in, and
# "connected"/"disconnected" (both usable) when it can be reached, the transport is "wired" (a USB cable) or "localNetwork"
# (Wi-Fi), and the kind is iPhone or iPad. Exit status 0 for exactly one, 1 for none, 2 for several (the names are printed
# instead, "name (kind)" separated by "; "): the caller says which.
device_state() {
  local json="$(mktemp)"
  xcrun devicectl list devices --json-output "$json" >/dev/null 2>&1
  /usr/bin/python3 - "$json" "$DEVICE" <<'PY'
import json, sys
path, wanted = sys.argv[1], sys.argv[2]
try:
    devices = json.load(open(path))["result"]["devices"]
except Exception:
    sys.exit(1)
found = [d for d in devices
         if d.get("hardwareProperties", {}).get("reality") == "physical"
         and d.get("hardwareProperties", {}).get("deviceType") in ("iPhone", "iPad")]
def named(d):
    return d.get("deviceProperties", {}).get("name", "")
if wanted:
    found = [d for d in found
             if wanted in (named(d), d.get("hardwareProperties", {}).get("udid"), d.get("identifier"))]
if len(found) != 1:
    # Nothing paired (or none called that), or several and none chosen: the caller says which.
    print("; ".join(f"{named(d)} ({d['hardwareProperties']['deviceType']})" for d in found))
    sys.exit(2 if found else 1)
device = found[0]
connection = device.get("connectionProperties", {})
print(device["hardwareProperties"]["udid"], connection.get("tunnelState", "unavailable"),
      connection.get("transportType", "unknown"), device["hardwareProperties"]["deviceType"], named(device))
PY
  local code=$?
  rm -f "$json"
  return $code
}

# --all: each paired iPhone and iPad in turn, by running this script for it (so each has its own date, log lines and result).
if (( all )); then
  json="$(mktemp)"
  xcrun devicectl list devices --json-output "$json" >/dev/null 2>&1
  ids=("${(@f)$(/usr/bin/python3 - "$json" <<'PY'
import json, sys
try:
    devices = json.load(open(sys.argv[1]))["result"]["devices"]
except Exception:
    sys.exit(0)
for d in devices:
    h = d.get("hardwareProperties", {})
    if h.get("reality") == "physical" and h.get("deviceType") in ("iPhone", "iPad"):
        print(h["udid"])
PY
)}")
  rm -f "$json"
  if (( ${#ids} == 0 )) || [[ -z "${ids[1]}" ]]; then
    print "No paired iPhone or iPad was found."
    exit 1
  fi
  flag=()
  [[ "$mode" == "force" ]] && flag=(--force)
  [[ "$mode" == "check" ]] && flag=(--check)
  failures=0
  for id in "${ids[@]}"; do
    /bin/zsh "$0" --device "$id" "${flag[@]}" || failures=1
  done
  exit $failures
fi

# Asks the device something, which wakes the connection if it is merely idle.
poke() {
  [[ -n "${UDID:-}" ]] && xcrun devicectl device info details --device "$UDID" --timeout 20 >/dev/null 2>&1
  return 0
}

# Finds the device (see the top of this file): sets UDID, state, TRANSPORT, KIND, DEVICE_NAME and LAST_FILE, and returns 0.
# Returns 1 when there is none and 2 when there are several and none was named; CANDIDATES then holds their names.
resolve_device() {
  local line code
  line="$(device_state)"
  code=$?
  if (( code == 0 )); then
    read -r UDID state TRANSPORT KIND DEVICE_NAME <<<"$line"
    LAST_FILE="$STATE_DIR/last-install-$UDID"
    # Before there was one file for each device, there was one file, for the iPhone.
    if [[ ! -f "$LAST_FILE" && -f "$STATE_DIR/last-install" && "$KIND" == "iPhone" ]]; then
      cp "$STATE_DIR/last-install" "$LAST_FILE"
    fi
    last=0
    [[ -f "$LAST_FILE" ]] && last="$(<"$LAST_FILE")"
    age_days=$(( (now - last) / 86400 ))
  else
    CANDIDATES="$line"
  fi
  return $code
}

# Says why no device was chosen (a message for a person: the log, and a notification when asked for).
explain_no_device() { # <code>
  if (( $1 == 2 )) && [[ -n "$DEVICE" ]]; then
    print "More than one paired device matches \"$DEVICE\": $CANDIDATES. Use its identifier."
  elif (( $1 == 2 )); then
    print "More than one device is paired: $CANDIDATES. Say which to renew: tools/refresh_device.sh --device \"<name>\" (or KITBAG_DEVICE). Nothing was done."
  elif [[ -n "$DEVICE" ]]; then
    print "No paired iPhone or iPad is called, or has the identifier, \"$DEVICE\"."
  else
    print "No paired iPhone or iPad was found."
  fi
}

# Waits up to $1 seconds for the device to become usable; sets UDID and the rest. False when it does not.
wait_for_device() {
  local deadline=$(( $(date +%s) + $1 ))
  while true; do
    resolve_device || return 1
    poke  # wakes the connection if it is merely idle
    resolve_device || return 1
    [[ "$state" != "unavailable" ]] && return 0
    (( $(date +%s) >= deadline )) && return 1
    sleep 10
  done
}

# --check and a run that has to ask: ask, but only now and then when nobody is looking (the agent runs every hour).
ambiguous_notice() { # <code>
  local marker="$STATE_DIR/last-ambiguous-notice" message="$(explain_no_device $1)" seen=0
  [[ -f "$marker" ]] && seen="$(<"$marker")"
  if [[ "$mode" != "due" ]] || (( now - seen > 43200 )); then
    log "$message"
    notify "$message"
    print "$now" >"$marker"
  fi
}

if [[ "$mode" == "check" ]]; then
  if resolve_device; then
    if (( last == 0 )); then print "Never installed on $DEVICE_NAME by this script."; else print "Last install on $DEVICE_NAME: $(date -r "$last" '+%Y-%m-%d %H:%M') (${age_days} days ago)."; fi
    poke
    resolve_device
    how="over the local network"
    [[ "$TRANSPORT" == "wired" ]] && how="over a USB cable"
    if [[ "$state" == "unavailable" ]]; then
      print "The $KIND ($DEVICE_NAME) is unavailable: asleep, away from this Wi-Fi, or its pairing has lapsed. Plugging it in with a USB cable and unlocking it also works."
    else
      print "The $KIND ($DEVICE_NAME) is $state, $how."
    fi
  else
    explain_no_device $?
  fi
  exit 0
fi

resolve_device
code=$?
if (( code != 0 )); then
  ambiguous_notice $code
  exit 1
fi

if [[ "$mode" == "due" ]] && (( last > 0 )) && (( age_days < MAX_AGE_DAYS )); then
  exit 0   # not due yet; stay quiet, the agent runs often
fi

wait_for_device 240
code=$?
if (( code != 0 )); then
  if [[ "$state" == "unavailable" ]]; then
    log "The $KIND${DEVICE_NAME:+ ($DEVICE_NAME)} is not available (asleep, away from this Wi-Fi, or its pairing has lapsed; a USB cable works too); will try again on the next run."
  else
    ambiguous_notice $code
  fi
  exit 1
fi

# Move this app's provisioning profile aside so that the build fetches a new one (seven fresh days).
# What was moved is remembered, so that a build that fails (Xcode signed out, no network) puts it back: with no new profile,
# the old one is still better than none.
typeset -a MOVED_FROM MOVED_TO
if [[ -d "$PROFILES" ]]; then
  for file in "$PROFILES"/*.mobileprovision(N); do
    name="$(security cms -D -i "$file" 2>/dev/null | plutil -extract Name raw - 2>/dev/null)"
    if [[ "$name" == *"$BUNDLE_ID" ]]; then
      target="$ASIDE_DIR/$(date +%Y%m%d-%H%M%S)-${file:t}"
      mv "$file" "$target"
      MOVED_FROM+=("$file")
      MOVED_TO+=("$target")
      log "Moved the old provisioning profile aside: ${file:t}"
    fi
  done
fi

cd "$ROOT" || exit 1
log "Building for ${DEVICE_NAME:-the device}..."
# Xcode only sees the device while its connection is up, which can lapse between the check above and the build, so a build
# that finds no destination is tried again after asking the device something.
built=0
for attempt in 1 2 3; do
  if xcodebuild -project Kitbag.xcodeproj -scheme Kitbag -configuration Release -destination "id=$UDID" \
      -derivedDataPath "$DERIVED" -allowProvisioningUpdates build >"$STATE_DIR/build.log" 2>&1; then
    built=1
    break
  fi
  grep -q "Unable to find a destination" "$STATE_DIR/build.log" || break
  log "The build did not see the phone (attempt $attempt); waiting for it."
  wait_for_device 120 || true
done
if (( ! built )); then
  # Keep this attempt's log: the next one would write over it, and then nobody could say why it failed.
  mkdir -p "$STATE_DIR/failed-builds"
  cp "$STATE_DIR/build.log" "$STATE_DIR/failed-builds/$(date +%Y%m%d-%H%M%S).log" 2>/dev/null
  ls -t "$STATE_DIR/failed-builds" | tail -n +11 | while read -r old; do rm -f "$STATE_DIR/failed-builds/$old"; done
  reason="$(grep -m2 -E "error:|Error Domain|session has expired|Communication with Apple" "$STATE_DIR/build.log" | cut -c1-200 | tr '\n' ' ')"
  for (( i = 1; i <= ${#MOVED_FROM}; i++ )); do
    [[ -e "${MOVED_TO[$i]}" && ! -e "${MOVED_FROM[$i]}" ]] && mv "${MOVED_TO[$i]}" "${MOVED_FROM[$i]}"
  done
  if grep -q "No Accounts" "$STATE_DIR/build.log"; then
    log "Xcode is signed out of its Apple ID, so it cannot ask for a new signature: open Xcode > Settings > Accounts and sign in, then run this again."
    notify "Xcode is signed out of your Apple ID. Sign in under Xcode > Settings > Accounts, then run tools/refresh_device.sh."
    exit 1
  fi
  if grep -qiE "session has expired|log in again|sign in again" "$STATE_DIR/build.log"; then
    log "Xcode's sign-in to your Apple ID has expired, so it cannot ask for a new signature: open Xcode > Settings > Accounts and sign in again, then run this again."
    notify "Xcode's Apple ID sign-in has expired. Sign in again under Xcode > Settings > Accounts."
    exit 1
  fi
  log "The build failed${reason:+ ($reason)}; the log is kept in $STATE_DIR/failed-builds"
  notify "The build for your $KIND failed. See $STATE_DIR/build.log"
  exit 1
fi

log "Installing (${TRANSPORT:-unknown} connection)..."
if ! xcrun devicectl device install app --device "$UDID" "$APP" --timeout 120 >"$STATE_DIR/install.log" 2>&1; then
  log "The install failed; see $STATE_DIR/install.log"
  notify "Kitbag could not be installed on your $KIND. Is it awake and on the same Wi-Fi?"
  exit 1
fi

print "$now" >"$LAST_FILE"
log "Installed. The new signature lasts seven days."
notify "Kitbag was renewed on your $KIND for seven more days."
