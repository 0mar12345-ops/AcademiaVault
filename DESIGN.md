---
name: AcademiaVault
description: A free, structured workspace for ambitious students preparing university admissions applications.
colors:
  verified-teal: "#0F766E"
  verified-teal-light: "#14B8A6"
  milestone-persimmon: "#FF6B00"
  milestone-persimmon-light: "#FF8C42"
  harbor-teal: "#0C5A7A"
  confirmation-emerald: "#0D9467"
  caution-rose: "#DC2626"
  scholarly-violet: "#6D28D9"
  muted-ochre: "#92400E"
  cream-bg: "#FAF8F5"
  surface: "#FFFFFF"
  surface-tint: "#F1ECE3"
  border-warm: "#E6E2DC"
  border-light: "#EFEBE4"
  ink-primary: "#1E2229"
  ink-secondary: "#57534E"
  ink-muted: "#8A8478"
typography:
  display:
    fontFamily: "Fraunces, Georgia, serif"
    fontSize: "34px"
    fontWeight: 800
    lineHeight: 1.1
    letterSpacing: "-0.5px"
  headline:
    fontFamily: "Fraunces, Georgia, serif"
    fontSize: "28px"
    fontWeight: 700
    lineHeight: 1.15
    letterSpacing: "-0.5px"
  title:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif"
    fontSize: "16px"
    fontWeight: 600
    lineHeight: 1.3
  body:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.6
  label:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif"
    fontSize: "12px"
    fontWeight: 600
    lineHeight: 1.4
    letterSpacing: "0.5px"
rounded:
  control: "10px"
  card: "14px"
  large: "18px"
  pill: "999px"
spacing:
  tight: "72px"
  base: "88px"
  major: "104px"
components:
  button-primary:
    backgroundColor: "{colors.verified-teal}"
    textColor: "#FFFFFF"
    rounded: "{rounded.control}"
    padding: "14px 28px"
  button-primary-hover:
    backgroundColor: "#0B5A54"
    textColor: "#FFFFFF"
    rounded: "{rounded.control}"
    padding: "14px 28px"
  button-ghost:
    backgroundColor: "transparent"
    textColor: "{colors.ink-primary}"
    rounded: "{rounded.control}"
    padding: "14px 28px"
  card-standard:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink-primary}"
    rounded: "{rounded.card}"
    padding: "24px"
  card-hero:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink-primary}"
    rounded: "{rounded.large}"
    padding: "28px"
  badge-pill:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink-secondary}"
    rounded: "{rounded.pill}"
    padding: "9px 16px"
---

# Design System: AcademiaVault

## Overview

**Creative North Star: "The Verified Ledger"**

AcademiaVault's visual system reads as a serious, trustworthy record — warm rather than institutional, rigorous rather than flashy. The warm cream ground (`#FAF8F5`) and a Fraunces serif display face give it the feel of a well-kept personal ledger, not a cold enterprise dashboard; the restraint in color use gives it the credibility of something that verifies rather than merely claims. This is a deliberate match to the product's own positioning — every competition, scholarship, and university listing is manually verified, not scraped — carried into the interface as a mood: **warm, restrained, credible.**

Color is treated as an earned signal, not a decoration. The interface defaults to ink-on-cream neutrals; teal marks interactive/primary action, and a small family of taxonomy hues (muted ochre, scholarly violet, harbor teal, confirmation emerald) differentiate card identity without competing for attention. One hue — Milestone Persimmon — is held back deliberately for the moments that are actually rewards: XP, streaks, primary CTAs, milestones. Its rarity is what makes it register. The explicit anti-reference is the generic bright-gradient EdTech/SaaS look — this system never reaches for a loud gradient or a stock "tech" blue to signal energy; energy comes from restraint paying off, not from saturation.

Motion follows the same discipline: long, decisive deceleration on scroll reveals, never an overshoot or bounce. Nothing on this page performs for attention; it settles.

**Key Characteristics:**
- Warm cream ground with ink-charcoal text, not pure black-on-white
- Fraunces serif for display/headlines, Inter for everything functional
- One primary interactive hue (teal); a five-color taxonomy family for card identity; one hue reserved exclusively for reward moments
- Two-layer, ink-tinted shadows — never pure black — ambient at rest, amplified on hover
- A fixed three-step corner-radius family (10 → 14 → 18) that signals a surface's role
- Decisive, non-bouncy easing; color and motion are both used sparingly enough to still mean something when they appear

## Colors

The palette is warm-neutral first, with teal as the one primary interactive hue and a small taxonomy family used only for card-level identity — never for actions.

### Primary
- **Verified Teal** (`#0F766E`): the interactive/primary-action color — CTA buttons, links, focus states, the sole "this is clickable and matters" signal. A hover/active variant, **Verified Teal Light** (`#14B8A6`), lifts it without changing hue.

