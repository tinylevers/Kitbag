#!/bin/zsh
# Installs (or with --remove, removes) a launchd agent that runs tools/refresh_device.sh every hour. The script itself does
# nothing until the last install is four days old, then renews the app on the device as soon as the device answers.
#
#   tools/install_refresh_agent.sh --all                     every paired iPhone and iPad (each on its own date)
#   tools/install_refresh_agent.sh --device <name or id>    one device (see refresh_device.sh); without --all or --device
#                                                            the agent only works while exactly one iPhone or iPad is paired
#   tools/install_refresh_agent.sh --remove
#
# Installing over a running app closes it, so a renewal can interrupt Kitbag if it is open at that moment.
set -eu

LABEL="dev.kosuke.kitbag-refresh"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
SCRIPT="${0:A:h}/refresh_device.sh"
LOG="$HOME/Library/Logs/KitbagRefresh.log"

DEVICE_ENV=""
ALL_ARG=""
if [[ "${1:-}" == "--all" ]]; then
  ALL_ARG="<string>--all</string>"
elif [[ "${1:-}" == "--device" ]]; then
  [[ -n "${2:-}" ]] || { print -r -- "--device needs a name or an identifier" >&2; exit 2; }
  name="${2//&/&amp;}"; name="${name//</&lt;}"; name="${name//>/&gt;}"
  DEVICE_ENV="<key>KITBAG_DEVICE</key><string>$name</string>"
elif [[ -n "${1:-}" && "${1:-}" != "--remove" ]]; then
  print "usage: ${0:t} [--all | --device <name or id> | --remove]" >&2
  exit 2
fi

if [[ "${1:-}" == "--remove" ]]; then
  launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
  rm -f "$PLIST"
  print "Removed $LABEL."
  exit 0
fi

mkdir -p "${PLIST:h}" "${LOG:h}"
cat >"$PLIST" <<PLIST_END
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array><string>/bin/zsh</string><string>$SCRIPT</string>$ALL_ARG</array>
  <key>EnvironmentVariables</key>
  <dict><key>PATH</key><string>/usr/bin:/bin:/usr/sbin:/sbin</string>$DEVICE_ENV</dict>
  <key>RunAtLoad</key><true/>
  <key>StartInterval</key><integer>3600</integer>
  <key>StandardErrorPath</key><string>$LOG</string>
</dict>
</plist>
PLIST_END

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"
print "Installed $LABEL: it runs every hour and renews the app when it is four days old."
print "Log: $LOG"
