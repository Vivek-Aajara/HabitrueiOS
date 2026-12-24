#!/bin/sh
# Declared build inputs and output let Xcode run this in its script sandbox.
set -eu
template="$SCRIPT_INPUT_FILE_0"
firebase="$SCRIPT_INPUT_FILE_1"
output="$SCRIPT_OUTPUT_FILE_0"
read_value() {
    if value=$(/usr/bin/plutil -extract "$1" raw -o - "$firebase" 2>/dev/null); then
        printf '%s' "$value"
    fi
}
bundle=$(read_value BUNDLE_ID)
client=$(read_value CLIENT_ID)
callback=$(read_value REVERSED_CLIENT_ID)
if [ "$bundle" != "$PRODUCT_BUNDLE_IDENTIFIER" ]; then
    echo "error: Use the GoogleService-Info.plist for $PRODUCT_BUNDLE_IDENTIFIER next to Habitrue.xcodeproj."
    exit 1
fi
if [ -n "$client" ] && [ -n "$callback" ]; then
    /usr/bin/plutil -replace CFBundleURLTypes.1.CFBundleURLSchemes.0 -string "$callback" -o - "$template" > "$output"
else
    echo "warning: Enable Google in Firebase Authentication and download the updated GoogleService-Info.plist for Google sign-in."
    /usr/bin/plutil -remove CFBundleURLTypes.1 -o - "$template" > "$output"
fi