### Secondary
- **Milestone Persimmon** (`#FF6B00`): reserved exclusively for reward and action moments — XP bars, streak counters, primary CTAs, milestone celebrations. See **The 60-30-10 Rule** below. A lighter variant, **Milestone Persimmon Light** (`#FF8C42`), is used for the same category of moment at lower emphasis.

### Tertiary
- **Harbor Teal** (`#0C5A7A`), **Confirmation Emerald** (`#0D9467`), **Scholarly Violet** (`#6D28D9`), **Muted Ochre** (`#92400E`): a four-color taxonomy family used purely for card-identity differentiation (Vision vs. Approach vs. a leadership role vs. a persona card) — never for actions, rewards, or navigation. Confirmation Emerald additionally marks confirmed/positive states (the "actively piloting" trust-badge dot, verified-count stats).

### Neutral
- **Cream** (`#FAF8F5`): page background.
- **Surface** (`#FFFFFF`): card and elevated-surface background.
- **Surface Tint** (`#F1ECE3`): a warm, slightly deeper fill used for alternating section bands and subtle containers, distinct from a bordered card.
- **Border Warm** (`#E6E2DC`) / **Border Light** (`#EFEBE4`): hairline dividers and card borders — warm-toned, never cool gray.
- **Ink Primary** (`#1E2229`), **Ink Secondary** (`#57534E`), **Ink Muted** (`#8A8478`): the three-step text hierarchy, all warm-toned rather than neutral gray.

### Glow technique
Every primary/taxonomy color also has a ~12%-opacity "glow" variant of itself (e.g. Verified Teal at `1F` alpha), used as an icon-chip background or a soft hover halo — never as its own token family, just the same hex at low alpha. Treat this as a technique, not a separate palette.

### Named Rules
**The 60-30-10 Rule.** Milestone Persimmon is reserved for genuine reward or action moments — XP, streaks, primary CTAs, milestone celebrations — and is never used for plain card-identity differentiation, which always reaches for the taxonomy family (Muted Ochre, Scholarly Violet, Harbor Teal, Confirmation Emerald) instead. Its rarity is the point: if persimmon shows up, something was earned.

### Dark theme
Dark mode is a fully hand-tuned parallel palette, not a mechanical inversion — background `#0B0F19`, surface `#111622`, primary shifts to a vivid cyan (`#00D2FF`), and the persimmon reward accent becomes electric orange (`#FF9100`); the taxonomy family shifts to brighter, more saturated hues (teal `#60A5FA`, emerald `#4ADE80`, rose `#FB7185`, violet `#C4B5FD`, amber `#FBBF24`) fitting a more "electric" dark aesthetic, while text moves to a cool `#E2E8F0` / `#94A3B8` / `#64748B` scale. The 60-30-10 discipline and the neutral-first default hold in both themes; only the hues themselves change.

## Typography

**Display Font:** Fraunces (serif), with Georgia as fallback
**Body Font:** Inter (sans), with -apple-system/Segoe UI as fallback

**Character:** A confident editorial serif for anything that needs weight (headlines, hero copy, section titles) paired with a clean, quiet functional sans for everything the reader scans rather than lingers on. The pairing itself carries the "warm but credible" mood — serif for trust and personality, sans for clarity.

### Hierarchy
- **Display** (800, 34px, line-height 1.1, tracking -0.5px): hero-level headlines only.
- **Headline** (700, 28px, line-height 1.15, tracking -0.5px): the standard section headline — one treatment reused across every section on the landing page, replacing what used to be nine inconsistent sizes (22–30px).
- **Title** (600, 16px, Inter): card titles, persona labels.
- **Body** (400, 14px, line-height 1.6, Inter): standard paragraph copy, color Ink Secondary.
- **Label** (600, 12px, tracking 0.5px, Inter): eyebrows, badges, uppercase-style small labels.

Display tracking tightens as size increases: -0.6px below 38px, -1.0px from 38–45px, -1.4px at 46px+ — large Fraunces at loose tracking reads as amateurish, so tightening holds it together as a shape at scale.

### Named Rules
**The One Heading Rule.** Every section headline on the landing page uses exactly one treatment (Headline, above), not a per-section size choice — consistency here was a deliberate fix for nine previously-inconsistent sizes across the page.

## Layout

Vertical section rhythm follows a fixed three-step scale rather than hand-picked values:

- **Tight** (72px): supporting beats — founder note, social proof, quiz.
- **Base** (88px): standard content sections.
- **Major** (104px): the two moments that carry the pitch — solution/features, pricing.

This replaced ten near-identical hand-picked values (48/64/72/78/80/88/92/96) that read as accidental rather than composed.

Section backgrounds carry a barely-there vertical gradient (a few percent of luminance lift at the top, settling to flat) plus a hairline top-border seam, so that two adjacent sections sharing the same base color still read as physically separate bands rather than collapsing into one slab.

Content is generally centered in a max-width container (~1160px on the marketing site) with consistent horizontal padding; grids collapse from multi-column to a single column at standard breakpoints, with mobile getting reduced vertical rhythm (tight → 48–72px range).

## Elevation & Depth

