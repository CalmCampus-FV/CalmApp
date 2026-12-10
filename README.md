# CalmCampus for iPhone

**A privacy-first wellness check-in for university students. All answers stay on the phone.**

[![CI](https://github.com/CalmCampus-FV/CalmApp/actions/workflows/ci.yml/badge.svg)](https://github.com/CalmCampus-FV/CalmApp/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

[calmcampus.app](https://calmcampus.app/)

CalmCampus is a short, private check-in that gives students a picture of how they are doing and shows existing student support if they want it. It does not diagnose or treat anything, and it does not replace a doctor or student services.

> We are students, not medical professionals. CalmCampus does not diagnose or treat. If you need help, we strongly suggest a doctor or your student support service. If you are in crisis, contact your local emergency number or a crisis line.

## Status

This repository holds the native iOS app (SwiftUI + SwiftData, iOS 17+). The current code is a daily adaptive check-in that uses optional HealthKit sleep and step data, processed only on the phone. The first public version, for TestFlight and later the App Store, will combine optional sleep and step data, processed only on the phone, with a weekly check-in of at most four questions, in English, French and Dutch, with no accounts and no analytics. Screen time is planned.

The website lives in [CalmCampus-FV/CalmWeb](https://github.com/CalmCampus-FV/CalmWeb), university demos in [CalmCampus-FV/CalmUni](https://github.com/CalmCampus-FV/CalmUni), company demos in [CalmCampus-FV/CalmBiz](https://github.com/CalmCampus-FV/CalmBiz), and the research and design archive in [CalmCampus-FV/CalmCampus](https://github.com/CalmCampus-FV/CalmCampus).

## Getting started

You need macOS with full Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`). The `.xcodeproj` files are generated from `ios/project.yml` and are not committed.

```bash
cd ios && xcodegen generate && open -a Xcode CalmCampus.xcodeproj

xcodebuild test -project ios/CalmCampus.xcodeproj -scheme CalmCampus \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

## Releasing to TestFlight

- Bundle ID `app.calmcampus.ios` (tests `app.calmcampus.ios.tests`, never registered). It cannot change once the App Store Connect record exists.
- Signing is automatic with the paid team set in `DEVELOPMENT_TEAM` in `ios/project.yml`. Add capabilities in `project.yml`, not in the Xcode UI: the project is regenerated and Xcode ticks vanish.
- Version (`MARKETING_VERSION`) stays `1.0` for the TestFlight phase. Before every archive, raise the build number (`CURRENT_PROJECT_VERSION`) in `ios/project.yml` and commit it. Each upload needs a higher build than any already uploaded, including rejected or deleted ones. `Info.plist` reads both values from there.
- `ITSAppUsesNonExemptEncryption` is `NO` (only OS encryption, no network calls of its own). `ios/CalmCampus/Resources/PrivacyInfo.xcprivacy` declares no tracking, no collected data and the UserDefaults API (reason CA92.1).
- Archive: `cd ios && xcodegen generate && open -a Xcode CalmCampus.xcodeproj`, scheme CalmCampus, destination Any iOS Device, Product, Archive, then Distribute App, App Store Connect, Upload.
- When HealthKit lands, add the HealthKit entitlement and `NSHealthShareUsageDescription` to the CalmCampus target in `project.yml` (no `NSHealthUpdateUsageDescription`: the app never writes to Health), and update the in-app "Your data" text.

## Design principles

- All data stays on the phone. No cloud storage, analytics or accounts.
- Wellness wording, not medical claims.
- Every check-in question can be skipped.

## Team

- Florian Braùn
- Hélène David

## License

[MIT](LICENSE) © 2026 Florian Braùn, Hélène David.
