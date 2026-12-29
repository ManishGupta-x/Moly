#!/usr/bin/env bash
# Builds and tests the iPhone app on a Mac with Xcode and Flutter. Needs no Apple account.
# Used by GitHub (.github/workflows/ios.yml) and by hand: bash mobile/ios/check.sh
# Results: ios-result/ in the project folder, with a screenshot, logs and errors.txt.
# Goes on after a failure, so that one run shows everything. Works with the old bash of macOS.
set -uo pipefail
cd "$(dirname "$0")/.."
export NO_COLOR=1
api=${MOLY_API:-https://api.example.com}
app=build/ios/iphonesimulator/Runner.app
out=$PWD/../ios-result
failed=""
rm -rf "$out"
mkdir -p "$out"

step() { # name, command: the output goes to a file, a failure is remembered
	local name=$1
	shift
	echo "== $name"
	"$@" > "$out/$name.log" 2>&1 || { failed="$failed $name"; echo "   failed"; }
}
finish() {
	if [[ -z $failed ]]; then echo "Everything passed. Results: ios-result"; exit 0; fi
	{
		echo "Failed:$failed"
		for name in $failed; do
			echo "--- $name"
			grep -E "error:|rror \(|^Testing failed|^	|Exception|not found|No space" "$out/$name.log" | cut -c1-400 | sort -u | head -30
			tail -5 "$out/$name.log" | cut -c1-400
		done
	} > "$out/errors.txt"
	echo "Failed:$failed. Results: ios-result"
	exit 1
}

versions() { sw_vers; xcodebuild -version; flutter --version; }
# Xcode 27 can report "No such process" although the app starts. The next step decides whether it runs.
start() { xcrun simctl install "$phone" "$app" && { xcrun simctl launch "$phone" app.moly.moly || true; }; }
running() { sleep 12; xcrun simctl spawn "$phone" launchctl list | grep "app.moly.moly"; }

step versions versions
step build flutter build ios --simulator --debug --dart-define=MOLY_API="$api"
[[ -d $app/PlugIns/MolyWidget.appex ]] || finish
phone=$(xcrun simctl list devices available | grep iPhone | tail -1 | grep -oE '[0-9A-F-]{36}')
step simulator xcrun simctl bootstatus "$phone" -b # starts it and waits until it is really ready
step start start
step running running
step screenshot xcrun simctl io "$phone" screenshot "$out/welcome.png"
xcrun simctl spawn "$phone" log show --last 3m --style compact --predicate 'process == "Runner"' 2>&1 | tail -400 > "$out/app.log"
# Without parallel testing Xcode uses this simulator instead of starting a copy of it.
# The tests also draw every widget design into widgets.png.
step test env TEST_RUNNER_MOLY_PICTURES="$out" xcodebuild test -workspace ios/Runner.xcworkspace -scheme Runner -destination "id=$phone" -parallel-testing-enabled NO
step release flutter build ios --release --no-codesign --dart-define=MOLY_API="$api"
find ~/Library/Logs/DiagnosticReports -name 'Runner*' -mmin -20 -exec cp {} "$out/" \; 2> /dev/null
finish