Shadows are ambient at rest and amplify as a structural response to hover — both roles at once, not one or the other. Every shadow is two-layer: a tight, low-blur **contact shadow** that grounds a surface against the page, plus a wide, soft **ambient shadow** that lifts it — real light does both simultaneously, and a single flat blur radius is the tell of untouched framework elevation. Both layers are tinted toward the ink color (`#1E2229`) rather than pure black; pure black over the warm cream ground reads as grime, not depth.

### Shadow Vocabulary
- **Card, resting** (contact: `0 1px 2px rgba(30,34,41,~5%)`; ambient: `0 10px-18px 24px rgba(30,34,41,~7-16%)`): the default state for every card and elevated surface.
- **Card, hover** (contact grows to `0 2px 6px`; ambient grows to `0 18px 40px`, both increasing in opacity): the same two-layer shadow, deepened — the interaction signal is elevation increasing, not a new effect appearing.

### Named Rules
**The Tinted-Shadow Rule.** No shadow on this system uses pure black. Every shadow color is the palette's own ink tone at low alpha, so depth reads as "this surface is lit from the same warm light as the page" rather than a generic drop-shadow pasted on top.

## Shapes

A fixed three-step corner-radius family, chosen so each step visibly nests inside the next: **10px** for every interactive control (buttons, inputs), **14px** for standard cards, **18px** for large/hero-weight cards (pricing, the Mission/Vision/Approach cards). Chips, badges, and pill-style elements (the trust badge, nav CTAs on the marketing site) use a full **999px** pill radius as a distinct fourth shape language reserved for label-like elements, not content cards.

### Named Rules
**The Radius Family Rule.** Radius always signals a surface's role: 10px means "you can interact with this," 14px means "this is a card," 18px means "this is a hero-weight card," 999px means "this is a label/pill." A component should never borrow a radius from a different tier.

## Components

### Buttons
- **Shape:** 10px corner radius (Control tier) on the primary product; the marketing site currently renders buttons as a full pill (999px) instead — see Do's and Don'ts.
- **Primary:** Verified Teal background, white text, 14px/28px padding; hover deepens toward `#0B5A54` (Teal Dark) with a subtle lift.
- **Ghost/Secondary:** transparent background, Ink Primary text, 1.5px Border Warm outline; hover shifts both border and text to teal.

### Cards / Containers
- **Corner Style:** 14px standard, 18px for hero-weight cards (see Shapes).
- **Background:** Surface (`#FFFFFF`), occasionally Surface Tint (`#F1ECE3`) for a section-level container rather than a card.
- **Shadow Strategy:** the two-layer ambient/contact shadow from Elevation & Depth; hover deepens it rather than introducing a new effect.
- **Border:** 1px Border Warm, brightening slightly toward the card's own accent color on hover for identity-differentiated cards.
- **Internal Padding:** 24px standard, 28px for hero-weight cards.

### Badges / Pills
- **Style:** Surface background, 1px Border Warm, 999px pill radius, a small color-coded dot (e.g. Confirmation Emerald) where the badge signals a live/confirmed state.

### Navigation
- **Style:** sticky header, translucent Cream background with backdrop blur; nav links are Ink Secondary at rest, shifting to Teal Dark on hover; the primary CTA in the nav is the same pill-shaped Verified Teal button used elsewhere.
- **Mobile:** collapses to a hamburger toggle; the expanded menu is a full-width dropdown sharing the header's Cream background, with each link getting its own hairline bottom border.

## Do's and Don'ts

### Do:
- **Do** reserve Milestone Persimmon strictly for reward/action moments (The 60-30-10 Rule) — if a new card or badge needs a color and isn't a reward moment, reach for the taxonomy family instead.
- **Do** tint every shadow toward Ink Primary rather than using a default framework black (The Tinted-Shadow Rule).
- **Do** keep the corner-radius tier matched to a surface's role — 10px controls, 14px cards, 18px hero cards, 999px pills (The Radius Family Rule).
- **Do** use the fixed three-step section padding scale (72/88/104) rather than a new hand-picked value.
- **Do** use decisive, non-bouncy easing for reveals (`cubic-bezier(0.16, 1, 0.3, 1)`, ~620ms) — motion settles, it never overshoots.

### Don't:
- **Don't** introduce a bright gradient or a generic "tech blue" — the confirmed anti-reference is the generic EdTech/SaaS look this system deliberately avoids.
- **Don't** treat the marketing site's pill-shaped (999px) buttons as the canonical button shape — the primary product uses a 10px control radius for every button; the marketing site currently drifts from this and should be reconciled toward the 10px standard.
- **Don't** reuse the marketing site's neutral text colors (`#4B5157` / `#767D85`) as if they matched the product — they're a cooler-toned approximation of the product's actual warm-toned Ink Secondary (`#57534E`) and Ink Muted (`#8A8478`); align the marketing site to the product's values rather than treating both as equally canonical.
- **Don't** use pure black for any shadow, border, or overlay tint — always the palette's own ink tone at reduced alpha.
