# Little Genius BD

A bilingual (Bangla + English) Android learning app for children aged 2–10.

## Product foundation
- Flutter Android client
- Supabase project: `bmpbymvoallbqpkgsgpp` (Mumbai, ap-south-1, Free plan)
- Parent account owns multiple child profiles
- Child profiles have no separate email, phone, or password
- Parent PIN protects parent-only settings and purchases
- Age bands: 2–3 Foundation, 4–5 Early Learning, 6–7 Primary Learning, 8–10 Advanced Learning
- Free + Premium learning access; purchases remain behind a parent gate

## Security requirements
- Never place Supabase service-role or secret keys in the app.
- Use only the publishable key in the client.
- Enforce ownership and authorization with database RLS and server-side functions.
- Never expose parent PIN hashes, answer keys, payment secrets, or audit data to the client.
- Parent PIN verification must use the server-issued short-lived session token for protected actions.

## Current status
- Supabase schema, RLS, age-level/subject seeds, curriculum skill structure, parent auth profile triggers, and PIN/session foundations have been created and security-advisor checked.
- Parent/child end-to-end auth tests are pending.
- This repository starts the Flutter client foundation. Registration/login UI is a presentation prototype until the account identifier and verification flow are finalized.

## Run
Install Flutter stable, then run:
```sh
flutter pub get
flutter run
```

## Configuration
Do not commit secrets. Supply public app configuration at build time using Dart defines or a secure CI environment. The Supabase publishable key is intended for client use; RLS remains mandatory.
