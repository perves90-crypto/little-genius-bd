# Little Genius BD

A bilingual Bangla + English learning app for children aged 2–10, built with Flutter and Supabase.

## Phase 1 foundation

- Flutter app entry point with Supabase initialization.
- Parent registration, email/password sign-in, and password reset.
- Parent dashboard with multiple child profiles.
- Child profile creation and child learning-home placeholder.
- Supabase database foundation, parent/child ownership policies, curriculum skill mapping, and parent PIN security functions.

## Parent security PIN

- Six-digit PIN setup and verification UI is connected to Supabase RPCs.
- PIN attempts are rate-limited by the database: five failed attempts trigger a 15-minute lock.
- Successful verification issues a server-side session token that expires after 10 minutes.
- The app currently keeps this token in memory only; it is cleared on sign-out.
- Parent Settings and payment actions are not yet implemented. Any future sensitive backend action must validate the session token server-side; a hidden screen or client-side flag is not authorization.

## Authentication

Email + Password is the only active parent sign-in method in this free-first phase. WhatsApp OTP and Facebook Login are deferred. See [AUTH_SETUP.md](AUTH_SETUP.md).

## Supabase project

The Flutter client uses the project's publishable key only. Never place a Supabase secret/service-role key in the app or repository.

## Current limitations

- The full Android platform scaffold and APK have not yet been generated.
- No Flutter build, analyzer, or physical-device test has been run yet.
- Child dashboard subject tiles are placeholders; lesson delivery, quizzes, offline sync, parent reports, and subscriptions remain future work.
- Configure production email delivery, redirect/deep links, CAPTCHA, and rate limits before public launch.
