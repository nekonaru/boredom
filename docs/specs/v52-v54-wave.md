# Spec: Boredom v5.2 to v5.4 wave

Goal: deepen Boredom into a collection and mastery game with mission packs, decks, a reroll economy, then reflection, rituals, quality, and accessibility. Fully offline, no new runtime dependency, no account, no server.

## Inputs
- State at `v5.1.0`: 64 missions, SharedPreferences state, backup version 2, five tabs.
- Existing tests under `test/`, CI workflows under `.github/workflows/`.

## Outputs
- Tagged releases `v5.2.0`, `v5.3.0`, and `v5.4.0`, each with bilingual changelog entries and both APKs attached.
- `v5.2.0`: mission packs, new categories, difficulty filter, mission decks, reroll tokens, mood check-in, distinct haptics, fuller backups.
- `v5.3.0`: daily ritual, journal viewer, bingo, quest chain builder, weekly challenge, streak and rank rewards, category mastery, history calendar, achievement filters, notification actions, CSV export, import preview.
- `v5.4.0`: backup version 3 with validation, undo window setting, optional sixth tab, internal deep links, coachmarks, accessibility pass.

## Constraints
- English is the source. Indonesian is a translation.
- No em dash, no en dash, no emoji in docs, README, changelogs, or release notes.
- Old backups must keep importing. New fields are additive and default safely.
- `flutter analyze` reports zero issues and all tests pass before merge and tag.
- Pipeline mode is `pr`: branch, commit, push, PR, CI, squash auto-merge. Tag only after CI is green on master.
- Security gate runs before every release. Local reports stay out of git.

## Done criteria a machine can check
- `flutter analyze` exits 0 with no issues.
- `flutter test` exits 0 with all tests passing.
- New state fields round trip through `exportBackup` and `importBackup`, and a v1 backup still imports with defaults.
- `pubspec.yaml` version and `kAppVersion` match each tag.
- Release title is exactly `Boredom vX.Y.Z`.
- Release body contains `# English`, `# Bahasa Indonesia`, a one-sentence summary per language, and `## Install / Update`.
- `gh release view <tag> --json assets` lists both APK files.
- Every changed file is free of U+2014 and U+2013.
