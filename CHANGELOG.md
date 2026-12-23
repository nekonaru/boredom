# Changelog

## v12.0.0

A full visual redesign: the field guide becomes an editorial field journal, with a display serif, layered paper surfaces, a custom bottom dock and motion that stays calm.

## New features

- **Fraunces display face.** Headlines, page titles, hero numbers, the mission card and celebrations now use a bundled editorial serif; body text keeps the compact UI face.
- **Floating bottom dock.** The stock navigation bar is replaced by one paper strip with a sliding accent indicator, growing icons and labels that stay readable at large text scales.
- **Mission deck hero.** The hero orb becomes a layered card deck with a dotted field texture, a die stamp and press feedback.

## Improvements

- **Warmer, deeper palette.** Ink, paper and raised paper are retuned in dark, light and true black, and the hairline is tinted from the ink so it stays visible in light mode.
- **Softer shape language.** Every radius steps up, from chips to sheets, and cards read as paper slips instead of flat gray boxes.
- **One editorial voice.** Page headers, section labels with an accent tick and rule, zones, rows, chips, empty states and sheets now share the same visual grammar.
- **Flatter secondary cards.** Quest chains, the weekly summary, weekly insights, the daily challenge and the achievement grid now use hairline-separated rows and editorial labels instead of nested cards.
- **Readable status messages.** Snackbars with a semantic fill pick a black or white label from the fill, so a green success message stays legible.
- **Share cards in the new voice.** The mission and monthly share images now use the display face, palette-aware text in every theme, and a measured layout that cannot overlap on long titles.
- **Smoother tabs.** Switching tabs keeps each tab alive, so scroll positions survive, and the incoming tab fades and slides in instead of remounting the whole stack.
- **Motion that feels physical.** Strong ease-out curves, press-scale feedback on filled buttons, an animated XP track and a fading hero entrance, all still routed through the reduce-motion setting.
- **Redesigned onboarding.** A stamped illustration card, an editorial title, segmented progress and the shared primary button.

## v11.9.0

The last decorative emoji in chrome become icons, and screen readers stop announcing decoration.

## Improvements

- **Quest chain, mood insight and Wrapped use Material icons.** The remaining chrome emoji are gone; mission and achievement emoji stay.
- **Decorative emoji are hidden from screen readers.** Empty states and celebrations announce their text only, not the illustration.

## v11.8.0

A design pass against the project's own design system: chrome gets real icons and depth gets honest.

## Improvements

- **Material icons instead of chrome emoji.** Stats metric cards, Profile stats and settings, the weekly summary, Home quick filters and onboarding now use consistent thin icons. Mission, achievement, challenge and pack emoji stay, because they are content.
- **No decorative halo.** The hero orb dropped its zero-offset glow, so depth comes from the gradient alone.
- **A written design system.** `DESIGN.md` now records the palette, type scale, spacing, shapes, components and the rules behind them, so future work stays on brand.

## v11.7.0

History joins the calm layout and the localization guard gets stricter.

## Improvements

- **History is calmer.** Favorites and custom missions now fold into disclosure rows, so the screen opens on the mission list instead of a long wall.
- **Stricter localization audit.** The test now also catches direct `Text('literal')` calls, the blind spot that once hid a hardcoded English line. The codebase passes it with no offenders.

## v11.6.0

The painted charts now speak, and the last hardcoded English line is gone.

## Improvements

- **Charts are readable by screen readers.** The category radar and the activity heatmap expose a text summary with the real numbers instead of being silent painters.
- **Heatmap summary is localized.** The "365 days of activity" line now follows the selected language.
- **Filter disclosure announces its state.** The History filter row reports expanded or collapsed like the other disclosures.

## v11.5.0

Accessibility and empty states get their last rough edges smoothed.

## Improvements

- **Section titles are headings.** Screen readers can now jump between sections instead of reading everything linearly.
- **Native tab haptics.** Switching tabs gives a short selection click when haptics are on.
- **Empty states offer a way out.** An empty journal opens the 60-second flow, and a filtered achievement grid clears the search and filter in one tap.
- **Mission sheet joins the text scale matrix.** It is now tested at 1.0, 1.3 and 2.0 like the main screens.

## v11.4.0

Small finishing touches on top of the redesign.

## Improvements

- **Expanded state is announced.** Screen readers now hear whether a disclosure row is expanded or collapsed.
- **Undo chip cannot overflow.** At very large text sizes its label ellipsizes instead of breaking the pill.
- **Fewer emoji in chrome.** The filter header, streak warning and backup banner use Material icons, while mission content keeps its emoji.
- **History joins the text scale matrix.** Five screens plus History are now checked at 1.0, 1.3 and 2.0.

## v11.3.0

The redesign wave is finished: the last screens join the calm layout and every accent text is readable.

## Improvements

- **Collection joins the zones.** Bingo and category mastery now live under one More collection row instead of standing as separate cards.
- **Readable accent text.** Text drawn in the brand accent now uses a derived tone that meets 4.5:1 contrast in every theme, while fills, icons and borders keep the original brand color. Nineteen text spots were updated.

## v11.2.0

The redesign wave closes with a wider safety net and less dead weight.

## Improvements

- **Text scale matrix covers five screens.** Home, Profile, Stats, Collection and Achievements are now tested at 1.0, 1.3 and 2.0, and the achievement header overflow it found is fixed.
- **Dead motion code removed.** Three unused animation helpers and their widget were deleted, keeping the kit lean.

## v11.1.0

The calm layout spreads to the rest of the app.

## New features

- **Shared disclosure.** One component folds a long tail of content into a single row, in place, with an animated expand.

## Improvements

- **Stats is shorter.** Bingo, mastery, radar, bests, mood insight and Wrapped now live under one More stats row instead of six stacked cards.
- **Profile is shorter.** Navigation, muted categories and custom categories fold into More settings, while backup, about and reset stay visible.

## v11.0.0

Home is redesigned to be calm: the same features, far less noise.

## New features

- **Zone layout.** Home groups its content into Today and Progress zones made of compact rows, and expands one row at a time.
- **Identity row.** Rank, streak, completions and tokens share one quiet line instead of a header chip plus a stats card.
- **Shared zone components.** `AppKit.zone` and `AppKit.row` give every screen the same grouping surface.

## Improvements

- **Fewer competing cards.** Daily challenge, ritual, weekly challenge, prompt, week summary, plan, memories and insights are now rows that expand inline.
- **Calmer hero.** The orb shadow is softer and the repeating pulse is gone, so motion happens once, not forever.
- **Nothing removed.** Every feature stays reachable by expanding its row.

## v10.1.0

Your notes and your someday list now belong to you properly.

## New features

- **Journal tags.** Label a reflection with up to five tags, see them on the card, and search them.
- **Pinned reflections.** Pin a reflection so it stays on top of your journal.
- **Someday list.** Collect things you want to try in Collection, then turn any of them into a custom mission with one tap.

## Improvements

- **Everything travels.** Tags, pins and the someday list are included in backups, and old entries without them still load.

## v10.0.0

Finding things and telling the app what worked both got easier.

## New features

- **Global search.** One box now searches missions, history, reflections and saved ideas, with each result group labelled and tappable.
- **Achievement search.** Filter the achievement grid by title or description.
- **Difficulty feedback.** Rate a mission as too easy, just right or too hard, and the rating rides your completion. Missions you rate too hard stop being pushed until you rate them better.
- **Bingo line celebration.** Completing a bingo line now gets its own celebration.

## v9.2.0

The app now proves it holds up at the largest text size Android allows, and short actions feel right in the hand.

## Improvements

- **Text scale matrix.** Automated tests render Home and Profile at 1.0, 1.3 and 2.0 and fail on any overflow, and the hero orb now clamps its decorative text instead of breaking.
- **Haptic vocabulary.** Starting or pausing a focus timer taps, while finishing a mission or focus session gives the stronger accept pulse, all honouring the haptics setting.

