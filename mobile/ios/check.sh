#!/usr/bin/env bash
# Builds and tests the iPhone app on a Mac with Xcode and Flutter. Needs no Apple account.
# Used by GitHub (.github/workflows/ios.yml) and by hand: bash mobile/ios/check.sh
# Results: ios-result/ in the project folder, with a screenshot, logs and errors.txt.
set -uo pipefail
cd "$(dirname "$0")/.."
export NO_COLOR=1
api=${MOLY_API:-https://api.example.com}
out=$PWD/../ios-result
rm -rf "$out"
mkdir -p "$out"

fail() {
	grep -hE "error|Error|failed" "$out"/*.log | sort -u | head -60 > "$out/errors.txt"
	echo "Stopped at: $1. The errors are in ios-result/errors.txt"
	exit 1
}

{ sw_vers; xcodebuild -version; flutter --version; } 2>&1 | tee "$out/versions.log" || fail "versions"
flutter build ios --simulator --debug --dart-define=MOLY_API="$api" 2>&1 | tee "$out/build.log" || fail "simulator build"
[[ -d build/ios/iphonesimulator/Runner.app/PlugIns/MolyWidget.appex ]] || fail "the widget is missing in the app"

phone=$(xcrun simctl list devices available | grep iPhone | tail -1 | grep -oE '[0-9A-F-]{36}') || fail "no iPhone simulator, install one in Xcode under Settings, Components"
xcrun simctl boot "$phone" 2> /dev/null
xcodebuild test -workspace ios/Runner.xcworkspace -scheme Runner -destination "id=$phone" > "$out/test.log" 2>&1 || fail "native tests"
xcrun simctl install "$phone" build/ios/iphonesimulator/Runner.app || fail "installing"
xcrun simctl launch "$phone" app.moly.moly || fail "starting"
sleep 12
xcrun simctl io "$phone" screenshot "$out/welcome.png" || fail "screenshot"

flutter build ios --release --no-codesign --dart-define=MOLY_API="$api" 2>&1 | tee "$out/release.log" || fail "release build"
echo "Everything passed. The screenshot is ios-result/welcome.png"
