<div align="center">
  <img src="assets/icon/icon.png" alt="Boredom logo" width="120" />
  <h1>Boredom: Turn Boredom Into Missions</h1>
  <p><b>Turn boredom into real-world missions (Flutter) with XP, levels, streaks, quest chains, and achievements. Fully offline.</b></p>

  <a href="https://github.com/nekonaru/boredom/releases"><img src="https://img.shields.io/github/v/release/nekonaru/boredom?style=flat-square&color=blue" alt="Release" /></a>
  <a href="https://github.com/nekonaru/boredom/actions/workflows/build-apk.yml"><img src="https://github.com/nekonaru/boredom/actions/workflows/build-apk.yml/badge.svg" alt="CI" /></a>
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=flat-square&logo=android&logoColor=white" alt="Platform" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" alt="License" />
  <img src="https://img.shields.io/badge/Status-Active-brightgreen?style=flat-square" alt="Status" />
</div>

<br />

**English** | [Bahasa Indonesia](README.id.md)

> [!NOTE]
> Boredom works fully offline. Everything (XP, level, streak, history, achievements, custom missions, favorites) is stored locally on your phone, and backups work by copying text, never by uploading.

---

## Table of Contents

- [About](#about)
- [Features](#features)
- [Requirements](#requirements)
- [Installation](#installation)
- [Usage](#usage)
- [Display Language](#display-language)
- [Project Structure](#project-structure)
- [Development](#development)
- [Testing](#testing)
- [Continuous Integration](#continuous-integration)
- [FAQ](#faq)
- [Author](#author)
- [License](#license)

---

## About

**Boredom** is a tiny Flutter game for everyday life, not a productivity app. Pick your **mood**, **free time**, **location**, and **energy**, tap **I'M BORED**, and get one concrete mission you can do right now (never generic advice). **Accept** it for XP, or **reroll** (3x per day) when it does not fit. XP levels you up through absurd titles, from "Bored" to "The Final Boss of Boredom".

There is also **Chaos Mode**, which ignores every filter so anything can come out.

> _"You are bored. So... what now?"_

---

## Features

### Missions

| Feature | Description |
|---------|-------------|
| **Mission generator** | Random mission from an 85-mission catalog, matched to mood, time, location, energy, and difficulty, weighted toward least-played categories, with seasonal missions and smart fallback so you always get one |
| **60-second flow** | Say how you feel, get one short mission, start an optional timer, and confirm with one tap |
| **Focus mode** | Full-screen timer for the active mission with a progress ring, pause and resume |
| **Swipe shortcuts** | Swipe right to accept and left to reroll in the mission sheet |
| **Session plan** | Queue up to three short missions for the next hour in the Plan deck |
| **On this day** | Resurfaces completions from the same day a week, a month or a year ago |
| **Daily question** | One bilingual reflection prompt per day, saved to your journal |
| **Personal bests** | Longest streak, busiest day and favourite hour in one card |
| **Mood insight** | The category that most often leaves you in a great mood |
| **Boredom Wrapped** | A shareable year view of real things, top category and rank |
| **Which one chooser** | Pick between two missions when you cannot decide |
| **Progressive Home** | Advanced sections appear after five real wins or on demand, so the first screen stays focused |
| **Focused onboarding** | Three steps state the benefit, ask one preference and offer the reminder, then hand off to a real mission |
| **Reflection after a win** | One prompt after finishing asks how you feel, with an optional note saved to your journal |
| **Preference memory** | Mission cards explain why something fits, and repeatedly skipped missions stop appearing |
| **Rank identity** | Your current rank and the XP to the next one show on Home |
| **Resume card** | A mission left active across tabs is one tap away |
| **Timely reminders** | The daily nudge matches the hour it fires at, in your language |
| **Shareable week** | Share the weekly recap as text with real things, missions and XP |
| **Signature hero** | Home leads with one large accessible orb action |
| **Zone layout** | Home groups content into compact rows that expand one at a time, so every feature is one tap away without a wall of cards |
| **Progressive disclosure** | Long screens fold their advanced sections behind one expandable row |
| **Readable accent text** | Text in the brand accent uses a tone that meets contrast, while fills keep the brand color |
| **Tablet layout** | Content stays a readable column on every screen, on wide displays |
| **Tab restoration** | Reopens on the same tab after Android restarts the app |
| **One day clock** | A single timer keeps every screen on today's date |
| **Chaos Mode** | Ignores all filters, unlocks chaos-only missions |
| **Accept / reroll** | Accept missions for XP, reroll up to 3x per day plus earned tokens |
| **Quick wins** | Narrow rolls to missions of 15 minutes or less |
| **Only favorites** | Restrict rolls to pinned missions, with a safe fallback when none exist |
| **Time of day** | Let morning, afternoon, evening, or night nudge the mission length |
| **Mission packs** | Four themed packs that steer rolls toward a mood or goal |
| **Difficulty filter** | Narrow rolls to one to five stars, with a safe fallback |
| **Inbox and decks** | Save missions, group them into decks, and roll a whole deck |
| **Reroll tokens** | Streak milestones grant bonus rerolls on top of the daily budget |
| **First mission bonus** | The first active mission of each day pays a small XP bonus |
| **Weekly challenge** | One rotating challenge per ISO week with a larger reward |
| **Bingo** | A weekly category card marked by your completions |
| **Custom missions** | Create your own missions with your own XP rewards |
| **Favorites** | Pin catalog missions to find them again fast |
| **Dislikes** | Downvote missions so the generator stops rolling them |
| **Mute categories** | Silence a whole category when you are not interested |

### Progress and Rewards

| Feature | Description |
|---------|-------------|
| **Outcome tracking** | Say whether you actually did it: done, partly, or skipped. Partial pays 60 percent, skipped pays nothing and never advances your streak |
| **XP and levels** | Progressive curve with absurd level titles, double XP every weekend |
| **Streaks** | Daily streak plus longest streak, with a 1-day grace period, freeze tokens, and an at-risk warning |
| **Milestone bonus** | Extra XP every time you cross a 10-level boundary |
| **Quest chains** | 4 multi-step arcs ("Touch Grass Arc", "Creator Arc", "Reset Arc", "Deep Work Arc") with a big final reward |
| **Achievements** | 35 achievements, progress-based and event-based (like "Night Owl"), filterable by state |
| **Daily challenge** | One special challenge per day, same for everyone on the same date, big XP reward |

### Statistics and History

| Feature | Description |
|---------|-------------|
| **Follow-through stat** | The share of tracked missions you really carried out, with a dash until you have data |
| **Statistics** | Last-7-days and last-30-days charts drawn dependency-free, average XP per active day, busiest weekday, per-category distribution, reroll and chaos totals |
| **Weekly recap** | Missions, XP, and streak visible straight on Home |
| **Weekly insights** | What your history says about you: week over week, your productive hour, the category you bail out of, average XP. Renders nothing rather than guessing |
| **History search** | Filter completed missions by title or category, then narrow by date (today, 7 days, 30 days, all) and by outcome |
| **Journal reflections** | Add a private note and mood to a completed mission, carried in backups |
| **Do it again** | Reopen a catalog mission from History without paying XP until you accept it again |
| **Quick find** | Search missions, history, reflections and saved ideas from one sheet on Home |
| **Difficulty feedback** | Rate a mission after doing it, and missions rated too hard stop being pushed |
| **Achievement search** | Filter the achievement grid by title or description |
| **Bingo celebration** | Completing a bingo line gets its own celebration |
| **Journal viewer** | Search and filter reflections by mood or tag, read them newest first, edit or delete with confirmation, pin your favourites, and see the linked mission |
| **Someday list** | Collect things you want to try in Collection and turn one into a custom mission |
| **Persistent history filters** | Search, date range, outcome and sort survive tab switches and clear in one tap |
| **Filtered deep links** | Internal links open History with a date, outcome or category filter already applied |
| **Mastery progress** | Category mastery rows show progress to the next level and open filtered history on tap |
| **Category titles** | Mastery rows carry a title from Curious to Master |
| **Category radar** | A six-axis radar shows your strongest categories, normalized |
| **Bingo countdown** | The bingo card shows days left in the week and progress to the next line |
| **Monthly calendar** | See which days you were active in the current month |
| **Collection tab** | Optional sixth tab grouping decks, bingo, mastery, calendar and reflections |
| **Quick links** | Validated internal links jump between sections without an OS URL scheme |
| **Data transparency** | History states how many entries are stored and how many you are viewing, dates show the year when it differs, and orphaned favorites can be cleaned up |

### Data and Safety

| Feature | Description |
|---------|-------------|
| **Undo** | 5-minute window to restore the last completion |
| **Full undo** | 5-minute undo for missions, daily challenges, chain steps, and custom missions |
| **Backup and restore** | Export all local data as text, preview before import, import back (phone-switch friendly, no account needed) |
| **CSV export** | Share completion history as a CSV file |
| **Backup validation** | Restores are checked for size, depth, and invalid values before applying |
| **One-pass restore** | Preview and import share a single validated parse of the backup |
| **Off-thread restore** | Large backups are validated in a background isolate so the UI keeps its frame rate |
| **Batched writes** | Undo and restore persist independent keys in one concurrent round trip |
| **Undo window** | Choose a 5, 15, or 30 minute undo window |

### Reminders and Sharing

| Feature | Description |
|---------|-------------|
| **Daily reminder** | One notification a day at the time you choose, off by default |
| **Streak nudge** | An optional one-shot reminder when the streak is at risk |
| **Quiet hours** | A silent window, even across midnight, for the daily reminder |
| **Backup age banner** | A gentle nudge on Home when the last backup is a month old |
| **Share card** | Render any mission into a 1080x1080 PNG card, or copy it as text |
| **Monthly recap** | Share a generated PNG summary of missions, XP, streak, and top category |
| **Notification routing** | Tapping a reminder opens the matching section through a strict internal whitelist |
| **Localized channels** | Notification channel labels follow the active language |

### Appearance and Feel

| Feature | Description |
|---------|-------------|
| **English and Indonesian UI** | English by default, switch to Bahasa Indonesia in Profile |
| **Light and dark themes** | Dark by default, light mode plus 5 accent colors in Profile |
| **Haptic feedback** | Tiny vibration on taps and completions, toggleable |
| **Accessible controls** | Every icon button has a screen reader label and a 44x44 touch target, plus one-time hints |
| **System font scale** | Follows the Android text size setting and multiplies it with the in-app choice |
| **Measured contrast** | Every text color, surface and accent is checked against WCAG ratios by a test |
| **Queued celebrations** | XP, level up and achievement moments play one after another |
| **Predictive back** | The Android back gesture animates with the system |
| **Large text checked** | Home, Profile, Stats, Collection, Achievements, History and the mission sheet are tested at 1.0, 1.3 and 2.0 text scale for overflow |
| **Haptic vocabulary** | Distinct pulses for starting focus, finishing a mission and accepting an action |
| **Complete localization** | All user-facing text follows the selected language, guarded by an automated audit |
| **Design tokens** | Spacing, radius, typography and surface values come from one shared kit |
| **Reduced motion coverage** | Every animation follows the reduce motion setting in Profile |
| **Themed share cards** | Shared PNG cards use the active theme palette |
| **Collapsible filters** | History filters fold into one disclosure with an active count |
| **Persistent undo chip** | Undo stays on Home with a live countdown matching your undo window |

---

## Requirements

| Dependency | Minimum Version | Notes |
|------------|-----------------|-------|
| **Flutter** | 3.47 | Stable channel, required only to build from source |
| **JDK** | 17 | Required only to build from source |
| **Android SDK** | API 34+ | Required only to build from source |
| **Android device or emulator** | Android 8.0 (API 26) | Required to run the app |

> [!TIP]
> If you only want to play, you do not need Flutter, JDK, or the Android SDK. Download the APK from the [Releases](https://github.com/nekonaru/boredom/releases) page instead.

### Never used a terminal? Start here

<details>
<summary><b>How to open a terminal on Windows</b></summary>

1. Press the **Windows** key, type `PowerShell`, then press **Enter**
2. A blue window opens. That is where you type commands
3. Every `flutter ...` or `git ...` command in this guide is typed in that window, followed by **Enter**

</details>

---

## Installation

### Option A: Download the APK (easiest)

1. Open the [Releases](https://github.com/nekonaru/boredom/releases) page
2. Download the APK matching your device (`app-arm64-v8a-release.apk` for most modern phones, `app-armeabi-v7a-release.apk` for older 32-bit ones)
3. Open it on your phone, allow installs from unknown sources if asked

### Option B: Build from source (for development / to read or change the code)

#### 1. Get the project code

<details>
<summary><b>I have Git installed</b></summary>

```bash
git clone https://github.com/nekonaru/boredom.git
cd boredom
```

</details>

<details>
<summary><b>I don't have Git</b></summary>

1. Open the repository page on GitHub
2. Click the green **`Code`** button, choose **`Download ZIP`**
3. Extract the ZIP to a folder of your choice
4. In the terminal, go into the extracted folder, for example:

```bash
cd Downloads/boredom-main
```

</details>

#### 2. Install dependencies and verify

```bash
flutter pub get
flutter analyze
flutter test
```

> [!IMPORTANT]
> `flutter analyze` must report **No issues found** and all tests must pass.

For all three steps in one command, run `bash scripts/verify.sh`. It analyzes, tests, and builds the release APKs.

#### 3. Build the APK

```bash
flutter build apk --release --split-per-abi
```

The results are at `build/app/outputs/flutter-apk/` (`app-arm64-v8a-release.apk` and friends).

---

## Usage

### First launch

1. Read the one-line promise, then go through three short steps: pick a mood and decide whether you want the daily reminder
2. On Home, tap the orb and say how you feel: tired, restless or curious
3. Do the short mission it offers, then confirm. The full filter set appears after a few wins, or right away under More

### Everyday use

- **Home** keeps today's actions and progress in two calm zones that expand one at a time
- Open **Missions** for quest chains, custom missions, favorites, filters and searchable history
- Check **Stats** for charts, bingo, mastery, the radar, personal bests and Wrapped
- Use **Collection** for decks, the daily question, the calendar and your someday list
- Switch language, set quiet hours or back up your data from **Profile**

---

## Display Language

The app UI (menus, buttons, messages, and settings) is available in **English** (default) and **Bahasa Indonesia**.

1. Open **Profile**
2. Under **Language**, pick **English** or **Bahasa Indonesia**
3. The choice is remembered between sessions

---

## Project Structure

```
boredom/
├── lib/
│   ├── main.dart                 # entry point, providers, MaterialApp + locale
│   ├── l10n/
│   │   └── app_strings.dart      # English (source of truth) + Indonesian tables
│   ├── models/                   # Mission, UserProgress, CompletedMission, Achievement,
│   │                             # JournalEntry, SavedMission, WishItem, ranks, packs
│   ├── providers/                # BoredomProvider (game state), LanguageProvider,
│   │                             # ThemeProvider (theme, accent, motion, font scale)
│   ├── screens/                  # Home, History, Stats, Achievements, Profile,
│   │                             # Collection, RootShell, Onboarding
│   ├── services/                 # catalogs, generator, storage, backup + validation,
│   │                             # reminders, bingo, mastery, insights, day clock, CSV
│   ├── utils/                    # theme and palette, date formatting, haptics
│   └── widgets/                  # design kit, mission sheet, focus, journal, charts,
│                                 # per-wave sections, accessible controls
├── test/                         # unit and widget suites: a regression file per
│                                 # version, design audits (contrast, tokens, motion,
│                                 # text scale) and backup hardening
├── assets/
│   └── icon/                     # app icon (PNG master + launcher mipmap PNGs)
├── android_res_extra/            # launcher icon + splash drawn into the APK by CI
├── .github/
│   └── workflows/
│       ├── build-apk.yml         # CI: analyze + build APK on push and pull request
│       └── release.yml           # release: test + split APKs attached to each v* tag
├── scripts/
│   └── verify.sh                 # one command: analyze, test, build release APKs
├── pubspec.yaml
├── DESIGN.md                     # design system: palette, type, spacing, components, rules
├── CHANGELOG.md                  # changelog (English)
├── CHANGELOG.id.md               # changelog (Bahasa Indonesia)
├── LICENSE
├── README.md                     # main documentation (English)
└── README.id.md                  # documentation (Bahasa Indonesia)
```

---

## Development

### Adding a new user-facing string

1. Add the EN/ID pair to `lib/l10n/app_strings.dart` (English first)
2. If it is catalog content (mission, achievement, challenge, chain step), add the `titleId`/`descriptionId` fields next to the English ones
3. Use it via `context.str.yourKey` or `localizedTitle(en: ..., id: ..., code: ...)`
4. No codegen step needed (`flutter gen-l10n` is intentionally not used, to keep the build light)

---

## Testing

Unit and widget tests cover the level curve, the mission generator, localization and every shipped feature wave, plus design audits for contrast, tokens, motion and text scale, and backup hardening against hostile input.

Static verification before every push:

```bash
flutter analyze
flutter test
```

| Check | Requirement |
|-------|-------------|
| `flutter analyze` | Must report **No issues found** (zero errors, zero warnings) |
| `flutter test` | All tests must pass |

---

## Continuous Integration

| Workflow | Purpose |
|----------|---------|
| `build-apk.yml` | Analyze and build APK on push and pull request |
| `release.yml` | Test and attach split APKs to each `v*` tag |

Launcher icon and splash from `android_res_extra/` are drawn into the APK by CI.

Icon sources live in `assets/icon/` (`icon.png` 1024x1024 full-bleed design, `icon_foreground.png` adaptive foreground). The vector-free PNG masters are copied into `android_res_extra/` (`drawable/ic_launcher_foreground.png` + `launcher/mipmap-*/ic_launcher.png`), which the CI workflows draw into the APK. `flutter_launcher_icons` can regenerate masters from the same `assets/icon/icon.png`.

---

## FAQ

<details>
<summary><b>Is my data sent anywhere?</b></summary>

No. Everything (XP, level, streak, history, achievements, custom missions, favorites) is stored locally with SharedPreferences. Backup works by copying text, never by uploading.

</details>

<details>
<summary><b>I switched phones. How do I move my progress?</b></summary>

Open **Profile**, tap **Export data**, save the copied text somewhere safe. On the new phone, open **Profile**, tap **Import data**, paste the text.

</details>

<details>
<summary><b>The same missions keep coming out?</b></summary>

Rolls skip missions completed in the last 7 days when alternatives exist. If everything was recently completed, the generator falls back gracefully instead of showing nothing.

</details>

<details>
<summary><b>How do I change the language?</b></summary>

Profile, section **Language**, pick English or Bahasa Indonesia. English is the default.

</details>

---

## Author

<div align="center">

| [![Nicolas Dwi Dharma](https://github.com/github.png?size=100)](https://github.com/nekonaru) |
|:---:|
| **Nicolas Dwi Dharma** |
| [github.com/nekonaru](https://github.com/nekonaru) |

</div>

---

## License

Distributed under the **MIT License**. See [`LICENSE`](LICENSE) for more information.
