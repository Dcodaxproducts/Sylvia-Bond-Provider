# iOS Simulator Build/Run Debug

## Symptom

- User saw Flutter wrapper output on June 13, 2026:
  - CocoaPods/SPM migration warning.
  - `xcodebuild encountered an error (74)`.
  - `Could not build the application for the simulator.`

## Evidence Gathered

- `fvm flutter devices` detected iPhone 17 simulator:
  - `EB99967C-1694-49C4-ABF9-80B35B2AC769`
  - iOS 26.2 runtime.
- `fvm flutter doctor -v` reported no Flutter/Xcode issues.
- `fvm flutter build ios --simulator --debug -v` succeeded.
- `fvm flutter run -d EB99967C-1694-49C4-ABF9-80B35B2AC769 --debug --no-pub -v` succeeded:
  - Xcode build succeeded.
  - `simctl install` succeeded.
  - `simctl launch` succeeded.
  - Flutter connected to VM service and printed run key commands.

## Notes

- The CocoaPods/SPM paragraph is a warning in Flutter 3.44.0 for this project state; it also appears on successful builds/runs.
- The original code 74 failure was not reproducible in this run.
- Xcode logged stale developer-account credential warnings, but they were non-blocking for simulator local signing.
- No code or iOS project config changes were made for this debug pass.
