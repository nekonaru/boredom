---
name: Boredom
description: Offline mission game that turns boredom into one real-world action.
colors:
  accent-default: "#7C6CFF"
  background-dark: "#0F0E13"
  surface-dark: "#191821"
  surface-elevated-dark: "#232030"
  text-primary-dark: "#F5F2EC"
  text-secondary-dark: "#A6A2B0"
  success-dark: "#5BD6A2"
  warning-dark: "#E5BA63"
  danger-dark: "#E5687F"
  background-light: "#F4F0E7"
  surface-light: "#FFFFFF"
  surface-elevated-light: "#EDE6DA"
  text-primary-light: "#17161B"
  text-secondary-light: "#5C574E"
  success-light: "#0F6B42"
  warning-light: "#8A5A00"
  danger-light: "#B02A45"
  background-black: "#000000"
  surface-black: "#0C0B10"
  surface-elevated-black: "#16141C"
typography:
  display:
    fontFamily: "Fraunces"
    fontSize: "44px"
    fontWeight: 600
  headline:
    fontFamily: "Fraunces"
    fontSize: "34px"
    fontWeight: 600
  title:
    fontFamily: "Fraunces"
    fontSize: "20px"
    fontWeight: 600
  subtitle:
    fontFamily: "Roboto"
    fontSize: "16px"
    fontWeight: 600
  body:
    fontFamily: "Roboto"
    fontSize: "13px"
    fontWeight: 400
  caption:
    fontFamily: "Roboto"
    fontSize: "11px"
    fontWeight: 400
rounded:
  sm: "12px"
  md: "16px"
  lg: "20px"
  xl: "24px"
  hero: "28px"
  pill: "stadium"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "24px"
  xxl: "32px"
components:
  primary-button:
    backgroundColor: "{colors.accent-default}"
    textColor: "computed onAccent"
    rounded: "{rounded.pill}"
    height: "56px"
  card:
    backgroundColor: "{colors.surface-dark}"
    rounded: "{rounded.lg}"
    padding: "16px"
  sheet:
    backgroundColor: "{colors.surface-elevated-dark}"
    rounded: "{rounded.xl}"
    padding: "16px"
  chip:
    backgroundColor: "{colors.surface-elevated-dark}"
    rounded: "{rounded.pill}"
    padding: "8px 12px"
  dock:
    backgroundColor: "{colors.surface-dark}"
    rounded: "28px"
    height: "62px"
---

# Design System: Boredom

## Overview

**Creative North Star: "The Pocket Field Guide"**

Boredom is a small, private field guide you carry in your pocket. When you are bored, it does not feed you a stream. It asks one plain question, hands you one concrete thing to do in the real world, and records what you actually did. The interface should feel like a well-made notebook: quiet paper, one clear instruction per page, and a margin for your own notes.

Version 12 rewilds that notebook. The structure stays calm, but the voice becomes editorial: a real display serif for the moments that deserve a headline, printed-matter details (numbered zones, accent ticks, dotted field texture), paper that sits in layers instead of one flat plane, and motion that responds like a physical object. It should read as a designed journal, not as a stock Material app.

The app is fully offline and bilingual. It must read as trustworthy and personal, not as a productivity dashboard or a casino of rewards.

**Key Characteristics:**
- Warm, tonal surfaces with hairline borders; soft ambient shadow only on floating layers.
- One accent action per screen; semantic color only for state.
- Editorial typography: a display serif for headlines, a compact UI face for everything you read at length.
- Motion is a deliberate, physical beat, and it respects the system reduce-motion setting.

## Colors

A near-monochrome ink-and-paper base with one user-chosen accent and three semantic signals.

