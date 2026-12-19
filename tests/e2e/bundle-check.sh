#!/bin/bash
set -euo pipefail

app=${1:-.build/maanu-osx-toolbelt.app}
binary="$app/Contents/MacOS/maanu-osx-toolbelt"
info="$app/Contents/Info.plist"

codesign --verify --strict "$app"
[[ $(plutil -extract LSUIElement raw "$info") == true ]]
[[ $("$binary" --version) == "$(plutil -extract CFBundleShortVersionString raw "$info")" ]]
test -s "$app/Contents/Resources/helmet.icns"
"$binary" --list-inputs >/dev/null
"$binary" --list-outputs >/dev/null
if output=$("$binary" --unknown-option 2>&1); then
    echo 'The app accepted an unknown option.' >&2
    exit 1
fi
[[ $output == 'Unknown argument: --unknown-option' ]]