## v9.1.0

The app now behaves like a well-restored Android app: one clock, one layout, and state that survives death.

## New features

- **Tab restoration.** After Android kills the process, the app reopens on the tab you were on.

## Improvements

- **One day clock.** A single midnight timer and resume observer feed Home, History and Stats, so no screen shows yesterday's data.
- **Tablet width everywhere.** History, Stats, Profile, Collection and Achievements now share the readable centered column that Home already had.

## v9.0.0

The visual language is now measured, not just chosen, and celebrations line up instead of piling up.

## New features

- **Contrast audit.** A test computes WCAG ratios for every text color, surface and accent, and the palette is fixed where it failed.
- **Readable accent text.** Text drawn in the accent color now uses a derived tone that reaches 4.5:1, and button labels pick the stronger of black or white.
- **Lighter light theme accents.** On white the brand accent is darkened just enough to stay visible as a graphic.
- **Celebration queue.** XP, level up and achievement moments play one after another instead of stacking two cards and two confetti bursts.

## Improvements

- **Living orb.** The hero breathes slowly and presses in under a finger, both disabled by reduce motion.
- **Matched splash.** The Android launch background uses the app background, so there is no color flash on open.

## v8.4.0

An audit pass makes the app behave more like a native Android app and keeps every write safe.

## Improvements

- **System font size is respected.** The Android text scale now multiplies with the in-app choice instead of being replaced, clamped so the layout holds.
- **Predictive back enabled.** The Android back gesture animates with the system, in both the debug and release manifests.
- **Every action is awaited.** Completing onboarding, deleting a custom mission, abandoning a chain, resetting progress and changing font scale now finish their write before the UI moves on.
- **Focus mode is complete.** It now shows the same step checklist as the mission sheet, so you can tick steps while focusing.
- **Daily question in Collection.** The reflection prompt is reachable from both Home and the Collection tab.
- **Fewer wasted rebuilds.** The journal sheet subscribes only to the journal and coachmark state it renders.

## v8.3.0

Your categories get a personality and a shape you can actually see.

## New features

- **Category titles.** Mastery rows now show a title next to the level, from Curious to Master, in both languages.
- **Category radar.** A six-axis radar in Stats shows your strongest categories normalized against each other.

## v8.2.0

Reminders get quieter and your data gets a safety net you can see.

## New features

- **Quiet hours.** Set a window, even one that wraps midnight, where the reminder stays silent, and the schedule updates the moment you change it.
- **Backup age banner.** Home gently reminds you when the last backup is a month old, with a shortcut to Profile.

## Improvements

- **Quiet hours in backups.** The window travels with your settings, so a new phone keeps the same peace.

## v8.1.0

Your record starts giving something back: memories, a daily question, bests and a shareable Wrapped.

## New features

- **On this day.** Completions from the same day a week, a month or a year ago resurface on Home.
- **Daily question.** One bilingual reflection prompt per day, answered in a line and saved to your journal.
- **Personal bests.** Longest streak, busiest day and favourite hour in one Stats card.
- **Mood insight.** The category that most often leaves you in a great mood, from your own journal.
- **Boredom Wrapped.** A short year view of real things, top category and rank, shareable as text.

## v8.0.0

Doing the mission gets the focus it deserves, and picking one gets easier.

## New features

- **Focus mode.** A full-screen timer for the active mission with a progress ring, start, pause and resume, and one-tap completion.
- **Card reveal.** The mission card settles in with a short scale and fade instead of snapping.
- **Swipe shortcuts.** Swipe right to accept and left to reroll in the mission sheet, with the buttons still there.
- **Session plan.** Queue up to three short missions for the next hour in the Plan deck, then start them one by one.
- **Which one chooser.** Two missions side by side when you cannot decide, and the one you pick starts immediately.

## v7.3.0

The redesign wave closes with a signature hero and a layout that holds up on tablets.

## New features

- **Signature orb.** Home leads with one large circular action instead of another card, and it is exposed as an accessible button.
- **Tablet layout.** Page content stays a readable column on wide screens instead of stretching edge to edge.

## v7.2.0

The app now remembers who you are and gives you a reason to come back.

## New features

- **Rank identity on Home.** Your current rank and the XP to the next one are visible without opening Profile.
- **Resume card.** A mission left active across tabs is one tap away instead of lost.
- **Timely reminders.** The daily nudge matches the hour it fires at: morning, afternoon, evening or night, in your language.
- **Shareable week.** The weekly recap can be shared as text with your real things, missions and XP.

## v7.1.0

The app starts showing what actually worked for you, and asks one honest question after each win.

## New features

- **Reflection after a win.** After finishing a short mission, one prompt asks how you feel now, with an optional one-line note saved to your journal.
- **Preference memory.** Mission cards explain why something fits, based on categories you really finish, and stay silent until there is honest evidence.
- **Smarter generator.** Missions you skipped twice or more stop being offered, derived from history with no new stored state.
- **Outcome-based weekly line.** The weekly recap now says how many real things you did this week, not only XP and streak.

## v7.0.0

The first minute is rebuilt around one real win instead of a tour of features.

## New features

- **60-second flow.** Tap the hero, say how you feel, get one short mission, optionally start a timer, and confirm with one tap.
- **Progressive Home.** A new user sees the hero and today's stats. Packs, decks, bingo, rituals and insights appear after five real wins or when they tap More.
- **Focused onboarding.** Three steps state the benefit, ask one real preference and offer the reminder, then hand off to an actual mission.

## Improvements

- **No streak pressure for new users.** The at-risk warning stays hidden until the app has earned some history.
- **Safer celebration.** The confetti overlay reads motion and theme settings without breaking debug assertions.

## v6.3.0

The app now behaves like a proper Android citizen: notifications open the right place, and the system bars follow the theme.

## New features

- **Notification tap routing.** Tapping the daily reminder opens Home and the streak nudge opens Missions, through a strict internal whitelist with no OS URL scheme.
- **Localized notification channels.** Channel labels follow the active language and the reminder moves to the right channel when you switch.
- **Clear permission guidance.** When Android blocks notifications, the app explains exactly where to allow them instead of failing silently.

## Improvements

- **Pinned Android levels.** CI sets Android 8.0 (API 26) minimum and API 34 target explicitly, matching what the README promises.
- **Streak nudge follows the switch.** Turning reminders off also clears the one-shot streak nudge, and a language change reschedules it instead of leaving it in the old language.
- **Backups off.** The Android manifest disables cloud and ADB backup of local game state.
- **Themed system bars.** Status and navigation bar icons follow light, dark and true black themes.

## v6.2.0

Large restores no longer stutter the UI, storage writes are batched, and startup loads exactly once.

## Improvements

- **Backup parsing off the UI thread.** Import validates the payload in a background isolate, so a large backup no longer drops frames.
- **Batched storage writes.** Undo and import write independent keys in one concurrent round trip instead of many sequential ones.
- **Single startup load.** Concurrent `init()` calls join one load, and a restore during startup waits for it instead of being overwritten.
- **Journal writes are safe during startup.** Writing or deleting a reflection while the app is still loading can no longer be lost.
- **Configuration audit.** A test now checks that CI actions stay pinned, receivers stay non-exported, permissions stay minimal, and release builds stay obfuscated.

## v6.1.0

The flows get tidier: filters fold away, undo stays visible, and the app starts in the right language and theme on the first frame.

## New features

- **Collapsible history filters.** The date, outcome and sort chips fold into one disclosure with a badge for active filters and a clear action.
- **Persistent undo chip.** After a completion, an undo chip with a live countdown stays on Home for as long as your undo window allows.
- **More one-time hints.** Coachmarks now explain the undo chip and the reflection viewer in addition to mission packs.
- **Atomic startup.** Language, theme and progress load before the first frame, so there is no flash of the default look or language.

