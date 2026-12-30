import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://bmpbymvoallbqpkgsgpp.supabase.co';
const supabasePublishableKey = 'sb_publishable_JHSrQwTaD7Uk9Ja0vpTUUw_DlIH4n4E';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabasePublishableKey);
  runApp(const LittleGeniusApp());
}

final supabase = Supabase.instance.client;

class LittleGeniusApp extends StatelessWidget {
  const LittleGeniusApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF635BDA);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Little Genius BD',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF7F7FF),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF5F5FB),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE5E4F2))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: seed, width: 1.5)),
        ),
      ),
      home: supabase.auth.currentSession == null ? const ParentAuthScreen() : const ParentHomeScreen(),
    );
  }
}

class ParentAuthScreen extends StatefulWidget {
  const ParentAuthScreen({super.key});
  @override
  State<ParentAuthScreen> createState() => _ParentAuthScreenState();
}

class _ParentAuthScreenState extends State<ParentAuthScreen> {
  bool isRegister = false;
  bool useBangla = true;
  bool usePhone = false;
  bool useWhatsApp = true;
  bool obscurePassword = true;
  bool busy = false;
  bool otpSent = false;

  final nameController = TextEditingController();
  final identifierController = TextEditingController();
  final passwordController = TextEditingController();
  final otpController = TextEditingController();

  bool get bn => useBangla;
  String copy(String bangla, String english) => bn ? bangla : english;

  @override
  void dispose() {
    nameController.dispose();
    identifierController.dispose();
    passwordController.dispose();
    otpController.dispose();
    super.dispose();
  }

