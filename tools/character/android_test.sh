#!/usr/bin/env bash
# Only run inside the isolated checkout staged by stage_test.py.
set -euo pipefail
test -f assets/cast/modular/ran/jacket_bomber.glb
grep -q 'com.hpx.urbanlegacy.rantest' export_presets.cfg
: "${BUILD_TOOLS:?Set BUILD_TOOLS to an Android SDK build-tools directory}"
dest="$(realpath "$1")"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
godot --headless --import > "$work/import.log" 2>&1 || { tail -80 "$work/import.log"; exit 1; }
timeout 300 godot --headless res://tools/character/check_playtest.tscn -- --test 2>&1 | tee "$work/test.log"
grep -q 'RAN playtest PASS' "$work/test.log"
godot --headless --export-debug Android "$work/raw.apk" > "$work/export.log" 2>&1 || { tail -80 "$work/export.log"; exit 1; }
if grep -E 'SCRIPT ERROR|SHADER ERROR|^ERROR:' "$work/"*.log; then exit 1; fi
"$BUILD_TOOLS/zipalign" -f -P 16 4 "$work/raw.apk" "$work/aligned.apk"
keytool -genkeypair -keystore "$work/test.jks" -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 3650 -dname "CN=Android Debug,O=Urban Legacy,C=BD" -storepass android -keypass android
"$BUILD_TOOLS/apksigner" sign --ks "$work/test.jks" --ks-pass pass:android --out "$dest" "$work/aligned.apk"
"$BUILD_TOOLS/apksigner" verify --verbose "$dest"
"$BUILD_TOOLS/zipalign" -c -P 16 4 "$dest"
"$BUILD_TOOLS/aapt" dump badging "$dest" > "$work/package.txt"
grep -F "package: name='com.hpx.urbanlegacy.rantest'" "$work/package.txt"
grep -F "native-code: 'arm64-v8a'" "$work/package.txt"
unzip -Z1 "$dest" > "$work/contents"
for part in ran_body shirt_tee pants_jeans jacket_bomber shoes_sneaker; do
    grep -F "/$part.glb-" "$work/contents" | grep -F '.scn'
done
sha256sum "$dest"