## Improvements

- **Consistent sheets.** The mission sheet now uses the same grabber, radius and safe area as every other modal.

## v6.0.0

The app gets a unified design language and one motion system that respects the reduce motion setting everywhere.

## New features

- **Shared design tokens.** Spacing, radius, typography and surface values come from one kit and are checked by an automated audit.
- **Complete reduced motion.** Celebration, step, pulse and entrance animations all follow the setting in Profile.
- **Themed share cards.** Shared PNG cards now use the active palette instead of fixed colors.
- **Consistent typography.** The theme applies the token scale to headings, body and captions.

## v5.8.0

Startup does less work, backups take one parsing pass, and CI actions are pinned.

## Improvements

- **Lazy screen construction.** Tabs are built on first visit and cached, so launch no longer creates all six screens at once.
- **Single-pass backup parsing.** Preview and import share one validated parse, with legacy backups still accepted.
- **Pinned CI actions.** Every GitHub Action is pinned to a commit SHA.
- **One-command verify.** `bash scripts/verify.sh` analyzes, tests and builds the release APKs.

## v5.7.0

Reflection, history and collection get deeper without adding a new screen.

## New features

- **Editable journal.** Search and filter reflections by mood, edit a note, delete one with confirmation, and see the linked mission title.
- **Persistent history filters.** Search, date range, outcome and sort now survive tab switches and clear in one tap.
- **Filtered deep links.** Internal links can open History with a date, outcome or category filter already applied.
- **Mastery progress.** Category mastery rows show progress toward the next level and open filtered history when tapped.
- **Bingo countdown.** The bingo card shows days left in the week and progress toward the next line.

## v5.6.0

Every existing screen now speaks the selected language and every icon button is reachable.

## Improvements

- **Complete localization.** The startup error screen, coachmark, Profile defaults, achievement pins, and custom category hint follow the active language.
- **Accessible icon buttons.** All remaining icon buttons now have screen reader labels and a minimum 44x44 touch area.
- **Localization audit.** A test fails when multi-word English text reappears in a UI slot outside the string table.
- **Distinct achievement titles.** The 50 and 100 reroll achievements no longer share the same title.

## v5.5.0

The wave closes with an optional collection tab and internal links between sections.

## New features

- **Optional collection tab.** Turn on a sixth tab that groups decks, the activity calendar, bingo, category mastery and reflections.
- **Internal deep links.** Quick links in Profile jump between sections through a validated in-app router, with no OS URL scheme.

## v5.4.0

Backups get strict validation, undo gets a setting, and the app gains one-time hints and better accessibility.

## New features

- **Backup version 3 with validation.** Restores are checked for size, depth, shape, and impossible values before anything is applied. Version 1 and 2 backups still import.
- **Undo window setting.** Choose a 5, 15, or 30 minute undo window in Profile; it survives restarts and travels in backups.
- **One-time coachmarks.** A short hint explains mission packs the first time the filters are seen. Dismissed hints stay dismissed.
- **Accessible icon buttons.** Header actions now have explicit screen reader labels and a minimum 44x44 touch target.

## v5.3.0

Boredom turns routine into rituals, with a weekly challenge, bingo, and a fuller reflection view.

## New features

- **First mission bonus.** The first active mission of each calendar day pays a small XP bonus.
- **Weekly challenge.** One of three rotating challenges per ISO week, each tied to a category with a larger reward.
- **Boredom Bingo.** A 3x3 category card for the week, marked by your completions, with eight possible lines.
- **Journal viewer.** Read all reflections in one place, newest first, with mood labels.
- **Category mastery.** See mastery levels for your most played categories on Stats.
- **Monthly activity calendar.** A seven-column day grid for the current month on Stats.
- **Achievement filters.** Show all, unlocked, or locked achievements.
- **CSV export.** Share your completion history as a CSV file through the existing share sheet.
- **Import preview.** Confirm the contents of a backup before replacing current data.

## Bug fixes

- **CSV export no longer evaluates formulas.** Fields beginning with `=`, `+`, `-` or `@` are prefixed with an apostrophe before export.

## v5.2.0

Boredom gets mission packs, decks, a deeper reroll economy, and better backups.

## New features

- **Mission packs.** Four themed packs with 12 new missions guide your rolls toward a mood or goal.
- **Three new categories.** Micro, commute, and bedtime missions with nine new entries and full Indonesian text.
- **Difficulty filter.** Narrow rolls to a difficulty from one to five stars, with safe relaxation when nothing matches.
- **Mission decks.** Group saved missions into decks, rename or move them, and roll a whole deck.
- **Reroll tokens.** Streak milestones grant bonus rerolls on top of the daily three, capped at five tokens.
- **Mood check-in.** The mood you picked before a roll is recorded with the completion and shown on the mission sheet.
- **Distinct haptics.** Accepting a mission now feels different from a light tap.

## Improvements

- **Backups are more complete.** Haptics, onboarding state, and preferred defaults now travel with a backup.
- **Localization gaps fixed.** Strings that fell back to English in Indonesian mode are translated, and a corrupted insight string is repaired.
- **Category rolls obey the same rules.** Rolling from an insight now honors season, chaos, recent-play, and dislike guards.

## v5.1.0

More ways to shape your missions, remember what they felt like, and share your progress.

## New features

- **Journal reflections.** Add a short note and mood to any completed mission from History. Entries are private, searchable, and survive backup and restore.
- **Time of day.** Pick morning, afternoon, evening, or night to nudge the mission length toward what fits the hour.
- **Only favorites.** Restrict rolls to missions you pinned, with a safe fallback when there are none.
- **Do it again.** Reopen a catalog mission from History without granting XP until you actually accept it again.
- **Quick find.** Search missions and history from one sheet on Home, then roll a result straight away.
- **Monthly recap card.** Share a generated PNG summary of missions, XP, streak, and top category.
- **Follow-through ring.** A circular progress indicator replaces the plain percentage card on Stats.
- **Boss battle chains.** Quest chains now show remaining HP that animates down with each step.
- **Insight actions.** The skipped-category insight offers a button to roll one mission from that category.
- **Streak nudge.** When reminders are on and the streak is at risk, a one-shot notification reminds you to keep it alive.

## v5.0.0

Boredom gets a new foundation: four theme modes, a calmer first run, and motion that respects your device.

## New features

- **Four theme modes.** Pick system, light, dark, or true black AMOLED. The old light/dark choice migrates automatically.
- **Text size control.** Small, normal, and large scales apply across the whole app and persist between launches.
- **Interactive onboarding.** Five short steps let you choose a mood, roll a real mission, accept a preview, and opt into a daily reminder.
- **History sorting.** Sort completed missions by newest, oldest, or most XP earned.
- **Actionable empty states.** An empty History now offers a button that rolls a mission right away.
- **Boredom ranks.** Five cosmetic tiers from bronze to mythic, derived from lifetime XP and shown on Profile.
- **Year in review heatmap.** A 365-day activity grid on Stats that reveals your consistent stretches at a tap.
- **Level-up celebration.** Crossing a level now gets its own confetti moment with the new absurd title.
- **Achievement pinning.** Pin up to three achievements to keep them close, with pins surviving backup and restore.

## Improvements

- **Shared design tokens.** Typography, spacing, radius, and motion durations now live in one place, so screens stay consistent.
- **Smoother motion.** Tab switches move in the direction you travel, XP and charts animate in, and new chips and skeletons use one animation language.
- **Reduced motion setting.** The app follows the platform setting and lets you force gentler animations from Profile.
- **Bilingual share cards.** Generated cards use the active language instead of always showing English.
- **Honest documentation.** README counts now match the actual 64 missions and 35 achievements in the code.

