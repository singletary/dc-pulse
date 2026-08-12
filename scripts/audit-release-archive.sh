#!/bin/sh
set -eu

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <archive-path> <expected-build-number>" >&2
    exit 64
fi

archive_path=$1
expected_build=$2
expected_version=1.0
expected_bundle_id=com.dcpulseapp.DCPulse
archive_info="$archive_path/Info.plist"

fail() {
    echo "Release archive audit failed: $1" >&2
    exit 1
}

plist_value() {
    /usr/libexec/PlistBuddy -c "Print :$2" "$1" 2>/dev/null
}

assert_value() {
    actual_value=$(plist_value "$1" "$2") || fail "missing $2 in $1"
    [ "$actual_value" = "$3" ] || fail "$2 is '$actual_value'; expected '$3'"
}

[ -f "$archive_info" ] || fail "archive Info.plist is missing"
application_path=$(plist_value "$archive_info" "ApplicationProperties:ApplicationPath") || \
    fail "archive application path is missing"
app_path="$archive_path/Products/$application_path"
app_info="$app_path/Info.plist"
privacy_manifest="$app_path/PrivacyInfo.xcprivacy"

[ -d "$app_path" ] || fail "archived app is missing"
[ -f "$app_info" ] || fail "archived app Info.plist is missing"
[ -f "$privacy_manifest" ] || fail "archived privacy manifest is missing"

assert_value "$archive_info" "ApplicationProperties:CFBundleIdentifier" "$expected_bundle_id"
assert_value "$archive_info" "ApplicationProperties:CFBundleShortVersionString" "$expected_version"
assert_value "$archive_info" "ApplicationProperties:CFBundleVersion" "$expected_build"
assert_value "$app_info" "CFBundleIdentifier" "$expected_bundle_id"
assert_value "$app_info" "CFBundleShortVersionString" "$expected_version"
assert_value "$app_info" "CFBundleVersion" "$expected_build"
assert_value "$app_info" "CFBundleDisplayName" "DC Pulse"
assert_value "$app_info" "DTPlatformName" "iphoneos"
assert_value "$app_info" "MinimumOSVersion" "26.5"
assert_value "$app_info" "ITSAppUsesNonExemptEncryption" "false"
assert_value "$app_info" "NSCameraUsageDescription" \
    "DC Pulse uses the camera only when you choose to photograph an issue for a 311 request draft."
assert_value "$app_info" "NSLocationWhenInUseUsageDescription" \
    "DC Pulse uses your location to show nearby public requests and permits."

device_family=$(plist_value "$app_info" "UIDeviceFamily") || fail "UIDeviceFamily is missing"
printf '%s\n' "$device_family" | grep -Eq '(^|[[:space:]])1($|[[:space:]])' || \
    fail "archive does not support iPhone"

plutil -lint "$privacy_manifest" >/dev/null || fail "privacy manifest is invalid"
assert_value "$privacy_manifest" "NSPrivacyTracking" "false"
collected_types=$(plist_value "$privacy_manifest" "NSPrivacyCollectedDataTypes") || \
    fail "privacy collected-data declaration is missing"
printf '%s\n' "$collected_types" | grep -q 'Array {' || \
    fail "privacy collected-data declaration is invalid"
if printf '%s\n' "$collected_types" | grep -q '<string>'; then
    fail "archive declares collected data types"
fi

codesign --verify --deep --strict "$app_path" || fail "app signature verification failed"
entitlements_path=$(mktemp "${TMPDIR:-/tmp}/dc-pulse-entitlements.XXXXXX")
trap 'rm -f "$entitlements_path"' EXIT
codesign -d --entitlements :- "$app_path" > "$entitlements_path" 2>/dev/null || \
    fail "archived entitlements could not be read"
plutil -lint "$entitlements_path" >/dev/null || fail "archived entitlements are invalid"
if get_task_allow=$(/usr/libexec/PlistBuddy -c "Print :get-task-allow" "$entitlements_path" 2>/dev/null); then
    if [ "$get_task_allow" = "true" ]; then
        signing_note="Development-signed archive detected; App Store export must re-sign it and the exported product must not enable get-task-allow."
    else
        signing_note="Distribution-style archive entitlements detected; get-task-allow is disabled."
    fi
else
    signing_note="Archive does not declare get-task-allow."
fi

echo "Release archive audit passed for DC Pulse $expected_version ($expected_build)."
echo "$signing_note"
