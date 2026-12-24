#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
cat Habitrue/Demo/DemoHistory.swift Config/check-demo.swift | xcrun swift -
cat Habitrue/Models/LocationAnchor.swift Config/check-anchor.swift | xcrun swift -
if [ ! -f GoogleService-Info.plist ]; then
    echo "Place the Firebase iOS GoogleService-Info.plist beside Habitrue.xcodeproj first."
    exit 1
fi
value() {
    /usr/bin/plutil -extract "$2" raw -o - "$1"
}
callback=$(value GoogleService-Info.plist REVERSED_CLIENT_ID)
test -n "$callback"
out=$(mktemp -d "${TMPDIR:-/tmp}/Habitrue-check.XXXXXX")
echo "Simulator build folder: $out"
xcodebuild -project Habitrue.xcodeproj -scheme Habitrue -configuration Debug \
    -destination 'generic/platform=iOS Simulator' -derivedDataPath "$out" build
app="$out/Build/Products/Debug-iphonesimulator/Habitrue.app"
widget="$app/PlugIns/HabitrueWidget.appex"
test -n "$(value "$app/Info.plist" NSLocationWhenInUseUsageDescription)"
test -f "$app/GoogleService-Info.plist"
test -f "$widget/alpine.png"
test ! -f "$widget/GoogleService-Info.plist"
test "$(value "$app/Info.plist" CFBundleURLTypes.0.CFBundleURLSchemes.0)" = habitrue
test "$(value "$app/Info.plist" CFBundleURLTypes.1.CFBundleURLSchemes.0)" = "$callback"
test "$(value "$app/Info.plist" CFBundleIdentifier).widget" = "$(value "$widget/Info.plist" CFBundleIdentifier)"
test "$(value "$widget/Info.plist" NSExtension.NSExtensionPointIdentifier)" = com.apple.widgetkit-extension
group=$(value "$app/Info.plist" HabitrueAppGroup)
test -n "$group"
test "$group" = "$(value "$widget/Info.plist" HabitrueAppGroup)"
echo "Simulator build, extension and URL schemes passed. Run Habitrue to test a real login."