## Bug fixes

- **Skipped achievements no longer leak.** Completing the daily challenge now clears the transient achievement list, matching Home and History.
- **Custom mission category mapping.** A custom mission whose category matches a built-in now resolves to that category in stats.
- **Motion no longer crashes on taps.** Reduced-motion reads no longer subscribe from button handlers.

## v4.4.0

Mission steps finally respond to every tap, and every win now lands with a confetti celebration.

## New features

- **Confetti celebration on success.** Completing a mission now bursts into a confetti overlay with the XP gained, any achievement just unlocked, and an Undo button, replacing the old plain snackbar.
- **Achievement unlock animation.** Opening a new achievement shows its own animated celebration card instead of a text-only snackbar.

## Improvements

- **Clearer mission-step checkbox.** The step box now reads as a real checkbox: a hollow rounded square that fills green with a springy check pop, and the whole row is tappable with a ripple.
- **Smoother step animations.** Checkbox fill, strikethrough, progress bar, and the `x / 3 steps` counter all animate with softer easing, so the checklist no longer feels stiff.
- **All-steps-complete feedback.** Finishing the last step glows the card green and slides in an "All steps done!" banner, and the finish button relabels live.

## Bug fixes

- **Mission step checkboxes were unresponsive.** The checklist read provider state without subscribing, so tapping a box did nothing visible; it now rebuilds on every tap and the finish button updates the moment all steps are complete.

## v4.3.0

Missions are now interactive, with real steps to follow inside the sheet, and the core screens are calmer and more consistent.

## New features

- **Interactive mission steps.** Every mission now ships with three concrete sub-steps matched to what the mission actually asks; progress is shown as a live checklist inside the mission sheet so finishing a task never feels like guesswork.
- **Mission progress indicator.** The sheet shows an animated progress bar and `x / 3 steps` counter, and the primary action turns into a green "finish" state once all steps are complete.
- **Redesigned onboarding.** Each page now uses a radial accent halo behind the mascot and an animated expanding progress indicator instead of three static dots.
- **Profile hero card.** Level, XP bar, mission count, streak, total XP, and daily rerolls now live in a single consolidated hero card, with freeze tokens shown in the following card.

## Improvements

- **Cleaner Home.** The four filter rows and two toggles were collapsed into one expandable "Mission filters" card, so the primary action is no longer buried under a wall of controls.
- **Quieter Stats screen.** The duplicated "XP per category" section is removed; dark mode surface tones were lifted so cards read as discrete layers.
- **Subtle default card border.** Every card in the app now carries a 1dp border by default, so cards are visually separated on both dark and light themes without extra code per screen.
- **Release notes and changelog are regenerated automatically** from this file and its Indonesian twin, in an identical bilingual shape, which keeps every historical release in sync.

## Bug fixes

- **Black screen after accepting a mission.** The sheet used to call `pop()` on submit while the build method also scheduled one, so the sheet closed twice and the player was thrown out of the route stack; the sheet now closes itself exactly once.

## v4.2.2

A fresh, hand-drawn launcher icon arrives alongside the fully documented icon pipeline.

### Added

- **New app icon artwork.** Navy background with a teal-to-orange spiral and a star, matching the new look of the app.
- **Adaptive launcher icon pipeline.** The adaptive background and foreground are now committed as PNGs in `android_res_extra/` and are copied by the CI workflows, so the new artwork ships in every CI build (including pre-API 26 icons).

### Install / Update

- Download the `app-arm64-v8a-release.apk` from the `v4.2.2` release and install it over version `4.2.1`.

## v4.2.1

The default Flutter branding is replaced with a purple gradient die, a pip pattern, and the Boredom B lettermark.

### Added

- **New icon design.** Purple gradient background with a white die, rounded corners, a "5" pip pattern, and the Boredom "B" lettermark.
- **Launcher icon pipeline.** Added `flutter_launcher_icons` with PNG masters and adaptive icon generation for Android; the vector-based `android_res_extra/` sources were updated to match the new artwork.

### Install / Update

- Download the `app-arm64-v8a-release.apk` from the `v4.2.1` release and install it over version `4.2.0`.

## v4.2.0

Ten new low-friction Daily Wellness missions and a calmer, decluttered Home screen.

## New features

- **Daily Wellness missions.** 10 new low-friction missions (deep breaths,
  gratitude, water check, plan tomorrow, call family, green hunt, read one
  page, park sit, water plants) that anyone can actually do.
- **Smoother tab transitions.** Cross-fade animation when switching
  between Home, History, Stats, Achievements, and Profile.
- **Pulse on the primary action.** The "I'm Bored" / "Chaos Me" button
  gently pulses so new users notice it.

## Simplified UI

- **Home screen decluttered.** Streak, freeze tokens, and this week's
  missions now share one compact quick-stats card instead of four
  separate blocks. Weekly Insights moved to the bottom so it never
  crowds the primary action.

## Optimizations

- **O(1) mission catalog lookup.** `missionById()` now uses a cached Map
  instead of a linear scan, so history and inbox render faster as data
  grows.
- **Concurrent local writes.** Progress, history, daily challenge, and
  quest-chain saves now run in parallel where independent.
- **Timer cleanup.** Home screen midnight and pulse timers are cancelled
  on dispose (fixes a pending-timer test failure).

## Bug fixes

- **Profile reminder time** no longer shows a stray space between hours
  and minutes (`07:30`, not `07: 30`).
- **Custom mission tile** no longer has a duplicate edit button.
- **Weekly Insights** no longer watches the whole provider, so theme or
  filter changes don't rebuild the whole Home page.

## v4.1.0

Your usual mission filters can now be saved as persistent preferences from Profile.

## New features

- **Preferred defaults in Profile.** Pick your usual mood, time budget,
  location, and energy level from a new section in Profile. They are
  applied automatically on the first roll of every fresh session.

## Optimizations

- **Defaults persist across restarts.** Your preferred filters are saved
  to local storage, so they survive app restarts and device reboots.

## v4.0.0

The first roll of every session now respects your saved preferences.

## New features

- **Personalized defaults.** Your mood, time, location, and energy
  preferences are saved and applied on the first roll of every fresh
  session, so the first mission already feels like yours.
- **Onboarding replay.** Existing players can rewatch the walkthrough
  from Profile without it being marked unseen, so closing the app
  mid-replay cannot bring the startup gate back.
- **Three new achievements.** Reach level 100 (Beyond Boredom), roll 25
  chaos missions (Chaos Master), and reroll 100 times total (Serial
  Reroller).

## Optimizations

- **First roll uses your taste.** The generator starts from your
  preferred defaults instead of hard-coded ones, reducing wasted rerolls
  on the first mission of the day.

## v3.4.0

Visual progress tracking lands on Stats with a streak calendar and XP per category.

## New features

- **Streak calendar.** A 5-week grid on the Stats tab shows which days
  had activity, with today highlighted. No new chart package needed.
- **XP per category.** Horizontal bars on Stats show how much XP each
  category has earned, so you can see at a glance where your effort goes.
- **Weekly recap in Profile.** Missions, XP, and streak for the last 7
  days, right below your level bar.

## Optimizations

- **Active-day lookups are cached.** The calendar and charts now derive
  from a single `activeDaysLast35` getter instead of re-filtering
  history per widget.

## Bug fixes

- **Stats screen no longer rebuilds the whole list** on every provider
  notification (metric cards use `context.select` on the right fields).

## v3.3.0

Custom missions gain full lifecycle controls: edit, archive, and custom categories.

## New features

- **Edit custom missions.** Tap the edit icon on any custom mission to
  change its title, description, and XP reward without deleting and
  recreating it.
