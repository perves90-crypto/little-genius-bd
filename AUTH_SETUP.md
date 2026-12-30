# Authentication provider setup

The Flutter client offers three parent sign-in methods:

1. Email + password (Supabase Auth)
2. WhatsApp one-time password (OTP)
3. Facebook OAuth

The client code is committed, but external provider credentials and callback configuration must be completed before these methods work end-to-end.

## Email + password
- Supabase Dashboard → Authentication → Sign In / Providers → Email.
- Enable Email provider and choose whether email confirmation is required.
- Configure production SMTP before public launch; default mail delivery is restricted for production use.
- Configure the app's password recovery/deep-link route before enabling password recovery in production.

## WhatsApp OTP
Supabase documents WhatsApp OTP support only with Twilio or Twilio Verify.
- Supabase Dashboard → Authentication → Sign In / Providers → Phone.
- Enable Phone provider.
- Configure a supported Twilio/Twilio Verify SMS provider and WhatsApp channel/template as required by the provider.
- Confirm the WhatsApp sender/template and destination country support with the provider.
- Set conservative OTP rate limits and CAPTCHA before public launch.
- Provider fees may apply. No paid provider has been purchased or enabled by this repository change.

## Facebook Login
- Create/configure a Facebook app in Meta for Developers and enable the Facebook Login product.
- In Supabase Dashboard → Authentication → Sign In / Providers → Facebook, enable Facebook and enter the Facebook App ID and App Secret.
- Add the Supabase Auth callback URL shown in the Supabase Facebook provider configuration to the Facebook app's Valid OAuth Redirect URIs.
- Add `io.supabase.flutter://login-callback/` to Supabase Auth's allowed redirect URLs.
- Configure Android intent filters for the same URI scheme in the generated Flutter Android project, then test OAuth return on a physical device.
- Keep the Facebook App Secret only in Supabase provider settings. Never place it in Flutter source, GitHub, or the APK.

## Android OAuth deep link
When the Flutter Android project scaffold is generated, add an intent filter to the MainActivity in `android/app/src/main/AndroidManifest.xml` for:
- scheme: `io.supabase.flutter`
- host: `login-callback`

Do not add an intent filter to an application that does not yet have the standard Flutter Android scaffold.

## Verification status
- Client code paths for email/password, WhatsApp OTP send/verify, and Facebook OAuth initiation are present.
- This repository change does not configure external Meta/Twilio credentials or enable providers in Supabase.
- End-to-end sign-in and Android deep-link return still need device testing.
