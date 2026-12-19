#!/bin/bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/../.."

build_binary() {
    swift build -c release "$@" --product maanu-osx-toolbelt >&2
    printf '%s/maanu-osx-toolbelt\n' "$(swift build -c release "$@" --show-bin-path)"
}

mkdir -p .build
stage=$(mktemp -d "$PWD/.build/app.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
app="$stage/maanu-osx-toolbelt.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
binary="$app/Contents/MacOS/maanu-osx-toolbelt"
case ${1:-} in
    --universal)
        arm=$(build_binary --triple arm64-apple-macosx)
        intel=$(build_binary --triple x86_64-apple-macosx)
        lipo -create "$arm" "$intel" -output "$binary"
        ;;
    '')
        native=$(build_binary)
        cp "$native" "$binary"
        ;;
    *)
        echo 'Usage: build-app.sh [--universal]' >&2
        exit 1
        ;;
esac
cp src/packaging/info.plist "$app/Contents/Info.plist"
plutil -replace CFBundleShortVersionString -string "$("$binary" --version)" "$app/Contents/Info.plist"
"$binary" --generate-icon "$stage/helmet.iconset"
iconutil -c icns "$stage/helmet.iconset" -o "$app/Contents/Resources/helmet.icns"
codesign --force --sign - "$app"

destination="$PWD/.build/maanu-osx-toolbelt.app"
if [[ -d "$destination" ]]; then
    rm -rf "$destination"
fi
mv "$app" "$destination"
printf '%s\n' "$destination"