- **Archive custom missions.** Soft-delete a custom mission instead of
  removing it permanently - archived missions are hidden from the main
  list but kept in storage so their history still makes sense. Unarchive
  anytime.
- **Custom mission categories.** Create your own categories (with an
  emoji) and assign custom missions to them. Manage categories from
  Profile.
- **Archived section** in History shows archived custom missions
  separately, with an unarchive button.

## Optimizations

- **Custom mission storage is additive.** New `category` and `archived`
  fields default to empty/false, so old saves load without migration.

## Bug fixes

- **Custom mission counter no longer drifts** on edit or archive (both
  now persist immediately).

## v3.2.0

Streak freeze tokens are now visible on Home and history can be sorted by date or XP.

### Added
- **Freeze token display on Home.** Your saved freeze tokens now show at the
  top of Home so you always know how many streak-savers you have left.
- **History sort options.** History can now be sorted newest-first,
  oldest-first, or by XP earned (highest first) - tap the sort chip above
  the list.

### Fixed
- **Undo after saving to inbox no longer desyncs the counter.** Saving a
  mission to the inbox now captures an undo snapshot, so undoing restores
  both the inbox list and the `missionsSaved` counter together.

### Improved
- **History sort UI.** The sort chips above the history list make it easy
  to find old entries or high-XP completions quickly.

## v3.1.0

The daily challenge gains a streak-honest outcome selection and four new achievements.

## New features

- **Daily challenge outcome selection.** The daily challenge now offers
  "Done", "Partly done", and "Didn't do it" alongside the accept button,
  matching the mission sheet. A skipped challenge no longer advances your
  streak or counts as XP. Honesty is rewarded instead of punished.
- **Four new achievements.** Reach level 100 (Beyond Boredom), keep a
  60-day streak (Iron Streak), roll 10 chaos missions (Chaos Connoisseur),
  and reroll 50 times total (Serial Reroller).

## Optimizations

- **Milestone XP judged on actual award.** Daily challenge and quest chain
  completions now calculate milestone bonus against the XP you really
  receive (weekend double + partial scaling), so you no longer receive a
  phantom level bonus on a partial weekend mission.

## Bug fixes

- **Daily challenge milestone paid on full value.** The milestone bonus
  was computed against the full weekend-doubled XP even when a partial
  outcome paid only 60%, so you could collect a level bonus without
  actually reaching that level in total XP.
- **Quest chain milestone paid on full value.** Same fix as the daily
  challenge: milestone bonus is now judged on the actual awarded XP.

<br>

---

<br>

# Bahasa Indonesia

## Boredom v3.1.0

## Fitur baru

- **Pilihan hasil tantangan harian.** Tantangan harian kini menawarkan
  "Selesai", "Dikerjakan sebagian", dan "Tidak dikerjakan" di samping
  tombol terima, sama seperti sheet misi. Tantangan harian yang
  dilewati tidak lagi memajukan streak atau memberi XP - kejujuran
  diberi reward, bukan dihukum.
- **Empat achievement baru.** Capai level 100 (Beyond Boredom), jaga
  streak 60 hari (Iron Streak), roll 10 misi Chaos Mode (Chaos
  Connoisseur), dan reroll 50 kali secara total (Serial Reroller).

## Optimisasi

- **Milestone XP dihitung pada XP yang benar-benar diterima.**
  Tantangan harian dan langkah quest chain kini menghitung bonus
  milestone berdasarkan XP yang benar-benar Anda terima (double akhir
  pekan + penskalaan sebagian), sehingga Anda tidak lagi menerima bonus
  level hampa saat misi parsial di akhir pekan tidak benar-benar
  mencapai level tersebut.

## Perbaikan bug

- **Milestone XP tantangan harian dibayar pada nilai penuh.** Bonus
  milestone dihitung terhadap nilai XP penuh yang difold di akhir pekan
  meski hasil parsial hanya membayar 60%, jadi Anda bisa mengumpulkan
  bonus level tanpa sebenarnya mencapai level tersebut dalam total XP.
- **Milestone XP langkah quest chain dibayar pada nilai penuh.** Perbaiki
  yang sama seperti tantangan harian: bonus milestone kini dihitung
  terhadap XP yang benar-benar diterima.

UI/UX dan optimasi setelah review v3.0.0-v3.0.1. Tidak ada perubahan
format penyimpanan, jadi semua cadangan tetap kompatibel.

### Ditingkatkan
- **Design system bersama.** `AppKit` di `lib/widgets/kit.dart` mengkonsolidasikan
  spacing, radius, card, tombol, dan metrik card yang sebelumnya
  dicopy-paste antara layar. Tidak ada lagi angka ajaib berserak.
- **Home lebih rapi.** CTA "Misi Bosan" dan "Acak Sebebasnya" sekarang
  lebar penuh dengan warna yang membedakan; toggle Quick Wins dan Mode
  Chaos berbentuk bar konsisten.
- **Mission Sheet lebih bersih.** Header tombol 4x, judul/deskripsi
  tengah, dan grid outcomes yang terbaca di layar kecil & teks besar.
- **Stats & Achievements pakai metrik card yang sama**, dan Achievements
  sekarang pakai `SliverGrid` alih-alih `GridView(shrinkWrap: true)` yang
  lebih efisien.
- **History lookup O(1).** Resolusi judul/kategori riwayat sebelumnya
  memindai katalog (55 entri) per baris per build - sekarang pakai `Map`
  langsung.
- **Weekly Insights refresh saat hari berganti** melalui `context.watch`
  provider, bukan hanya saat ada penyelesaian baru.
- **Tidak ada spasi kosong mati** di bawah Home untuk pemain baru (gap
  pindah ke dalam WeeklyInsights).

### Diperbaiki
- **Toast "+0 XP" untuk misi yang dilewati** - sekarang bilang dengan
  jujur bahwa tidak ada XP dan streak tidak berubah.
- **Ketuk-ganda pada quest chain membayar dua kali** - langkah sekarang
  diklaim sebelum proses async, dengan guard in-flight.
- **Timer tengah malam tidak lagi menumpuk** setiap kali aplikasi
  dibuka kembali (tidak ada lagi N timer hidup setelah N resume).
- **ID tantangan harian dari cadangan divalidasi** - ID yang tidak ada
  dalam katalog build ini dibuang alih-alih diam-diam menimpa arc lain.
- **Riwayat di memori sekarang ikut mematuhi batas 1000 entri** seperti
  penyimpanan, jadi laporan "menampilkan N dari M" tidak lagi melanggar.
- **Filter riwayat dipindah ke modul murni** (`history_filter.dart`)
  dengan 16 test - sebelumnya method privat di widget yang mustahil
  diuji.

### Optimasi
- **Analyze bersih, 0 warning/error.** Semua perbaikan type dan tipe
  parameter dari review ulang v3.0.0 diterapkan.
- **174 test hijau** (termasuk 16 test baru history filter).

## v3.0.2

UI and optimization polish after the v3.0.0-v3.0.1 review. Storage format unchanged, so every backup stays compatible.

### Improvements
- **Shared design system.** `AppKit` in `lib/widgets/kit.dart` consolidates spacing, radius, cards, buttons, and card metrics that were previously copy-pasted between screens. No more scattered magic numbers.
- **Cleaner Home.** The "I'm Bored" and "Chaos Me" CTAs now span full width with distinct colors; Quick Wins and Chaos Mode toggles are consistent bars.
- **Tighter Mission Sheet.** Header action buttons 4x, title/description centered, and an outcomes grid readable on small screens and at large text sizes.
- **Stats & Achievements use the same metric cards**, and Achievements now uses `SliverGrid` instead of shrinkWrapped `GridView` for better performance.
- **History lookup O(1).** Resolving title/category previously scanned the 55-entry catalog per row per build; now it uses a `Map` direct lookup.
- **Weekly Insights refresh on day rollover** via the `context.watch` provider, not only on new completion.
- **No dead space** under Home for new players; the gap moved into WeeklyInsights.

