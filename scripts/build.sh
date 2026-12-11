#!/usr/bin/env bash
# Rebuild from locally supplied original APKs. No device or network operations.
set -euo pipefail

if [[ $# != 4 ]]; then
    printf 'Usage: %s PHONE_BASE PHONE_XXHDPI WATCH_APK OUTPUT_DIR\n' "$0" >&2
    exit 2
fi
: "${APKTOOL_JAR:?Set APKTOOL_JAR to the Apktool 3.0.3 JAR}"
: "${ANDROID_BUILD_TOOLS:?Set ANDROID_BUILD_TOOLS to the SDK build-tools directory}"
: "${CLOCK_KEYSTORE:?Set CLOCK_KEYSTORE to your private signing keystore}"
: "${CLOCK_KEY_ALIAS:?Set CLOCK_KEY_ALIAS to the signing key alias}"
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
build_tools=$ANDROID_BUILD_TOOLS
signer="$build_tools/lib/apksigner.jar"
output_dir=$4
phone_base=$1
phone_split=$2
watch=$3

check_hash() {
    local file=$1 expected=$2 actual
    actual=$(sha256sum -- "$file")
    if [[ ${actual%% *} != "$expected" ]]; then
        printf 'Unsupported input bytes: %s\n' "$file" >&2
        exit 1
    fi
}

check_hash "$phone_base" 7912f3b5a00ffb9a019e5b6abc66fb5ad4d77993f5829100de4f952540a32526
check_hash "$phone_split" 6b9c2a7f326e06f9846b1aab775d81e88b295d068aec62d8635d27a3c70010d9
check_hash "$watch" d39cbeb37037e4f575f70b5d64ff29746d7ff9f3f82c6daebff5938a63884e93
for name in Clock-Phone-Base.apk Clock-Phone-XXHDPI.apk Clock-Watch.apk; do
    [[ ! -e "$output_dir/$name" ]] || { printf 'Output exists: %s\n' "$output_dir/$name" >&2; exit 1; }
done
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
apktool() { java -XX:ActiveProcessorCount=4 -jar "$APKTOOL_JAR" "$@"; }
apktool d -j 4 -o "$work/phone" "$phone_base"
apktool d -j 4 -o "$work/phone-split" "$phone_split"
apktool d -j 4 -o "$work/watch" "$watch"
python3 "$root/scripts/enable-phone-sync.py" "$work/phone"
python3 "$root/scripts/prepare-clone-prototype.py" "$work"
python3 "$root/scripts/normalize-clone-resources.py" "$work/phone"
python3 "$root/scripts/normalize-clone-resources.py" "$work/watch"
python3 "$root/scripts/prepare-watch-fullscreen.py" "$work/watch"

build_and_sign() {
    local tree=$1 name=$2
    local sign_args=(--ks "$CLOCK_KEYSTORE" --ks-key-alias "$CLOCK_KEY_ALIAS")
    if [[ -n ${CLOCK_KEY_PASSWORD_FILE:-} ]]; then
        sign_args+=(--ks-pass "file:$CLOCK_KEY_PASSWORD_FILE")
    fi
    apktool b -j 4 --aapt "$build_tools/aapt2" "$work/$tree" -o "$work/$tree-unsigned.apk"
    "$build_tools/zipalign" -P 16 -f 4 "$work/$tree-unsigned.apk" "$work/$tree-aligned.apk"
    java -jar "$signer" sign "${sign_args[@]}" --out "$work/$name" "$work/$tree-aligned.apk"
    java -jar "$signer" verify --print-certs "$work/$name"
}
build_and_sign phone Clock-Phone-Base.apk
build_and_sign phone-split Clock-Phone-XXHDPI.apk
build_and_sign watch Clock-Watch.apk
mkdir -p -- "$output_dir"
for name in Clock-Phone-Base.apk Clock-Phone-XXHDPI.apk Clock-Watch.apk; do
    mv -- "$work/$name" "$output_dir/$name"
done
