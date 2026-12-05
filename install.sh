#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

PKG=com.henryhai.scr01nav
NOVA=com.teslacoilsw.launcher
SERVICE="$PKG/$PKG.NavBarService"
SHORT_SERVICE="$PKG/.NavBarService"
CHECK_ONLY=false

die() {
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

case "${1:-}" in
    "") [[ $# == 0 ]] || die "Usage: bash install.sh [--check]" ;;
    --check) [[ $# == 1 ]] || die "Usage: bash install.sh [--check]"; CHECK_ONLY=true ;;
    *) die "Usage: bash install.sh [--check]" ;;
esac

command -v adb >/dev/null 2>&1 || die "Install Android SDK Platform-Tools and add adb to PATH."
[[ -f scr01-nav.apk && -f SHA256SUMS ]] || die "Download the complete bundle, including scr01-nav.apk and SHA256SUMS."
if command -v sha256sum >/dev/null 2>&1; then
    sha256sum -c SHA256SUMS || die "APK checksum mismatch. Download the bundle again."
elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 -c SHA256SUMS || die "APK checksum mismatch. Download the bundle again."
else
    die "A SHA-256 utility is required: sha256sum or shasum."
fi

devices="$(adb devices)" || die "Cannot communicate with the ADB server."
records="$(printf '%s\n' "$devices" | awk 'NR > 1 && NF >= 2 { print $1, $2 }')"
if [[ -n "${ADB_SERIAL:-}" ]]; then
    serial="$ADB_SERIAL"
    state="$(printf '%s\n' "$records" | awk -v serial="$serial" '$1 == serial { print $2 }')"
else
    count="$(printf '%s\n' "$records" | awk 'NF { n++ } END { print n+0 }')"
    [[ "$count" == 1 ]] || die "Connect exactly one SCR01, or run make install ADB_SERIAL=<serial>. Check adb devices."
    serial="$(printf '%s\n' "$records" | awk '{ print $1 }')"
    state="$(printf '%s\n' "$records" | awk '{ print $2 }')"
fi
[[ "$state" == device ]] || die "Device is missing, offline or unauthorized. Unlock SCR01 and approve USB debugging."
ADB=(adb -s "$serial")

model="$("${ADB[@]}" shell getprop ro.product.model | tr -d '\r')"
sdk="$("${ADB[@]}" shell getprop ro.build.version.sdk | tr -d '\r')"
user="$("${ADB[@]}" shell am get-current-user | tr -d '\r')"
[[ "$model" == SCR01 && "$sdk" == 30 ]] || die "Only SCR01 with Android 11 (SDK 30) is supported; found model=$model SDK=$sdk."
[[ "$user" == 0 ]] || die "Switch to the device owner (Android user 0) before installing."

nova_activities="$("${ADB[@]}" shell cmd package query-activities --brief \
    -a android.intent.action.MAIN -c android.intent.category.HOME -p "$NOVA")"
printf '%s\n' "$nova_activities" | grep -Fq "$NOVA/" \
    || die "Install Nova Launcher from its official source first. This bundle does not include Nova."

printf 'Preflight OK: %s, Android 11, Nova available.\n' "$serial"
if "$CHECK_ONLY"; then
    exit 0
fi

# Incremental installation restarted system_server on a tested SCR01.
"${ADB[@]}" install -r --no-incremental --user 0 scr01-nav.apk \
    || die "APK installation failed. Do not uninstall an existing app to bypass a signing error."
"${ADB[@]}" shell appops set --user 0 "$PKG" GET_USAGE_STATS allow \
    || die "APK installed, but usage access could not be granted. See README and retry."

enabled="$("${ADB[@]}" shell settings --user 0 get secure enabled_accessibility_services | tr -d '\r')"
case ":$enabled:" in
    *":$SERVICE:"* | *":$SHORT_SERVICE:"*) ;;
    ":null:" | "::") enabled="$SERVICE" ;;
    *) enabled="$enabled:$SERVICE" ;;
esac
# Component names can contain '$'; quote the value for Android's remote shell.
[[ "$enabled" != *[!a-zA-Z0-9_./:\$]* ]] \
    || die "Unexpected accessibility setting format; refusing to overwrite it."
"${ADB[@]}" shell settings --user 0 put secure enabled_accessibility_services "'$enabled'" \
    || die "Could not enable the navigation accessibility service."
"${ADB[@]}" shell settings --user 0 put secure accessibility_enabled 1 \
    || die "Could not enable Android accessibility."
"${ADB[@]}" shell cmd package set-home-activity --user 0 "$NOVA" \
    || die "Could not select Nova as the default Home."

usage="$("${ADB[@]}" shell appops get --user 0 "$PKG" GET_USAGE_STATS)"
[[ "$usage" == *"GET_USAGE_STATS: allow"* ]] || die "Usage-access verification failed."
saved="$("${ADB[@]}" shell settings --user 0 get secure enabled_accessibility_services | tr -d '\r')"
case ":$saved:" in
    *":$SERVICE:"* | *":$SHORT_SERVICE:"*) ;;
    *) die "The accessibility service setting was not saved." ;;
esac
[[ "$("${ADB[@]}" shell settings --user 0 get secure accessibility_enabled | tr -d '\r')" == 1 ]] \
    || die "Android accessibility is not enabled."
home="$("${ADB[@]}" shell cmd package resolve-activity --brief \
    -a android.intent.action.MAIN -c android.intent.category.HOME)"
printf '%s\n' "$home" | grep -Fq "$NOVA/" || die "Nova Home selection was not saved."

bound=false
for attempt in 1 2 3 4 5 6 7 8 9 10; do
    services="$("${ADB[@]}" shell dumpsys accessibility)"
    if [[ "$services" == *"id=$SHORT_SERVICE"* || "$services" == *"id=$SERVICE"* ]]; then
        bound=true
        break
    fi
    sleep 1
done
"$bound" || die "Permissions are saved, but the navigation service did not connect. Check Accessibility settings."

"${ADB[@]}" shell am start -W -a android.intent.action.MAIN \
    -c android.intent.category.HOME -p "$NOVA" || die "Cannot open Nova."
foreground="$("${ADB[@]}" shell dumpsys activity activities \
    | grep -E 'mResumedActivity:|topResumedActivity:')"
[[ "$foreground" == *"$NOVA/"* ]] \
    || die "Installation is configured, but Nova was not confirmed in the foreground. Unlock the device and check it."
printf '%s\n' \
    'Installed and verified: Nova Home, usage access and the 3-button accessibility service.' \
    'Tap Home for Nova; hold Home for Samsung. No Samsung packages were disabled.'
