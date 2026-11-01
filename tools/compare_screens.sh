#!/usr/bin/env bash
# Compares two folders of screenshots made by tools/capture_screens.sh, pixel by pixel (ImageMagick's compare, metric AE:
# the number of pixels that differ). A pair with 0 is identical. Differences are written next to the "after" files as
# <name>-diff.png so that they can be looked at.
#
#   tools/compare_screens.sh <before folder> <after folder> [--ignore-top <pixels>] [--mask <name>:<x>,<y>,<w>,<h>]...
#
# The top of the screen (the status bar and the Dynamic Island, which the simulator draws in some screenshots and not in
# others) is left out with --ignore-top, 170 pixels on an iPhone 18 Pro by default. A text cursor blinks, so a screen with an
# active text field gets a --mask over it (a rectangle in pixels, before the top is cut off). The system draws its round
# glass buttons with a slightly different edge from one capture to the next; FUZZ=15% (an environment variable) lets a pixel
# differ by up to that much before it counts (with none, a few pixels at the edge of those buttons differ even between two
# captures of the same build). The demo data and Today depend on the day, so capture both sides on the same day.
set -uo pipefail
before="${1:?usage: compare_screens.sh <before folder> <after folder>}"
after="${2:?usage: compare_screens.sh <before folder> <after folder>}"
shift 2
top=170
masks=()
while [ $# -gt 0 ]; do
  case "$1" in
    --ignore-top) top="$2"; shift 2 ;;
    --mask) masks+=("$2"); shift 2 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
done
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# A copy of the picture with the ignored areas painted one colour, and the top cut away.
prepare() { # <file> <name> <result>
  local args=()
  for m in ${masks[@]+"${masks[@]}"}; do
    if [ "${m%%:*}" = "$2" ]; then
      IFS=',' read -r x y w h <<<"${m#*:}"
      args+=(-fill '#808080' -draw "rectangle $x,$y $((x + w)),$((y + h))")
    fi
  done
  magick "$1" ${args[@]+"${args[@]}"} -gravity North -chop "0x$top" +repage "$3"
}
command -v magick >/dev/null || { echo "ImageMagick (magick) is needed: brew install imagemagick" >&2; exit 2; }

status=0
for file in "$before"/*.png; do
  name="$(basename "$file" .png)"
  case "$name" in *-diff) continue ;; esac
  if [ ! -f "$after/$name.png" ]; then
    echo "MISSING  $name"
    status=1
    continue
  fi
  prepare "$file" "$name" "$work/before.png"
  prepare "$after/$name.png" "$name" "$work/after.png"
  differing="$(magick compare -metric AE -fuzz "${FUZZ:-0}" "$work/before.png" "$work/after.png" "$after/$name-diff.png" 2>&1 || true)"
  differing="${differing%% *}"
  if [ "$differing" = "0" ]; then
    rm -f "$after/$name-diff.png"
    echo "same     $name"
  else
    echo "DIFFERS  $name  ($differing pixels)"
    status=1
  fi
done
exit "$status"
