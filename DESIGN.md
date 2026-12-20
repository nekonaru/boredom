---
name: Boredom
description: Offline mission game that turns boredom into one real-world action.
colors:
  accent-default: "#7C6CFF"
  background-dark: "#101015"
  surface-dark: "#1B1B23"
  surface-elevated-dark: "#23232F"
  text-primary-dark: "#F4F4F7"
  text-secondary-dark: "#9B9BA8"
  success-dark: "#57D19C"
  warning-dark: "#E0B457"
  danger-dark: "#E0637A"
  background-light: "#F1F1F4"
  surface-light: "#FFFFFF"
  surface-elevated-light: "#E7E7EC"
  text-primary-light: "#16161B"
  text-secondary-light: "#62626E"
  success-light: "#0F6B42"
  warning-light: "#8A5A00"
  danger-light: "#B02A45"
  background-black: "#000000"
  surface-black: "#0D0D11"
  surface-elevated-black: "#17171E"
typography:
  display:
    fontFamily: "Roboto"
    fontSize: "34px"
    fontWeight: 700
  headline:
    fontFamily: "Roboto"
    fontSize: "28px"
    fontWeight: 700
  title:
    fontFamily: "Roboto"
    fontSize: "20px"
    fontWeight: 700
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
  sm: "10px"
  md: "14px"
  lg: "16px"
  xl: "18px"
  pill: "28px"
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
    textColor: "#FFFFFF"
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
    backgroundColor: "{colors.surface-dark}"
    rounded: "{rounded.pill}"
    padding: "8px 12px"
---

# Design System: Boredom

## Overview

**Creative North Star: "The Pocket Field Guide"**

Boredom is a small, private field guide you carry in your pocket. When you are bored, it does not feed you a stream. It asks one plain question, hands you one concrete thing to do in the real world, and records what you actually did. The interface should feel like a well-made notebook: quiet paper, one clear instruction per page, and a margin for your own notes.

The visual character follows from that. Surfaces are calm and flat, separated by tone rather than shadow. Type is compact and legible, never decorative. Color is scarce and meaningful: one accent marks the action you can take, semantic colors mark state, and everything else is text on a surface. Motion is a single deliberate beat, never ambient noise.

The app is fully offline and bilingual. It must read as trustworthy and personal, not as a productivity dashboard or a casino of rewards.

**Key Characteristics:**
- Flat, tonal surfaces with hairline borders instead of shadows.
- One accent action per screen; semantic color only for state.
- Compact typography with a clear 6-step scale.
- Emoji belong to mission content and achievements, never to chrome.
- Motion respects the system reduce-motion setting.

## Colors

A near-monochrome base with one user-chosen accent and three semantic signals.

### Primary
- **Signature Violet** (#7C6CFF): the default accent. Marks the primary action, selected chips, progress, and key numbers. The accent is user-selectable among five options, so components always read it from the palette, never hardcode it.
- **Readable Accent**: a derived tone of the accent that reaches 4.5:1 on surfaces, used for accent-colored text. Fills keep the raw accent.

### Neutral
- **Ink** (#101015 dark, #16161B light, #000000 black): page background and the deepest surface.
- **Paper** (#1B1B23 dark, #FFFFFF light, #0D0D11 black): card surface.
- **Raised Paper** (#23232F dark, #E7E7EC light, #17171E black): sheets and elevated surfaces.
- **Secondary Ink** (#9B9BA8 dark, #62626E light): captions, metadata, inactive icons.

### Tertiary
- **Grow** (#57D19C dark, #0F6B42 light): success and streak-safe states.
- **Ember** (#E0B457 dark, #8A5A00 light): streak at risk and warnings.
- **Alarm** (#E0637A dark, #B02A45 light): destructive actions and errors.

### Named Rules
**The One Voice Rule.** A screen has one accent-colored call to action. Everything else is neutral text or a semantic state.

**The Hairline Rule.** Cards separate by a 1px border at 8 to 10 percent opacity, never by a drop shadow.

## Typography

**Display / Body / Label Fonts:** Roboto, with the platform sans fallback. One family, differentiated by size and weight only.

### Hierarchy
- **Display** (700, 34px): the rare hero number.
- **Headline** (700, 28px): screen titles.
- **Title** (700, 20px): card and sheet titles.
- **Subtitle** (600, 16px): section leads and sheet headings.
- **Body** (400, 13px): mission text, rows, and labels.
- **Caption** (400, 11px): metadata, counts, and hints.

## Layout

A single centered column capped at 720px on wide screens, with 16px side padding and 24 to 32px between major groups. Spacing follows one 4-based scale (4, 8, 12, 16, 24, 32). Content is grouped into titled zones with one surface per zone; rows inside a zone are separated by hairlines. Bottom navigation holds four to five destinations plus an optional Collection tab.

## Elevation & Depth

No elevation. Depth is tonal: background, surface, then surfaceElevated for sheets. The hero orb is the only element allowed a gradient, and it carries no glow. Bottom sheets are the only place where a rounded top edge and a grabber imply layering.

**Shadow Vocabulary**
- None. `AppKit.elevationFlat` is 0 and the design audit enforces token use.

## Shapes

Rounded rectangles throughout: 10px for small controls, 14px for inputs and tiles, 16px for cards, 18px for sheets, and a 28px pill for buttons and chips. The hero is a circle. Borders are 1px hairlines; there is no other stroke language.

## Components

- **Primary button.** A pill, 56px tall, filled with the accent, labeled in `onAccent` (computed black or white, never assumed). Full width inside its column. Disabled by removing the fill.
- **Card.** Paper surface, 16px radius, 1px hairline border, 16px padding. Content only, never settings rows.
- **Zone and row.** A titled group on one surface. Each row is a thin 18px icon, a 13px semibold title, an optional 11px caption, and a trailing chevron. The whole row is tappable and announces its expanded state.
- **Disclosure.** A row that expands its children in place with an animated size change. One open at a time within a zone.
- **Sheet.** Raised paper, 18px top radius, a 36x4 grabber, safe-area padding, and a scrollable body.
- **Chip.** A pill with 8x12 padding. Selected chips tint the accent at low opacity; unselected chips sit on the surface.
- **Navigation bar.** Surface colored with a 25 percent accent indicator behind the selected destination.

## Do's and Don'ts

### Do:
- **Do** read every color from `context.palette` and every space from `AppKit`.
- **Do** route every user-facing string through `AppStrings` and keep EN and ID in sync.
- **Do** keep mission emoji and achievement emoji: they are content.
- **Do** respect reduce motion by taking durations from `AppKit.motion`.
- **Do** give icon-only controls a tooltip and a 44x44 touch target.
- **Do** keep the first screen focused: one hero, then zones.

### Don't:
- **Don't** use emoji as chrome icons. Use Material icons.
- **Don't** hardcode a palette or an accent value in a widget.
- **Don't** write a raw `Duration` outside `AppKit.motion`.
- **Don't** stack cards inside cards. One surface per zone.
- **Don't** add a glow, halo, or shadow to the hero or any other element.
- **Don't** add a new tab for a feature that fits in a zone or sheet.
