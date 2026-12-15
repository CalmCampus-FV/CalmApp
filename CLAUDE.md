# CalmCampus iOS app (CalmApp)

This repository is the native iOS app: SwiftUI + SwiftData, XcodeGen, in `ios/`. The website lives in [CalmCampus-FV/CalmWeb](https://github.com/CalmCampus-FV/CalmWeb), university demos and the reviewer preview web app in [CalmCampus-FV/CalmUni](https://github.com/CalmCampus-FV/CalmUni), company demos in [CalmCampus-FV/CalmBiz](https://github.com/CalmCampus-FV/CalmBiz). The earlier monorepo [CalmCampus-FV/CalmCampus](https://github.com/CalmCampus-FV/CalmCampus) is now the research and design archive; its old copy of `ios/` was removed (it stays in that repo's history). App changes belong in this repo.

## Layout

- `ios/` - the iOS app (SwiftUI + SwiftData, XcodeGen).
  - `CalmCampus/` is the public v1 weekly check-in: `Weekly/` (questions, scoring, language, pure and unit-tested), `Data/WeeklyAnswer` (one row per question per week), `Localization/Strings.swift` (all copy in en/fr/nl), `Support/` (`Countries.swift`: emergency number and checked national helplines per country, the country follows the iPhone's region until the person picks one, any other country gets a Find A Helpline pointer; re-check every number before each release. `SupportData.swift`: Flemish institutions from the Quivr config; `InstitutionsAbroad.swift`: universities in French-speaking Belgium, the Netherlands, Luxembourg, Switzerland and France, plus national student services such as Santé Psy Étudiant. The Support tab offers the institutions of the chosen country, and the result screen shows the chosen one's service. Contacts are listed only where the university's own page shows them), `Reminder/` (local weekly notification), `Health/` (optional Apple Health wellbeing data: `HealthMetric` lists the types, `HealthSignals` reads, `WeekPicture` compares the daily average of the 7 days ending yesterday with the daily average of the 21 days before, keeps each day for the bars, pure and unit-tested, `HealthModel` holds it in memory), `Views/` (`Theme.swift` holds the look from `design/brand/logo`: paper, ink, sage and terracotta colours with dark values, serif headings, cards and button styles; build new screens from it). `App/DebugScreens.swift` is Debug only (`#if DEBUG`): launch arguments such as `-ccTab support`, `-ccScreen flow|result|resultcare|health|healthstep`, `-ccExampleWeeks YES`, `-ccExampleHealth YES` and `-ccScroll center|bottom` open a screen with example data in the simulator (settings work too, such as `-settings.country US`); it never compiles into Release builds. `Resources/<lang>.lproj/InfoPlist.strings` holds the Health permission text in en/nl/fr.
  - `Legacy/` holds only the earlier daily adaptive check-in planner and its old UI. It is not in the app target. The pure planner (`Legacy/Daily/Checkin`, minus the view) and its tests still compile into the test target so they stay green. The HealthKit entitlement (read only, no background delivery, no health records) `NSHealthShareUsageDescription` and `NSHealthUpdateUsageDescription` (Apple rejects HealthKit uploads without it, ITMS-90683; its text only says the app never writes) are declared in `ios/project.yml`; XcodeGen writes `ios/CalmCampus/CalmCampus.entitlements` and `ios/Config/Info.plist`, which are committed.
- `design/brand/` - app icon and colour palette.

## Public v1 (implemented in `ios/CalmCampus`)

The first public App Store / TestFlight version is a weekly check-in students can download themselves, not a university-branded preview. The app target is this weekly check-in; the older daily check-in code lives in ios/Legacy/.

- Four skippable yes/no questions about the past week, then a result screen, history, support and about. The weekly check-in has at most four questions. After them comes one optional step, not a question: marks of what shaped the week (`Data/WeeklyTag.swift`: exams or deadlines, feeling ill, travelled, a big social event, nothing special). They are stored per week on the phone, shown in the result, My weeks and next to the Health numbers (the weeks overlapping the Health window plus the current check-in, which asks about the past week), removed by Delete my data, and never part of the result. The Health card also shows day length in the chosen country (`Health/DayLength.swift`, from the date and the capital's latitude, computed and never stored; countries that span many latitudes are left out). Both come from `reports/Phone data beyond Apple Health.md`.
- Languages: English, French and Dutch. Default to the device language when it is one of those three.
- Full disclaimer on every screen: we are students, not medical professionals; CalmCampus does not diagnose or treat; we strongly suggest a doctor or student support. Answers stay on the phone.
- Public v1 combines optional HealthKit data with the weekly check-in, in `ios/CalmCampus/Health/`: sleep, sleep regularity (how far the middle of the night moved from one night to the next, worked out from the same sleep samples by `SleepRegularity`), steps, State of Mind (iOS 18+), resting heart rate, exercise minutes, time in daylight, mindful minutes and heart rate variability, the set and order in `HealthMetric`. The set follows the research in `reports/Health data for student wellbeing.md`: walking and running distance, active energy, average heart rate and respiratory rate were removed because they repeat steps, are the least accurate, or mostly move with activity or illness; do not add wrist temperature, blood oxygen or VO2 max for the same reason. Read only (never write to Health), only the types the app shows (Apple rejects reading data the app does not use), asked for only when the person taps "Connect Apple Health (optional)" on the welcome Apple Health step or later in the app ("Not now" skips it), processed only on the phone and never stored (only the `settings.health` choice is saved). It shows numbers next to the person's own usual and never changes the check-in result. The app works the same when Health is denied, unavailable or empty. The privacy policy at docs.calmcampus.app/privacy (CalmDocs repo) lists these types: update it there before adding or removing one. Screen time is planned. No accounts, no analytics, no tracking.
- Support works in any country: the country picker (welcome, Support, About) sets the emergency number and helplines. The privacy policy lists the stored settings (language, country, institution, reminder, Health choice, welcome seen): update it before storing anything new. Keep the earlier daily check-in planner in ios/Legacy/ (do not delete it).
- No detection or "early signs" claims, no claim the app finds burnout, and no claim it gets students to seek help.
- User-facing copy: no em dashes or en dashes, and keep the ù in Braùn. `WordingTests` enforces the banned words (detect, diagnosis, early signs, burnout, time in seconds) and both dashes across all three languages; add new copy to `Strings.swift` so it is checked.
- Scoring counts yes answers only (0 steady, 1 notice, 2 support, 3+ care). Never show a count like "3 of 4".

## CalmTeams by CalmCampus

The same app for people at work, as a second target (`CalmTeams` in `ios/project.yml`) built from the same sources with the `CALMTEAMS` flag. `App/Product.swift` says which app is running. Its own bundle id (`app.calmcampus.teams`), name, build number (`TEAMS_PROJECT_VERSION`), Health permission texts and icon (`ios/CalmTeams/Resources`; the icon is drawn in `design/brand/logo/calmteams`: two rings sharing a tangent on the right and a terracotta dot, on ink).

- The first screen asks for a company code (never a list of companies, so there is no public customer list and nobody lands on a company's support by picking a name). "I don't have a code" goes on with the national helplines only. The code can be entered, changed or removed later in Support and About.
- `Support/Companies.swift`: a company is a code plus an `Institution` (services, the service for each result, local lines), shown in Support and on the result screen. `Companies.listed` stays empty until a company agrees in writing, and its contacts are only those it gives. Debug builds add an example company (code EXAMPLE) with no contacts.
- Wording: `Localization/TeamsStrings.swift`. `teamsTable` replaces student wording with a work version (planning question, connection question, care text, welcome, about, the exams mark), `companyTable` holds the texts only CalmTeams shows, and shared texts get the name CalmTeams. Tests check every CalmTeams text with the same wording rules and that none talks about studies.
- The employer never sees answers, the week or Health data, and the app sends nothing anywhere. No reports to companies, not even group totals.
- The company code is a new stored setting: CalmTeams needs its own privacy policy in CalmDocs before any upload.

## Commands

```bash
cd ios && xcodegen generate && open -a Xcode CalmCampus.xcodeproj
xcodebuild test -project ios/CalmCampus.xcodeproj -scheme CalmCampus \
  -destination 'platform=iOS Simulator,name=CC Test iPhone'
# CalmTeams builds from the same sources; the tests above cover both apps.
xcodebuild build -project ios/CalmCampus.xcodeproj -scheme CalmTeams \
  -destination 'platform=iOS Simulator,name=CC Test iPhone' CODE_SIGNING_ALLOWED=NO
```

`.xcodeproj` files are generated from `project.yml` (XcodeGen) and gitignored. Edit `project.yml`, not the project.

CI (`.github/workflows/ci.yml`) runs the iOS unit tests on `macos-15` with `CODE_SIGNING_ALLOWED=NO`.

## Principles

- **All data stays on-device.** No cloud AI or analytics. On-device AI only (Apple Foundation Models / Gemini Nano), and not in public v1. The old Flutter version sent user text to Groq: do not reintroduce that.
- **No synthetic data in the product.** Every signal is real, missing, or unavailable; never fabricated. Labelled examples belong only to the web reviewer previews in CalmUni.
- **Check-in questions:** never change a question `id`; bump `version` when wording or options change. No clinical screeners (PHQ/GAD, scored cutoffs) or self-harm items. Every question is skippable.
- **Wellness wording, not medical claims** ("supports", not "detects burnout") - EU MDR risk, and Apple guideline 1.4.1.
