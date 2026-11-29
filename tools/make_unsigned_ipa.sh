#!/usr/bin/env bash
# A developer's check, not a way to publish: builds a Release iPhone app with no signature, as a zip called
# Kitbag-<version>-unsigned.ipa and its SHA-256 in build/release/, and stops if anything of this machine (a path under
# /Users or $HOME) is left in the payload. Kitbag is distributed through the App Store only, so this file is not attached to
# a Release; the earlier Releases that have one stay as history.
#
#   tools/make_unsigned_ipa.sh        # writes build/release/
#
# Apple only runs signed apps, so the file does not run as it is. `xcodegen generate` must have been run.
set -euo pipefail
cd "$(dirname "$0")/.."

version="$(awk -F'"' '/MARKETING_VERSION/ {print $2; exit}' project.yml)"
out="build/release"
rm -rf "$out"
mkdir -p "$out/Payload"

# -file-prefix-map keeps the paths of this machine out of the binary.
xcodebuild -project Kitbag.xcodeproj -scheme Kitbag -configuration Release -destination 'generic/platform=iOS' \
  -archivePath "$out/Kitbag.xcarchive" -derivedDataPath build/DerivedRelease archive \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
  OTHER_SWIFT_FLAGS="-file-prefix-map $PWD=. -file-prefix-map $HOME=~" \
  OTHER_CFLAGS="-ffile-prefix-map=$PWD=. -ffile-prefix-map=$HOME=~" >"$out/build.log" 2>&1 ||
  { echo "the build failed; see $out/build.log"; exit 1; }

cp -R "$out/Kitbag.xcarchive/Products/Applications/Kitbag.app" "$out/Payload/"

# Nothing of this machine may be left anywhere in the payload (binaries and frameworks included, which `strings` does not
# show but `grep -a` does). Stop here if something is.
if LC_ALL=C grep -a -r -l -E "/Users/|$HOME" "$out/Payload" >"$out/leftovers.txt"; then
  echo "error: the payload still holds paths of this machine:"
  cat "$out/leftovers.txt"
  exit 1
fi
rm -f "$out/leftovers.txt"
(cd "$out" && zip -qry "Kitbag-$version-unsigned.ipa" Payload &&
  shasum -a 256 "Kitbag-$version-unsigned.ipa" >"Kitbag-$version-unsigned.ipa.sha256")
rm -rf "$out/Payload"
echo "$out/Kitbag-$version-unsigned.ipa"
cat "$out/Kitbag-$version-unsigned.ipa.sha256"
