# CalmCampus releases

The release pages of CalmCampus-FV/CalmCampus, saved on 15 December 2026. They are also recreated in CalmApp on the tags `archive/<tag>`. Neither had attached files.

## v0.2.0: native iOS rebuild (`v0.2.0`, 2026-10-18)

Original: https://github.com/CalmCampus-FV/CalmCampus/releases/tag/v0.2.0

First release of the native rewrite. CalmCampus is moving from Flutter to SwiftUI (iOS first, then Kotlin/Compose on Android). This is a pre-release: there is no installable build yet, and the app is not on TestFlight.

## What's in it
- **iOS app (`ios/`):** SwiftUI + SwiftData. Adaptive daily check-in with a unit-tested planner, versioned question bank, HealthKit sleep and step signals behind a testable provider protocol, and a support-resources screen.
- **Feasibility spike (`spike/`):** what sensor data iOS actually provides.
- **On-device reframing model (`ml/`):** fine-tuned Qwen3-1.7B (v0.1 research preview) with training data, evaluation scripts and a model card. Not a crisis detector.
- **Evidence dossier (`research/`):** 35 sources, figures checked against full texts, references checked against Crossref.
- **Pitch site and impact report (`docs/`)** at https://cc.braunf.com/.
- **Repo health:** CI (iOS unit tests), Code of Conduct, Contributing guide, security policy, issue and PR templates.

## Privacy
All data stays on the device. No cloud AI, analytics or accounts.

CalmCampus is a wellness tool, not a medical device.

The previous Flutter prototype remains available at the [`flutter-final`](https://github.com/lumenworksco/CalmCampus/tree/flutter-final) tag and in release 0.1.1.

## Version 0.1.1 (Flutter prototype, superseded) (`Version-0.1.1`, 2026-04-13)

Original: https://github.com/CalmCampus-FV/CalmCampus/releases/tag/Version-0.1.1

Final release of the original Flutter prototype. The project has since been rebuilt as native apps; see the latest release. The Flutter source is preserved at the [`flutter-final`](https://github.com/lumenworksco/CalmCampus/tree/flutter-final) tag.

**Full Changelog**: https://github.com/lumenworksco/CalmCampus/commits/Version-0.1.1
