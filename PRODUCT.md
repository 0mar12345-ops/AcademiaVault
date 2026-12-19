# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

**Primary:** ambitious secondary-school students (roughly Year 12–13 / A-Level, IB, or equivalent international curricula), often in the UAE/Gulf and wider international-school context, preparing competitive university admissions applications — tracking competitions, scholarships, and target universities, and wanting real feedback without paying for a private admissions consultant.

**Secondary (confirmed, still early):** parents, who want visibility into their child's progress rather than just promises; and schools/counsellors, who can register interest in cohort dashboards and performance reporting ("For Schools" persona, "Request a pilot" CTA). Both are genuine operating audiences the landing page already addresses, not purely aspirational marketing.

## Product Purpose

AcademiaVault (product name; the codebase/package is still named `milestone_os`) is a free, structured workspace that replaces a scattered mix of spreadsheets, bookmarks, and paid consultants for university admissions prep. It centralizes competition tracking, scholarship tracking, a 150+ university directory, and AI-powered coaching (essay feedback and step-by-step problem-solving guidance). Success looks like: a student's whole academic profile lives in one place, they get real feedback on demand, and they can see and improve a competitiveness signal (the GCI) over time — all without paying for a private consultant.

## Positioning

Hand-entered from official pages, not scraped, competition/scholarship/university data, combined with a free AI coach available to any student and a Global Competitiveness Index (GCI) score, positioned as a credible free alternative to expensive private university-admissions consultants. Founder-market fit is a real, load-bearing part of this: built by a recent high-school graduate (Omar, 18, based in Sharjah) who lived the admissions problem himself.

The AIS Sharjah (Australian International School Sharjah) relationship is currently **"in early pilot discussions"** — not yet an active, confirmed pilot. This exact framing was deliberately corrected this session (from overstated "currently piloting" language) across the landing page, FAQ, and marketing site, and is a standing accuracy bar for any future copy about this or other partnerships.

## Operating Context

- Ships as a Flutter Web app. Marketing site at `academiavault.com` (separate static HTML/CSS in `marketing-site/`); the product itself is hosted via Firebase Hosting (`competeos.web.app`, moving under an `app.` subdomain of the same custom domain).
- Backend: Firebase (Firestore, Firebase Auth, Firebase App Check via reCAPTCHA v3) and Firebase AI Logic (Gemini) for AI coaching — authenticated through Firebase Auth, no client-side API key.
- Core student flows: onboarding (a short multi-question flow), a Vault/profile (subjects, achievements, leadership roles, tracked competitions/scholarships, university applications), a Strategy Hub, a Matchmaker (university matching + registration flow), a Scholarships screen, a Blog, a University Directory (150+ real entries, filterable by region), Settings (profile, portfolio, privacy, badges, account), gamification (XP/levels/streaks/badges), Study Battles (gamified quizzes with a leaderboard), Anonymous Peer Rescue (anonymous peer help requests), an opt-in public portfolio link, and a GCI screen with a public leaderboard.
- The landing page presents distinct "For Students" / "For Parents" / "For Schools" persona sections.

## Capabilities and Constraints

**Confirmed capabilities:** competition tracking; scholarship tracking; a 150+ university directory with region filters (UK, USA, Canada, UAE, Middle East, Asia, Europe, Africa, South America, Singapore, Australia); an AI coach (essay feedback + problem-solving guidance) via Firebase AI Logic; GCI scoring with a public leaderboard; gamification (XP/levels/badges/streaks); Study Battles quizzes; Anonymous Peer Rescue; opt-in portfolio sharing; cookie consent with a granular preferences sheet; an FAQ.

**Terminology:** "GCI" = Global Competitiveness Index (the same concept is also called "Global Student Index" in some feature-card copy — both terms currently appear in the app). "Study Battle" = a gamified quiz. "Peer Rescue" = anonymous peer help requests. "Vault" = a student's profile/portfolio data.

**Business model — partially settled:**
- Confirmed: the core student workspace is free; there's a planned paid "Strategic" tier that adds deeper/priority AI coaching access, currently waitlist only until payments and a business licence exist; AdSense is currently live in the web app's `<head>`.
- Confirmed: the Strategic tier's planned founding price is $39/month, kept for as long as the member stays subscribed. No payments are taken today.
- Explicitly undecided (do not invent specifics): the Strategic tier's exact scope (e.g. AI-coaching session limits) beyond the price above, and exactly what stays free-forever versus what might eventually be gated.

**Constraint:** AIS Sharjah is a pilot-discussion relationship, not a confirmed pilot — see Positioning. Any copy implying an active pilot, named partnership, or specific institutional commitment beyond "early discussions" is currently inaccurate.

## Brand Commitments

- Product name: **AcademiaVault**. Founder: Omar, 18, based in Sharjah — founded his school's Entrepreneurship Club, self-taught, built AcademiaVault because he needed it himself while applying to university. This founder story is used verbatim on the landing page and marketing site and should stay accurate to these facts.
- Voice: founder-driven, plain, and deliberately non-overstating — the AIS Sharjah correction (Positioning, above) is the concrete precedent for this standard.
- Established visual identity (Fraunces/Inter typography, the "Cognitive Boost" light palette, a merged dark palette) already exists but is DESIGN.md territory, not recorded here; run `/impeccable document` to capture it independently.

## Evidence on Hand

- Real, verified content already exists and should be treated as ground truth: 150 real university entries (`lib/data/universities_data.dart`), real competitions and scholarships data, real quiz content, and a real FAQ.
- A seeded demo account (`[demo account omitted]`, persona "Amelia Chen") exists purely for screenshots/demos. It is a realistic but fictional profile — never treat it or its data as a real testimonial, case study, or user evidence.
- No real testimonials, press mentions, or case studies exist yet. Future work must not fabricate any.
- Brand/photo assets exist at `assets/images/` (logo, hero screenshots, founder photo, mascot, school photos).

## Product Principles

1. **Free-first, always.** The core student workspace (competition/scholarship/university tracking, basic AI coaching) is free forever; monetization (Strategic tier, ads) must never gate that core experience.
2. **Sourced from official pages, not scraped.** Every competition, scholarship, and university listing is entered by hand from its official source. This is a stated differentiator that must not be undermined by convenience shortcuts.
3. **Say only what's true, especially about partnerships.** Status claims about pilots, partnerships, or traction must match the actual current state, not aspirational framing — the AIS Sharjah correction is the concrete precedent.
4. **Built by a student, for students.** Founder-authenticity is a real asset, not just marketing copy; product decisions should stay grounded in real problems the founder or piloting students actually hit.
5. **First-load performance is a product concern.** For a global, often-mobile audience, startup and first-paint time are treated as a genuine product requirement, not a nice-to-have.