### Bug fixes
- **"+0 XP" toast for skipped missions** now honestly says nothing was awarded and the streak did not move.
- **Double-tapping a quest chain step paid twice**; the step is now claimed before any async process, with an in-flight guard.
- **Midnight timer no longer duplicates** every time the app is resumed (no N live timers after N resumes).
- **Daily challenge IDs from backup are validated**; missing IDs from this build's catalog are dropped instead of silently overwriting another arc.
- **In-memory history now respects the 1000-entry cap** like storage, so the "displaying N of M" report never lies.
- **History filter moved to a pure module** (`history_filter.dart`) with 16 test cases; previously a private method in a widget.

### Optimizations
- **Analyze clean, 0 warnings/errors.** All type and parameter improvements from the v3.0.0 review are applied.
- **174 tests green** (including 16 new history filter tests).

## v3.0.1

Self-review of everything shipped between v2.5.0 and v3.0.0, looking
only for defects introduced along the way.

### Bug fixes
- **Reporting a mission as "didn't do it" punished you twice.** It paid
  no XP and moved no streak, and then the roller treated it as a recent
  completion and hid that mission from you for seven days. Answering
  honestly now costs nothing but the XP.
- **A skipped mission popped a green "+0 XP" celebration** with an undo
  button, directly contradicting the outcome you had just chosen. It
  now says plainly that nothing was awarded and why.
- **Skipping a custom mission reported its full base XP as gained**, the
  exact opposite of what was recorded.
- **A partial completion could pay a phantom level-up bonus.** The
  boundary was judged against the full mission value even though only 60
  percent was paid out, so on a weekend a high-value mission could
  collect a level 20 bonus and still finish below level 20. The boundary
  is now judged against the amount actually awarded.
- **Double-tapping "complete step" on a quest chain paid twice.** The
  step was only marked done several awaits in, so a second tap slipped
  through and wrote a duplicate history row. The step is now claimed
  before any await, the way accepting a mission always has been.
- **Resuming the app leaked a midnight timer every time.** Each resume
  armed a fresh chain without cancelling the last, so N background and
  resume cycles meant N live timers and N redundant midnight writes.

### Optimizations
- **In-memory history now respects the same cap as storage.** The two
  used to drift: disk trimmed at the limit while memory grew forever, so
  the History screen reported a total the device did not hold and
  outcome numbers dropped after a restart.
- **Insights refresh when the day rolls over** instead of leaving
  yesterday's comparison on screen until the next completion.
- **Your "best hour" now ignores skipped attempts**, matching every
  other number on that screen. Previously a user whose only clustered
  activity was bailing out was told when they finish things.
- **History filter labels are type-checked.** They were resolved by
  matching `toString()` output against a `default:` branch, so renaming
  an enum member would have silently relabelled every chip with no build
  error.
- **The custom mission outcome sheet no longer clips** its third option
  on short screens or at large text scales.
- **New players no longer get a blank band** on Home. The insights hide
  themselves below five completions, but the spacing around them did
  not, leaving ~56pt of dead space on the first screen.
- **History filtering moved into a testable pure module.** It lived as
  private methods on a widget, which made it impossible to test at all.

## v3.0.0

Retention and honesty. The app now tells you what your own history
says about you, and stops showing stale numbers when the day turns over
while you are still holding the phone.

### New features
- **Weekly insights on Home.** Observations derived from your history:
  whether you are doing more or less than last week, the hour you
  actually finish things, the category you walk away from most, and your
  average XP per mission this week.
- **The insights refuse to guess.** No cards at all below five
  completions, no "best hour" unless the peak holds a quarter of your
  data, no week-over-week percentage when there is no previous week to
  compare against, and no "escape hatch" for a single isolated skip.
  Every one of those cases previously would have produced a confident
  number built on nothing.
- **Replay the intro from Profile.** Existing players can rewatch the
  walkthrough without it being marked unseen, so closing the app
  mid-replay cannot bring the startup gate back.
- **Named accents for screen readers.** The five colour swatches were
  five anonymous buttons with no label and no selected state.

### Optimizations
- **Home now rolls the day over by itself.** Leaving the app open past
  midnight kept yesterday's streak warning, reroll allowance, and daily
  challenge on screen until you backgrounded and resumed the app.
- **Insight calculations are pure functions** over the history list with
  an injected clock, so they are unit-testable without a provider, a
  widget tree, or a fake timer.

### Bug fixes
- **A quest chain this build no longer ships is no longer silently
  swapped for a different one.** An unknown chain id used to fall back
  to the first arc, quietly turning your mid-progress "Creator Arc"
  into "Touch Grass Arc". Unknown ids now return null, and a stored one
  is dropped on import.
- **A chain step belonging to a vanished arc completes safely** instead
  of paying out the wrong arc's reward.

## v2.8.0

Data you can trust. Every number the app shows now says what it
actually measures, and a backup restore no longer throws part of your
setup away.

### New features
- **Filter your history by date.** Today, 7 days, 30 days, or all time.
- **Filter your history by outcome.** Done, partly, skipped, or entries
  from before outcome tracking existed, which are labelled "No rating"
  rather than quietly counted as successes.
- **The history list states its own numbers**, showing how many entries
  are stored and how many you are looking at, and saying so out loud
  once the cap is reached.
- **Clean up favorites that point at missing missions.** They used to
  vanish from the list while still sitting in your saved data, with no
  way to see or remove them.

### Optimizations
- **A backup now carries your reminder settings.** Restoring on a new
  phone used to come back with reminders switched off and the time you
  had chosen thrown away. Backups written before this version have no
  reminder block and still clear the schedule, so a legacy restore never
  leaves a notification you cannot see.
- **Reminder times coming out of a backup are clamped** to a real hour
  and minute instead of being trusted blindly.
- **History keeps 1000 entries instead of 200.** The cap is now a named
  constant rather than a number buried in two places.

### Bug fixes
- **History dates now show the year** when it is not the current one, so
  a completion from last year cannot be read as today's.
- **"Avg XP / Day" is now "XP / Active Day".** The denominator was
  always days you were active, never calendar days, so the old label
  described a number the app never computed.

## v2.7.0

Mission outcome tracking. Until now every completion looked identical:
the app could not tell whether you actually did the thing or just
tapped a button, so a streak measured button presses rather than
activity. Storage format is additive, so existing history still loads.

### New features
- **Say whether you actually did it.** The mission sheet now offers
  "Done", "Partly done", and "Didn't do it" alongside the existing
  accept button. One extra row, no extra tap, and no follow-up dialog
  that could be dismissed and lose the completion.
- **A skipped mission costs you the streak.** It is still written to
  history so the attempt is visible, but it pays no XP and never
  advances the streak. Pretending you showed up no longer keeps a
  streak alive.
- **Partial credit.** A partly done mission pays 60 percent of its XP
  and still counts as an active day.
- **Follow-through stat** in Stats, showing the share of tracked
  completions you actually carried out. It shows a dash rather than
  0 percent until you have tracked something, so no data does not look
  like a failure.
- **Outcome badges in History**, so you can scan what you actually
  finished versus what you walked away from.
- **Four new achievements**, including one for honestly reporting the
  missions you skipped.
- **Custom missions ask the same question** before paying out.

### Optimizations
- **Skipped attempts are excluded from "missions completed".** The
  weekly and 30-day charts, the active-day average, the busiest
  weekday, and the Home recap all count real activity only, so they
  stay consistent with the total above them.
- **Rows saved before this feature count as activity**, exactly as they
  did before, and are left out of the follow-through figure rather than
  being quietly counted as successes.

