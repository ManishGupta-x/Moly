// Raises the version of the app by one, for Android and iPhone, their widgets included. Run it in mobile/ before every
// push, and commit it with the work: dart run tool/raise_version.dart
//
// It looks like 1.0.7. The last number is also the build number, which both stores want to rise with every upload. The
// first two are changed by hand in pubspec.yaml, and the last one goes on from where it was.
import 'dart:io';

final _version = RegExp(r'^version: (\d+)\.(\d+)\.\d+\+(\d+)$', multiLine: true);

void main() {
  final pubspec = File('pubspec.yaml');
  final text = pubspec.readAsStringSync();
  final now = _version.firstMatch(text);
  if (now == null) {
    stderr.writeln('No version like 1.0.7+7 in pubspec.yaml. Run this in mobile/.');
    exit(1);
  }
  final build = int.parse(now[3]!) + 1;
  final next = '${now[1]}.${now[2]}.$build';
  pubspec.writeAsStringSync(text.replaceFirst(_version, 'version: $next+$build'));
  File('lib/core/app_version.dart').writeAsStringSync(
    '/// WRITTEN by tool/raise_version.dart. The version in pubspec.yaml, which an app can’t read by itself.\n'
    "const appVersion = '$next';\n",
  );
  stdout.writeln(next);
}