### Primary
- **Signature Violet** (#7C6CFF): the default accent. Marks the primary action, selected chips, progress, and key numbers. The accent is user-selectable among five options, so components always read it from the palette, never hardcode it.
- **Readable Accent**: a derived tone of the accent that reaches 4.5:1 on surfaces, used for accent-colored text. Fills keep the raw accent.

### Neutral
- **Ink** (#0F0E13 dark, #17161B light, #000000 black): page background and the deepest surface.
- **Paper** (#191821 dark, #FFFFFF light, #0C0B10 black): card surface.
- **Raised Paper** (#232030 dark, #EDE6DA light, #16141C black): sheets, dock and elevated surfaces.
- **Secondary Ink** (#A6A2B0 dark, #5C574E light): captions, metadata, inactive icons.
- **Hairline**: the ink at 8 to 10 percent, never a raw white, so separators stay visible on paper in light mode.

### Tertiary
- **Grow** (#5BD6A2 dark, #0F6B42 light): success and streak-safe states.
- **Ember** (#E5BA63 dark, #8A5A00 light): streak at risk and warnings.
- **Alarm** (#E5687F dark, #B02A45 light): destructive actions and errors.

### Named Rules
**The One Voice Rule.** A screen has one accent-colored call to action. Everything else is neutral text or a semantic state.

**The Hairline Rule.** Content surfaces separate by a 1px ink-tinted border and a tonal fill, never by a drop shadow. Shadow belongs only to layers that float above the page: the dock, sheets and celebrations.

## Typography

**Display Font:** Fraunces (bundled variable serif, OFL).
**Body / Label Font:** Roboto, with the platform sans fallback.

The pairing is the redesign's core idea: the serif carries personality at display sizes, the grotesque keeps dense UI text legible. Never set body copy in the display face.

### Hierarchy
- **Hero** (display, 44px, 600): the one line a screen opens with.
- **Display** (display, 34px, 600): page titles and the mission title.
- **Headline** (display, 28px, 600): large card numbers and sheet leads.
- **Title** (display, 20px, 600): card and celebration titles.
- **Subtitle** (UI, 16px, 600): section leads and body emphasis.
- **Body** (UI, 13px, 400): mission text, rows, and labels.
- **Caption** (UI, 11px, 400): metadata, counts, and hints.
- **Micro label** (UI, 11px, 700, 1.4 tracking, caps): zone names and stamps.

Large display text uses negative tracking and short leading. Small caps labels use wide tracking. One value never serves both.

## Layout

A single centered column capped at 720px on wide screens, with 16px side padding and 24 to 32px between major groups. Spacing follows one 4-based scale (4, 8, 12, 16, 24, 32). Content is grouped into titled zones with one surface per zone; rows inside a zone are separated by indented hairlines. The bottom dock floats on its own strip and holds four to six destinations.

## Elevation & Depth

Depth is tonal first: background, surface, then surfaceElevated for sheets and floating chrome. Cards carry a hairline and, on dark themes, a whisper of a top highlight like light on a page.

**Shadow Vocabulary**
- **Floating layer** (dock, celebration): a soft ambient shadow, 20 to 48px blur, offset downward, low opacity.
- **Content**: none. `AppKit.elevationFlat` stays 0 for cards.

## Shapes

Rounded rectangles with a softer step than before: 12px for small controls and tiles, 16px for inputs and compact cards, 20px for cards and zones, 24px for sheets and the dock, 28px for the hero card, and a stadium for buttons and chips. The hero is a layered card deck. Borders are 1px hairlines; there is no other stroke language.

## Motion

Three durations: 140ms for immediate feedback, 240ms for standard transitions, 380ms for entrances and sheets. The standard curve is a strong ease-out (0.23, 1, 0.32, 1); on-screen movement uses a strong ease-in-out (0.77, 0, 0.175, 1). Everything routes through `AppKit.motion`, which collapses to the fast duration when reduce motion is on.

- **Press feedback**: filled controls scale to 0.97 while a finger is down, then spring back.
- **Tab switch**: the incoming tab fades in and slides 3 percent from the side it came from. Tabs stay alive, so state is never thrown away.
- **Selection**: the dock indicator slides between destinations while the chosen icon grows.
- **Entrances**: one-shot fade and 10px rise. No looping ticker, no ambient animation.

## Components

- **Primary button.** A stadium, 56px tall, filled with the accent, labeled in `onAccent` (computed black or white, never assumed). Full width inside its column, with an optional leading icon.
- **Card.** Paper surface, 20px radius, 1px hairline, 16px padding. Content only, never settings rows.
- **Hero deck.** Two paper sheets peeking above one front card with a dotted field texture and a die stamp. Tappable, with press-scale feedback.
- **Zone and row.** A titled group on one surface. Each row is a 32px icon tile, a 13px semibold title, an optional 11px caption and a trailing chevron when tappable.
- **Disclosure.** A row that expands its children in place with an animated size change. One open at a time within a zone.
- **Sheet.** Raised paper, 24px top radius, a 40x4 grabber, safe-area padding, and a scrollable body.
- **Chip.** A stadium with 8x12 padding. Selected chips take the accent fill and the computed label color.
- **Dock.** One paper strip, 62px tall, with a sliding accent indicator behind the selected destination, a growing icon and a label clamped to 1.3x text scale.

## Do's and Don'ts

### Do:
- **Do** read every color from `context.palette` and every space from `AppKit`.
- **Do** route every user-facing string through `AppStrings` and keep EN and ID in sync.
- **Do** keep mission emoji and achievement emoji: they are content.
- **Do** respect reduce motion by taking durations from `AppKit.motion`.
- **Do** give icon-only controls a tooltip and a 44x44 touch target.
- **Do** keep the first screen focused: one hero, then zones.
- **Do** use the display serif only for headlines, titles and hero numbers.

### Don't:
- **Don't** use emoji as chrome icons. Use Material icons.
- **Don't** hardcode a palette or an accent value in a widget.
- **Don't** write a raw `Duration` outside `AppKit.motion`.
- **Don't** stack cards inside cards. One surface per zone.
- **Don't** put a shadow or glow on content. Floating layers only.
- **Don't** add a new tab for a feature that fits in a zone or sheet.
- **Don't** set body copy in the display face.
