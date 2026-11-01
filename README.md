# AcademiaVault

A web platform that helps high school students find, track and prove progress toward universities, competitions and scholarships.

- Website: https://academiavault.com
- App: https://app.academiavault.com

AcademiaVault is built and maintained by Omar Cardy, a student at Sorbonne University Abu Dhabi, as a solo project.

## What it does

- University explorer with 150 universities
- 53 competitions and 16 scholarships tracked
- Personal dashboard and a shareable portfolio page
- AI tools (essay and problem coaching, university matching, recommendation letter drafts) powered by Gemini through Firebase AI Logic
- Recommendation letter flow: a student requests a letter, an AI drafts it, and the teacher reviews and signs through a private link without needing an account
- A short quiz that gives students a profile type

The paid "Strategic" tier is a waitlist only. No payments are taken.

## Tech stack

- Flutter Web (CanvasKit) with Riverpod and go_router
- Firebase: Hosting, Firestore, Authentication, App Check (reCAPTCHA v3) and Firebase AI Logic
- Marketing site: static HTML, CSS and JavaScript with GSAP, in `marketing-site/`

## Project structure

- `lib/` - the Flutter app (views, services, models, data)
- `marketing-site/` - the public landing page
- `firestore.rules` - database security rules
- `firebase.json` - two hosting targets: `app` (build/web) and `marketing`
- `PRODUCT.md` and `DESIGN.md` - product and design notes

## Security notes

- Firestore access is controlled by security rules in `firestore.rules`. Firebase client keys in the repo are public identifiers by design and are not secrets.
- Recommendation letter links use a 32 character cryptographically random token. Listing the collection is blocked, and signing is limited to a single approval of a pending letter.
- App Check protects the AI endpoints.

## Running locally

1. Install Flutter and the Firebase CLI.
2. Run `flutter pub get`.
3. Run `flutter run -d chrome`.

The app talks to a live Firebase project, so a fresh clone needs its own Firebase project and configuration (`flutterfire configure`).

## Status

Live and in early development. Currently pre-revenue with early users.

## Licence

Shared for review purposes. All rights reserved.