## v2.6.0

Full-app audit pass: 20 findings, most of them making numbers on screen
wrong rather than merely ugly. Storage format unchanged, so every
existing save and backup still loads.

### New features
- **Indonesian is now complete.** Mood, location, and energy chips, the
  main "I'm bored" and "Chaos me" buttons, the Mood and Chaos section
  headings, all 10 category labels, the level titles, and the daily
  reminder notification text are all translated. The reminder was the
  worst case: it was the one surface that reached the user after they
  closed the app, and it had no way to be switched to Indonesian.
- **Framework dialogs follow the app language.** The time picker, date
  picker, and text selection toolbar were hardwired to English, so an
  Indonesian app showed Indonesian buttons around an English picker.

### Optimizations
- **Every completion now counts as a day.** Finishing a daily challenge
  or a quest chain paid out XP but wrote no history entry, moved no
  streak, and updated no statistics. A day you actually spent on
  something showed up blank in the weekly chart, the average XP figure,
  the busiest-weekday stat, and the streak.
- **Achievement progress bars update live.** The screen tracked only two
  of the eight metrics it displays, so a reroll or an inbox save changed
  the underlying numbers without ever changing the selected value: the
  comparison came back equal, no rebuild happened, and the bars stayed
  frozen until you happened to complete a mission.
- **The 30-day chart is readable.** A fixed 8px gap between bars ate most
  of the canvas at 30 bars, leaving them under 2px wide, and went
  negative on narrow screens. The gap now scales with the bar count.
- **The level title lookup no longer depends on map insertion order.**

### Bug fixes
- **The statistics breakdown now adds up.** Chaos missions were dropped
  from the category chart even though Chaos Mode can roll them and they
  were being counted, so the bars disagreed with the "missions
  completed" total above them.
- **Restoring a backup no longer leaves yesterday's daily challenge
  behind** on disk when the payload did not carry one.
- **Opening the import dialog twice can no longer close the app.** The
  dialog was dismissed through the screen's own navigator, so a second
  pop could take out the app's only route.
- **Invalid custom mission input now shows its error.** The dialog stayed
  open behind the message, so tapping Save looked like nothing happened.
- **Rerolls are saved before the new mission is rolled**, so a kill
  right after a reroll no longer hands back a free one.
- **Dislikes publish a new collection** like favorites already did,
  which keeps the two toggles from diverging.
- **Starting the app no longer races your language or theme choice**;
  they were being re-read from disk on every rebuild.

## v2.5.0

Closes the four long-standing issues left open by the earlier audits.
No storage format change, so every existing save and backup still loads.

### New features
- **History now speaks your language.** Entries used to show the English
  title and category frozen at the moment of completion, so an
  Indonesian user got an English list. Titles and categories are now
  resolved from the catalog in the active language.
- **History search matches what you see.** It searched the stored
  English text, so searching for the Indonesian word matched nothing on
  screen.

### Optimizations
- **Custom missions now appear in the stats breakdown.** They were
  always counted in the totals and recorded per category, but their row
  was filtered out, so the category bars added up to less than the
  "missions completed" number above them.
- **The activity chart repaints on theme and accent changes.** It
  compared only the bar counts, so switching light/dark or accent kept
  the old bar colors on screen. It also compared lists by identity,
  which meant identical data still counted as a change.

### Bug fixes
- **The share card understated weekend XP.** The mission sheet opens
  before a mission is accepted, so the card showed the base value: half
  of what the mission is actually worth on a weekend.

## v2.4.3

Third audit pass, aimed at the undo system and the inbox counter.

### Fixed
- **Undoing could permanently desync the saved-mission counter.** The
  progress snapshot carries `missionsSaved`, but the inbox list was not
  part of it. Save missions after completing one, then undo, and the
  counter rolled back while the list kept its entries. Every later removal
  made the drift worse, and the save-count achievements could stop
  firing. Both now travel together.
- **Save-count achievements unlocked silently.** They were persisted but
  never surfaced to the user, unlike every other unlock.
- **Retrying a failed startup could count one app open more than once**,
  enough to unlock the 7-day streak achievement on its own. The open is
  now counted at most once per day.
- **Undo could leave a quest chain on disk** that the app had already
  dropped from memory. The cleared value is now written through.

## v2.4.2

Second audit pass, focused on the v2.4.1 fixes themselves. Additive
storage format, so every existing save and backup still loads.

### Fixed
- **The daily reminder only fired once.** `zonedSchedule` was used
  without `matchDateTimeComponents`, which makes it a one-shot. Now
  scheduled with `DateTimeComponents.time`, so it really repeats every
  day as the setting promises.
- **Milestone bonus never applied to daily challenges and quest
  chains.** Those call sites passed a base value of 0, which made the
  before/after level comparison always equal.
- **Inbox "Roll it" could overwrite a mission already waiting to be
  accepted.** The restore now refuses and keeps the inbox entry instead
  of losing either one.
- **Startup could hang on an endless spinner** if local data could not
  be read. There is now an error screen with a retry button.
- **Backup export produced invalid JSON** when a custom mission
  contained a tab or carriage return, because only backslash, quote,
  and newline were escaped.
- **Backup import could be crashed by pasted input.** Payloads are now
  capped in size and nesting depth, and malformed unicode escapes and
  numbers are rejected instead of throwing out of the parser.

## v2.4.1

Bug-fix release found by a full code audit of v2.4.0. No format changes,
so every existing save and backup still loads.

### Fixed
- **Completed missions could be missing from the Missions tab.** History
  was mutated in place, and `context.select` compares with
  `DeepCollectionEquality`, which treats an in-place mutation as
  unchanged, so the screen never rebuilt. History now publishes a new
  list. Same root cause fixed for Favorites and Muted categories, whose
  buttons previously looked dead.
- **History could lose its newest entry.** `saveHistory` wrote the
  in-memory (newest-first) list in the wrong order and trimmed the wrong
  end, so after an undo at the 200-entry cap every later completion
  silently dropped the previous one. It now reverses to the stored
  oldest-first order and trims the oldest.
- **Backup import never persisted history**, so restored XP disagreed
  with the history list after the next launch. Import is also now
  atomic: a malformed entry leaves your data untouched instead of
  half-applied.
- **Inbox "Roll it" lost the mission.** The restored mission was stored in
  the same slot the next roll always overwrote, so it vanished. The
  sheet now opens directly on the restored mission.
- **Undo after finishing a Quest Chain destroyed the chain.** Undo rolled
  back the XP but not the chain itself. Undo now restores the chain and
  the daily challenge state too.
- **Milestone XP repeated on every completion** while the level was a
  multiple of ten, which handed out hundreds of free XP at level 20. The
  bonus now pays only when a boundary is actually crossed.
- **Level achievements showed total XP** ("4500/10") instead of the
  level on the progress bars.
- **Weekend double XP was reported at its base value** on the daily
  challenge and custom mission toasts.
- **Muting every category silently disabled muting.** Muting is now
  refused for the last remaining category, with an explanation.
- **Chaos Mode ignored muted categories**, contradicting the setting.
- **Reset Progress left the daily reminder enabled**, so the
  notification came back on the next launch.
- Reset and backup import now clear leftover "+XP" toast state and clamp
  quest chain step counts against the current catalog.
- Streak-at-risk warning now also covers the 3-day freeze case, and the
  daily challenge rolls over when the app is resumed past midnight
  instead of serving yesterday's challenge.
- Share failures fall back to sharing plain text instead of doing
  nothing.
- Mission sheet is now scrollable with a height cap, so long content
  and large text scales no longer overflow.
- Removed dead code: `inboxRestored`, `sharedCopied`, `weekdaysShort`,
  `shareBtn`.

## v2.4.0

