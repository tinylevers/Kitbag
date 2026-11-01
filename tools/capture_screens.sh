#!/usr/bin/env bash
# Takes the same set of screenshots of a debug build in a simulator, so that two builds (or two devices) can be compared.
#
#   tools/capture_screens.sh <simulator udid> <output folder> [--app <Kitbag.app>] [--cases "a b"] [--demo-day YYYY-MM-DD]
#                            [--appearance light|dark] [--keep-data]
#
# It installs the app, puts the invented demo data (tools/demo_data.py) into its folder, freezes the status bar at 9:41,
# and launches the app once per case with launch arguments that choose the style and open a tool (debug builds only, see
# HomeView.openFromLaunchArguments). Use a simulator that is yours alone: it is rebooted, its appearance is set, and the
# app's data is replaced. The weather has no place set, so its screen is the same empty state every time.
#
# Compare two folders with: tools/compare_screens.sh <before> <after>
set -euo pipefail
cd "$(dirname "$0")/.."

udid="${1:?usage: capture_screens.sh <simulator udid> <output folder> [options]}"
out="${2:?usage: capture_screens.sh <simulator udid> <output folder> [options]}"
shift 2
app="build/DerivedSim/Build/Products/Debug-iphonesimulator/Kitbag.app"
cases=""
demo_day="$(date +%Y-%m-%d)"
appearance="light"
keep_data=0
while [ $# -gt 0 ]; do
  case "$1" in
    --app) app="$2"; shift 2 ;;
    --cases) cases="$2"; shift 2 ;;
    --demo-day) demo_day="$2"; shift 2 ;;
    --appearance) appearance="$2"; shift 2 ;;
    --keep-data) keep_data=1; shift ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done
bundle="dev.kosuke.kitbag"

# name|launch arguments. The styles are the five looks; the tools are opened full screen (a compact window) or selected (a
# regular one).
all_cases="
today-classic|-kitbag.style classic
today-glass|-kitbag.style glass
today-bento|-kitbag.style bento
today-editorial|-kitbag.style editorial
today-compact|-kitbag.style compact
timetable|-kitbagOpen timetable
calendar|-kitbagOpen calendar
notes-list|-kitbagOpen notes
notes-editor|-kitbagOpen notes -kitbagOpenNote YES
weather|-kitbagOpen weather
gpa|-kitbagOpen gpa
settings|-kitbagOpen settings
mantissa|-kitbagOpen mantissa
today-bento-dark|-kitbag.style bento -kitbag.appearance dark
timetable-dark|-kitbagOpen timetable -kitbag.appearance dark
"

mkdir -p "$out"
xcrun simctl boot "$udid" 2>/dev/null || true
xcrun simctl bootstatus "$udid" -b >/dev/null
xcrun simctl ui "$udid" appearance "$appearance"
xcrun simctl status_bar "$udid" override --time 9:41 --batteryState charged --batteryLevel 100 \
  --cellularMode active --cellularBars 4 --wifiBars 3 --operatorName ""

xcrun simctl install "$udid" "$app"
if [ "$keep_data" = 0 ]; then
  xcrun simctl terminate "$udid" "$bundle" 2>/dev/null || true
  xcrun simctl launch "$udid" "$bundle" -kitbagNoNotificationPrompt YES >/dev/null
  sleep 3
  xcrun simctl terminate "$udid" "$bundle" 2>/dev/null || true
  data="$(xcrun simctl get_app_container "$udid" "$bundle" data)/Library/Application Support/Kitbag"
  rm -rf "$data"
  mkdir -p "$data"
  python3 tools/demo_data.py "$data" "$demo_day" >/dev/null
fi

echo "$all_cases" | while IFS='|' read -r name args; do
  [ -n "${name:-}" ] || continue
  if [ -n "$cases" ] && ! echo " $cases " | grep -q " $name "; then continue; fi
  xcrun simctl terminate "$udid" "$bundle" 2>/dev/null || true
  # shellcheck disable=SC2086
  xcrun simctl launch "$udid" "$bundle" -kitbagNoNotificationPrompt YES $args >/dev/null
  sleep 4
  xcrun simctl io "$udid" screenshot --type=png "$out/$name.png" >/dev/null 2>&1
  echo "$name"
done
xcrun simctl terminate "$udid" "$bundle" 2>/dev/null || true