  void message(String text, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
    ));
  }

  String normalizedPhone(String raw) {
    final value = raw.replaceAll(RegExp(r'[^0-9+]'), '');
    if (value.startsWith('+')) return value;
    if (value.startsWith('880')) return '+$value';
    if (value.startsWith('0')) return '+88$value';
    return '+880$value';
  }

  Future<void> submit() async {
    if (busy) return;
    final identifier = identifierController.text.trim();
    final password = passwordController.text;
    if (isRegister && nameController.text.trim().isEmpty) {
      message(copy('আপনার নাম লিখুন।', 'Please enter your name.'), error: true);
      return;
    }
    if (identifier.isEmpty) {
      message(copy('ইমেইল বা মোবাইল নম্বর লিখুন।', 'Enter your email or mobile number.'), error: true);
      return;
    }
    if (usePhone) {
      if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(identifier.replaceAll(RegExp(r'[\s-]'), ''))) {
        message(copy('সঠিক মোবাইল নম্বর লিখুন।', 'Enter a valid mobile number.'), error: true);
        return;
      }
      await sendPhoneOtp();
      return;
    }
    if (isRegister && password.length < 8) {
      message(copy('পাসওয়ার্ড কমপক্ষে ৮ অক্ষরের হতে হবে।', 'Password must be at least 8 characters.'), error: true);
      return;
    }
    if (password.isEmpty) {
      message(copy('পাসওয়ার্ড লিখুন।', 'Enter your password.'), error: true);
      return;
    }

    setState(() => busy = true);
    try {
      if (isRegister) {
        final response = await supabase.auth.signUp(
          email: identifier,
          password: password,
          data: {'display_name': nameController.text.trim(), 'preferred_language': bn ? 'bn' : 'en'},
        );
        if (response.session != null) {
          openHome();
        } else {
          message(copy('ইমেইলে পাঠানো নিশ্চিতকরণ লিংক খুলুন।', 'Check your email and open the confirmation link.'));
        }
      } else {
        await supabase.auth.signInWithPassword(email: identifier, password: password);
        openHome();
      }
    } on AuthException catch (e) {
      message(e.message, error: true);
    } catch (_) {
      message(copy('সংযোগে সমস্যা হয়েছে। আবার চেষ্টা করুন।', 'Connection problem. Please try again.'), error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> sendPhoneOtp() async {
    setState(() => busy = true);
    try {
      final phone = normalizedPhone(identifierController.text.trim());
      await supabase.auth.signInWithOtp(
        phone: phone,
        channel: OtpChannel.whatsapp,
        shouldCreateUser: isRegister,
        data: isRegister
            ? {'display_name': nameController.text.trim(), 'preferred_language': bn ? 'bn' : 'en'}
            : null,
      );
      if (mounted) setState(() => otpSent = true);
      message(copy('আপনার WhatsApp-এ OTP পাঠানো হয়েছে।', 'An OTP has been sent to your WhatsApp.'));
    } on AuthException catch (e) {
      message(e.message, error: true);
    } catch (_) {
      message(copy('OTP পাঠানো যায়নি। WhatsApp Provider সেটিংস যাচাই করুন।', 'Could not send OTP. Check WhatsApp provider configuration.'), error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> verifyPhoneOtp() async {
    final code = otpController.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      message(copy('৬ সংখ্যার OTP লিখুন।', 'Enter the 6-digit OTP.'), error: true);
      return;
    }
    setState(() => busy = true);
    try {
      await supabase.auth.verifyOTP(
        phone: normalizedPhone(identifierController.text.trim()),
        token: code,
        type: OtpType.sms,
      );
      openHome();
    } on AuthException catch (e) {
      message(e.message, error: true);
    } catch (_) {
      message(copy('OTP যাচাই করা যায়নি। আবার চেষ্টা করুন।', 'OTP verification failed. Please try again.'), error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> signInWithFacebook() async {
    setState(() => busy = true);
    try {
      await supabase.auth.signInWithOAuth(OAuthProvider.facebook, redirectTo: 'io.supabase.flutter://login-callback/');
    } on AuthException catch (e) {
      message(e.message, error: true);
    } catch (_) {
      message(copy('Facebook Login শুরু করা যায়নি। Provider সেটিংস যাচাই করুন।', 'Could not start Facebook Login. Check provider configuration.'), error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> resetPassword() async {
    final email = identifierController.text.trim();
    if (usePhone || email.isEmpty) {
      message(copy('আগে আপনার ইমেইল ঠিকানা লিখুন।', 'Enter your email address first.'), error: true);
      return;
    }
    setState(() => busy = true);
    try {
      await supabase.auth.resetPasswordForEmail(email);
      message(copy('পাসওয়ার্ড রিসেটের নির্দেশনা ইমেইলে পাঠানো হয়েছে।', 'Password reset instructions have been sent by email.'));
    } on AuthException catch (e) {
      message(e.message, error: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void openHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ParentHomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: SegmentedButton<bool>(
                    segments: const [ButtonSegment(value: true, label: Text('বাংলা')), ButtonSegment(value: false, label: Text('English'))],
                    selected: {useBangla},
                    onSelectionChanged: (v) => setState(() => useBangla = v.first),
                    showSelectedIcon: false,
                  ),
                ),
                const SizedBox(height: 14),
                Center(child: Container(
                  width: 92, height: 92,
                  decoration: BoxDecoration(color: const Color(0xFFE9E7FF), borderRadius: BorderRadius.circular(30)),
                  child: const Icon(Icons.auto_awesome_rounded, size: 52, color: Color(0xFF635BDA)),
                )),
                const SizedBox(height: 14),
                const Text('Little Genius BD', textAlign: TextAlign.center, style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(copy('শেখা হোক আনন্দের, প্রতিদিন', 'Make learning joyful, every day'), textAlign: TextAlign.center, style: TextStyle(color: colors.onSurfaceVariant)),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(color: const Color(0xFFECEBFA), borderRadius: BorderRadius.circular(17)),
                  child: Row(children: [
                    _tab(copy('লগ ইন', 'Log in'), !isRegister, () => setState(() { isRegister = false; otpSent = false; })),
                    _tab(copy('নতুন অ্যাকাউন্ট', 'Create account'), isRegister, () => setState(() { isRegister = true; otpSent = false; })),
                  ]),
                ),
                const SizedBox(height: 24),
                Text(
                  otpSent ? copy('OTP যাচাই করুন', 'Verify your OTP') : (isRegister ? copy('অভিভাবক অ্যাকাউন্ট তৈরি করুন', 'Create a parent account') : copy('অভিভাবক হিসেবে প্রবেশ করুন', 'Parent sign in')),
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 7),
                Text(copy('আপনার সন্তানের শেখার যাত্রা পরিচালনা করুন।', 'Manage your child’s learning journey.'), style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13)),
                if (isRegister && !otpSent) ...[
                  const SizedBox(height: 20),
                  _field(nameController, copy('অভিভাবকের নাম', 'Parent name'), copy('আপনার পূর্ণ নাম', 'Your full name'), Icons.person_outline_rounded),
                ],
                if (!otpSent) ...[
                  const SizedBox(height: 18),
                  Text(copy('অ্যাকাউন্টের ধরন', 'Sign-in method'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 9),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(value: false, label: Text(copy('ইমেইল', 'Email')), icon: const Icon(Icons.mail_outline)),
                      ButtonSegment(value: true, label: Text(copy('WhatsApp OTP', 'WhatsApp OTP')), icon: const Icon(Icons.chat_rounded)),
                    ],
                    selected: {usePhone},
                    onSelectionChanged: (v) => setState(() { usePhone = v.first; otpSent = false; }),
                    showSelectedIcon: false,
                  ),
                  const SizedBox(height: 14),
                  _field(identifierController, usePhone ? copy('WhatsApp নম্বর', 'WhatsApp number') : copy('ইমেইল ঠিকানা', 'Email address'), usePhone ? '01XXXXXXXXX' : 'name@example.com', usePhone ? Icons.chat_rounded : Icons.email_outlined, keyboard: usePhone ? TextInputType.phone : TextInputType.emailAddress),
                  if (!usePhone) ...[
                    const SizedBox(height: 16),
                    _field(passwordController, copy('পাসওয়ার্ড', 'Password'), copy('আপনার পাসওয়ার্ড লিখুন', 'Enter your password'), Icons.lock_outline_rounded, obscure: obscurePassword, suffix: IconButton(onPressed: () => setState(() => obscurePassword = !obscurePassword), icon: Icon(obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined))),
                    if (isRegister) Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(copy('কমপক্ষে ৮ অক্ষরের পাসওয়ার্ড ব্যবহার করুন।', 'Use a password with at least 8 characters.'), style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12)),
                    ),
                    if (!isRegister) Align(alignment: Alignment.centerRight, child: TextButton(onPressed: busy ? null : resetPassword, child: Text(copy('পাসওয়ার্ড ভুলে গেছেন?', 'Forgot password?')))),
                  ],
                ] else ...[
                  const SizedBox(height: 18),
                  _field(otpController, copy('৬ সংখ্যার OTP', '6-digit OTP'), '••••••', Icons.password_rounded, keyboard: TextInputType.number),
                  Align(alignment: Alignment.centerRight, child: TextButton(onPressed: busy ? null : sendPhoneOtp, child: Text(copy('আবার OTP পাঠান', 'Resend OTP')))),
                ],
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: busy ? null : (otpSent ? verifyPhoneOtp : submit),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17))),
                  child: busy
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(otpSent ? copy('যাচাই করে প্রবেশ করুন', 'Verify and continue') : (usePhone ? copy('OTP পাঠান', 'Send OTP') : (isRegister ? copy('অ্যাকাউন্ট তৈরি করুন', 'Create account') : copy('প্রবেশ করুন', 'Sign in'))),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 12),
                Row(children: const [Expanded(child: Divider()), Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('OR')), Expanded(child: Divider())]),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: busy ? null : signInWithFacebook,
                  icon: const Icon(Icons.facebook_rounded, color: Color(0xFF1877F2)),
                  label: Text(copy('Facebook দিয়ে চালিয়ে যান', 'Continue with Facebook')),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                ),
                const SizedBox(height: 20),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.shield_outlined, size: 17, color: Color(0xFF23856B)),
                  const SizedBox(width: 7),
                  Flexible(child: Text(copy('আপনার পরিবারের তথ্য নিরাপদ ও ব্যক্তিগত থাকবে', 'Your family information stays private and secure'), textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant))),
                ]),
                const SizedBox(height: 24),
                Text(copy('শিশুরা আলাদা পাসওয়ার্ড ছাড়াই নিজেদের প্রোফাইল থেকে শিখতে পারবে।', 'Children enter through their own profile without a separate password.'), textAlign: TextAlign.center, style: TextStyle(fontSize: 12, height: 1.5, color: colors.onSurfaceVariant)),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(String label, bool selected, VoidCallback onTap) => Expanded(
    child: InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
        decoration: BoxDecoration(color: selected ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(13)),
        child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: selected ? FontWeight.w800 : FontWeight.w500)),
      ),
    ),
  );

  Widget _field(TextEditingController controller, String label, String hint, IconData icon, {TextInputType? keyboard, bool obscure = false, Widget? suffix}) => TextField(
    controller: controller,
    keyboardType: keyboard,
    obscureText: obscure,
    decoration: InputDecoration(labelText: label, hintText: hint, prefixIcon: Icon(icon), suffixIcon: suffix),
  );
}

class ParentHomeScreen extends StatelessWidget {
  const ParentHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Little Genius BD'), actions: [
        IconButton(
          tooltip: 'Sign out',
          onPressed: () async {
            await supabase.auth.signOut();
            if (context.mounted) Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const ParentAuthScreen()), (_) => false);
          },
          icon: const Icon(Icons.logout_rounded),
        ),
      ]),
      body: Center(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.family_restroom_rounded, size: 64, color: Color(0xFF635BDA)),
          const SizedBox(height: 16),
          const Text('Parent account connected', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(user?.email ?? user?.phone ?? 'Parent', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          const Text('Child profile creation is the next implementation step.', textAlign: TextAlign.center),
        ]),
      )),
    );
  }
}
