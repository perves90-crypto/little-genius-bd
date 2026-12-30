# Authentication setup

Little Genius BD Phase 1 uses **Email + Password** for parent accounts. This is the selected free-first authentication method.

## Email + password
- Supabase Dashboard → Authentication → Sign In / Providers → Email.
- Enable the Email provider.
- Decide whether email confirmation is required for the launch environment.
- Supabase's default email sender is suitable for limited development/testing only. Configure a production SMTP provider before public launch; provider fees may apply.
- Configure the password recovery redirect/deep link before production release.
- Apply appropriate CAPTCHA and rate limits before public launch.

## Deferred (not enabled in this phase)
- WhatsApp OTP: deferred because a supported messaging provider may charge fees.
- Facebook Login: deferred to a later phase; Meta app credentials and OAuth callback configuration will be needed.
- No paid OTP, SMTP, or social-login provider has been purchased or enabled by this code change.

## Android deep links
Email confirmation and password recovery links need an app return route before production release. Add the Android intent filter only after the standard Flutter Android scaffold is generated, and configure the matching redirect URL in Supabase Auth.

## Verification status
- Email/password sign-up, sign-in, and password-reset calls are present in the Flutter source.
- Parent profile synchronization is implemented in the Supabase database trigger.
- Supabase provider settings and real email delivery have not yet been end-to-end tested on an Android device.
