# Little Genius BD

A bilingual Bangla + English learning app for children aged 2–10, built with Flutter and Supabase.

## Phase 1 foundation

- Android build pipeline: Flutter analyzer and test fixes are being validated in the latest workflow run.

- Flutter app entry point with Supabase initialization.
- Parent registration, email/password sign-in, and password reset.
- Parent dashboard with multiple child profiles.
- Child profile creation and child learning home.
- Supabase database foundation, parent/child ownership policies, curriculum skill mapping, and parent PIN security functions.

## Age-based learning navigation

- Child age selects one of four curriculum levels: Foundation (2–3), Early Learning (4–5), Primary Learning (6–7), or Advanced Learning (8–10).
- The child dashboard loads only active skills mapped to that age level.
- Skills are grouped under their subject; selecting a subject opens its skill list.
- Selecting a skill shows its Beginner, Intermediate, and Advanced milestones and success criteria.
- Current database seed contains 4 age levels, 11 subjects, 16 initial age-specific skill mappings, and 48 skill-level steps.
- These are curriculum/navigation foundations, not finished lesson content. Interactive lessons, audio, games, quizzes, assessment, and progress recording are still to be built.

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
- Offline lesson sync, full parent reporting, subscriptions, and audio playback remain future work.
- Configure production email delivery, redirect/deep links, CAPTCHA, and rate limits before public launch.


## Interactive lesson pilot

- Added a bilingual guided lesson screen that reads published lesson content from Supabase.
- Added three free Foundation (ages 2–3) pilot lessons: Bangla vowels, English A/B, and counting 1–3.
- Each lesson has Bangla and English content records and one stored quiz question.
- Skill navigation now opens the matching published lesson for the child's age level and subject.
- Quizzes are submitted through a server-graded RPC; correct answers are not returned to the client.
- Direct client INSERT/UPDATE access to quiz attempts and learning progress is revoked; the server function validates child ownership and age eligibility.
- Completed lesson count and total learning time are displayed in the child learning home.
- Quiz types beyond single-choice, detailed parent reports, audio playback, and offline lesson caching are not implemented yet.
- Flutter analyzer, Android build, and physical-device testing have not yet been run.


## Parent child-wise learning reports

- Parent dashboard child profiles now include a dedicated learning-report action.
- The report reads only the selected parent's child data through existing Row Level Security policies.
- Summary metrics include completed lessons, learning minutes, quiz attempts, and weighted quiz score rate.
- Includes subject-wise completed lesson counts, recent lesson activity, and the latest 30 quiz attempts.
- Report data is currently empty in the project database because no parent/child test accounts or learning activity have been created yet.
- Flutter analyzer, Android build, and authenticated end-to-end report testing remain pending.


## Daily Learning Goal & Reward System

- Each child profile has a default daily learning target of 15 minutes (configurable range in the database: 5–120 minutes).
- A protected server-side quiz submission records the time spent against the Bangladesh calendar date in `daily_learning_activity`.
- Child Learning Home displays today's minutes against the daily target with a progress indicator.
- Reward catalog seeded with four badges: First Lesson, Five Lessons, Ten Lessons, and First Daily Goal.
- Badge awards are performed server-side and are idempotent; client users cannot insert or update daily activity or reward awards directly.
- Child reward reads remain restricted by existing parent-owned child RLS policies. Daily activity has a parent-owned child SELECT policy and no client write grants.
- The First Daily Goal badge is a one-time achievement; recurring daily streak rewards are not implemented yet.
- Current lesson time is counted when a quiz is successfully submitted. Lessons without a quiz submission do not currently add to daily-goal time.
- Database changes were applied directly through Supabase SQL execution; a checked-in migration file and authenticated end-to-end test remain pending.