Additive feature release. Old saves and backups keep loading, and this
is the first version that asks for the notification permission (opt-in,
off by default, requested only when you turn reminders on).

### Added
- Daily reminder notifications at a time you choose, with a switch and a
  time picker in Profile. Permission is requested only on enable.
- Share card: any mission renders into a 1080x1080 PNG (emoji, title,
  description, XP, level) built with dart:ui and handed to the system
  share sheet.
- Inbox: save a mission for later with the bookmark button, then roll it
  when you are ready. Capped at 50 entries and included in backups.
- Quick wins toggle: narrows rolls to missions of 15 minutes or less.
- Not interested: mute a whole category from the mission sheet, or
  manage muted categories in Profile.
- Weekly recap strip on Home: missions, XP, and current streak.
- Milestone bonus XP when a completion crosses every 10th level.
- Undo now covers daily challenges, quest chain steps, and custom
  missions, not just rolled missions.
- 4 new achievements tracking freeze tokens earned and saved missions,
  with progress bars for every tracked achievement.
- Achievement progress bars under the grid.

### Improved
- CI upgraded to Flutter 3.47.7 so current notification and share
  plugins can be used.

## v2.3.0

Game-depth release without breaking changes: old saves and backups
keep loading, since every addition is additive.

### Added
- Streak freeze tokens: a token covers a 2-day gap, and every 7-day
  streak earns one (max 3 held). Tokens show in Profile.
- Weekend double XP on every XP gain, with a 2x tag on the mission
  sheet.
- 4 seasonal missions that only roll in their months, plus 12 regular
  missions and a new Deep Work Arc quest chain.
- Generator v2: picks are weighted toward least-played categories, so
  variety grows the more you play.

## v2.2.0

Personalization and insight release. Pure Dart, no new plugins or
permissions.

### Added
- Light theme plus 5 accent colors, switched in Profile under
  Appearance. Every screen now reads a semantic palette instead of
  hardcoded dark colors.
- Haptic feedback on taps and completions, with a toggle in Profile.
- Monthly stats: last-30-days chart, average XP per active day, and
  busiest weekday.
- Dislike button on the mission sheet: disliked missions stop coming
  out of the generator, and dislikes are included in backups.

### Improved
- Info pills, chips, and chart bars now adapt to the active theme
  instead of assuming a dark background.

## v2.1.0

Build and first-impression release. Smaller APKs, custom branding, and
a proper welcome for new users.

### Added
- 3-page onboarding shown once on first launch (skippable), in English
  and Bahasa Indonesia.
- Custom launcher icon (dice mark) and dark launch background,
  replacing the default Flutter branding. Vector-only, no new
  dependencies.

### Improved
- Release builds are now obfuscated with split debug info, and the
  unused x86_64 slice is dropped, so downloads are smaller.
- Startup reads run concurrently instead of one by one.

## v2.0.2

Fixes a pre-existing CI bug where the APK finder step copied
`app-release.apk` onto itself and failed the build even though
`flutter analyze`, `flutter test`, and the APK build itself all passed.
No app changes.

## v2.0.1

Hotfix for issues caught by CI (`flutter analyze`): a wrong import path
in `lib/l10n/app_strings.dart`, a non-constant `FormatException` throw,
an unused local in `exportBackup`, and two missing `const` in tests.
No behavior changes.

## v2.0.0

Polish release: progress visibility and streak safety, still with zero
native plugins and zero new permissions.

### Added
- Weekly activity chart on the Stats tab, drawn with a dependency-free
  CustomPainter (no chart package, no extra APK weight).
- Streak grace day: a streak now survives one missed day and only resets
  after two. A warning banner on Home appears while the streak is at
  risk.
- Share: copy any mission as text from the mission sheet and paste it
  anywhere.
- Per-tag GitHub Releases with split-per-ABI APKs
  (`.github/workflows/release.yml`), so each version ships installable
  artifacts automatically.

### Improved
- README rewritten in the Swara template, in English (`README.md`) and
  Bahasa Indonesia (`README.id.md`).

## v1.3.0

Feature release, built on the v1.2.0 foundation. No native plugins were
added, so the APK stays light and no new permissions are needed.

### Added
- Custom missions: create your own missions with title, description, and
  XP reward (5 to 200), complete them for XP like catalog missions, delete
  them anytime. Stored locally, included in backups.
- Favorites: tap the heart on any mission sheet to pin catalog missions
  to a Favorites section on the Missions tab.
- History search: filter completed missions by title or category.
- Undo: completing a mission now offers a 5-minute Undo action that
  restores XP, streak, and history.
- Backup: export all local data as text (copied to clipboard) and import
  it back to restore, useful before switching phones. Still fully local,
  no account or server.

### Improved
- Mission rolls skip missions completed in the last 7 days when
  alternatives exist, so repeats feel fresh. Falls back gracefully when
  everything was recently completed.

## v1.2.0

Foundation release: English by default with an Indonesian option, plus
weight and rebuild optimizations. No changes to the stored data format,
so existing progress on the phone keeps working after the update.

### Added
- English UI by default with a Bahasa Indonesia switch in Profile
  (`lib/l10n/app_strings.dart`, `lib/providers/language_provider.dart`).
  Same pattern as Swara: English source of truth, persisted choice,
  hand-written tables instead of codegen so the APK stays small.
- Every catalog (missions, achievements, daily challenges, quest chains)
  now carries English text plus an Indonesian translation with English
  fallback, so nothing ever renders blank.
- Unit tests: level curve (`test/user_progress_test.dart`), mission
  generator fallback and filters (`test/mission_service_test.dart`),
  string coverage and catalog sanity (`test/localization_test.dart`).

### Improved
- Removed the `intl` dependency (used exactly once). Date labels now use
  `lib/utils/date_format.dart`, a 30-line locale-aware formatter.
- Removed the unused `cupertino_icons` dependency.
- `StorageService` caches the SharedPreferences instance instead of
  requesting it on every read and write.
- Screens now rebuild selectively (`context.select` for reads,
  `context.read` for actions) so tapping one chip no longer rebuilds the
  whole page.
- History list uses a lazy sliver builder, cheap even with 200 entries.
- All code comments are now English to match the other repos.

### Fixed
- Time budget labels that were still Indonesian in English mode
  ("1 jam", "2 jam+").

## v1.1.0

Full audit of the codebase (models, providers, services, screens,
widgets). Result: the architecture was already solid, with one real
functional bug plus a few polish items.

### Fixed
- **Bug: XP bar showed negative numbers for new users.** The level curve
  (`UserProgress.xpNeededForLevel`) had an off-by-one: level 1 was treated
  as needing 50 XP to "reach", even though new users start at level 1 with
  0 XP. Before total XP passed 50 (that is, before finishing the first
  mission, since the smallest catalog mission is only 15 XP), the XP bar
  rendered values like "-50/100 XP". Visible on the first screen every new
  user opens. Fixed by shifting the curve base so level 1 starts at 0 XP.
- The **REROLL** button is now truly disabled (not just a snackbar) once
  the daily reroll budget runs out.
- `flutter_lints` was already in `pubspec.yaml` but never active because
  `analysis_options.yaml` was missing. Added.

### Improved
- Unlocked achievements now sort first in the Achievements grid (newest
  unlock first).
- Mission history on the Missions tab uses `ListView.builder` (lazy),
  not a plain `ListView`, lighter once history reaches hundreds of rows.
- Light haptic feedback on ACCEPT, on mission COMPLETE, and on reroll.
- App version footer plus repo link on the Profile tab.

### Added
- `LICENSE` (MIT).
- `analysis_options.yaml`.
- Follow-up roadmap in README.

No changes to the stored data format, so progress already on the phone
keeps loading normally after the update.

## v1.0.0

Initial release.

### Added
- First public release of Boredom.
