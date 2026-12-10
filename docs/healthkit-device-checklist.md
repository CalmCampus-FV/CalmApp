# Apple Health: manual check on a real iPhone

Run on a real iPhone with a dev or TestFlight build signed with the paid team. This needs the config PR merged and the App ID with HealthKit enabled.

- [ ] Fresh install: welcome screen, no Health sheet, no notification sheet.
- [ ] Check-in tab: Apple Health card with "Connect Apple Health (optional)".
- [ ] Tap Connect: the system Health sheet appears, shows the usage text from InfoPlist.strings word for word in the device language, lists only Sleep and Steps, and has no write category (the write purpose string exists only because Apple requires it; the app asks for no write access).
- [ ] Allow both: after a moment the card shows past 7 days sleep and steps (with a Watch or manual entries in Health), or "not enough days yet" next to the usual line.
- [ ] Deny both on a second fresh install: card shows the no-data state, and the check-in, result, history, support, reminder and delete all work, no crash.
- [ ] Allow only steps: only the steps row shows. Allow only sleep: only the sleep row shows.
- [ ] Switch access off later in Settings, Privacy and Security, Health: reopen the app, no crash, no stale numbers.
- [ ] Airplane mode: identical behaviour.
- [ ] Switch the in-app language en, nl, fr: all card text switches; the system sheet stays in the device language.
- [ ] Largest accessibility text size and VoiceOver: card readable, rows read as sentences, nothing cut off.
- [ ] Delete my data: card returns to the connect state; confirm the About text about iOS managing Health access.
- [ ] Settings, Privacy and Security, Health, CalmCampus shows only Sleep and Steps read access, nothing else.
- [ ] The weekly check-in result level is identical with and without Health connected.
