import 'package:flutter/material.dart';

void main() => runApp(const LittleGeniusApp());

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
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
        scaffoldBackgroundColor: const Color(0xFFF7F7FF),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF5F5FB),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE5E4F2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: seed, width: 1.5),
          ),
        ),
      ),
      home: const ParentAuthScreen(),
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
  bool obscurePassword = true;

  final nameController = TextEditingController();
  final identifierController = TextEditingController();
  final passwordController = TextEditingController();

  String get t => useBangla ? 'bn' : 'en';

  @override
  void dispose() {
    nameController.dispose();
    identifierController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String copy(String bn, String en) => useBangla ? bn : en;

  void showPrototypeNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(copy(
          'এটি UI প্রোটোটাইপ। Supabase Authentication সংযোগ পরবর্তী ধাপে যুক্ত হবে।',
          'UI prototype only. Supabase Authentication will be connected in the next step.',
        )),
      ),
    );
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(value: true, label: const Text('বাংলা')),
                        ButtonSegment(value: false, label: const Text('English')),
                      ],
                      selected: {useBangla},
                      onSelectionChanged: (value) => setState(() => useBangla = value.first),
                      showSelectedIcon: false,
                      style: ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        textStyle: WidgetStateProperty.all(const TextStyle(fontSize: 12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9E7FF),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, size: 52, color: Color(0xFF635BDA)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Little Genius BD',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    copy('শেখা হোক আনন্দের, প্রতিদিন', 'Make learning joyful, every day'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(color: const Color(0xFFECEBFA), borderRadius: BorderRadius.circular(17)),
                    child: Row(
                      children: [
                        _modeTab(copy('লগ ইন', 'Log in'), !isRegister, () => setState(() => isRegister = false)),
                        _modeTab(copy('নতুন অ্যাকাউন্ট', 'Create account'), isRegister, () => setState(() => isRegister = true)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    isRegister ? copy('অভিভাবক অ্যাকাউন্ট তৈরি করুন', 'Create a parent account') : copy('অভিভাবক হিসেবে প্রবেশ করুন', 'Parent sign in'),
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    copy('আপনার সন্তানের শেখার যাত্রা পরিচালনা করুন।', 'Manage your child’s learning journey.'),
                    style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
                  ),
                  if (isRegister) ...[
                    const SizedBox(height: 20),
                    _field(
                      controller: nameController,
                      label: copy('অভিভাবকের নাম', 'Parent name'),
                      hint: copy('আপনার পূর্ণ নাম', 'Your full name'),
                      icon: Icons.person_outline_rounded,
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(copy('অ্যাকাউন্টের ধরন', 'Account identifier'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 9),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(value: false, label: Text(copy('ইমেইল', 'Email')), icon: const Icon(Icons.mail_outline)),
                      ButtonSegment(value: true, label: Text(copy('মোবাইল', 'Phone')), icon: const Icon(Icons.phone_iphone)),
                    ],
                    selected: {usePhone},
                    onSelectionChanged: (value) => setState(() {
                      usePhone = value.first;
                      identifierController.clear();
                    }),
                    showSelectedIcon: false,
                  ),
                  const SizedBox(height: 14),
                  _field(
                    controller: identifierController,
                    label: usePhone ? copy('মোবাইল নম্বর', 'Mobile number') : copy('ইমেইল ঠিকানা', 'Email address'),
                    hint: usePhone ? '01XXXXXXXXX' : 'name@example.com',
                    icon: usePhone ? Icons.phone_outlined : Icons.email_outlined,
                    keyboardType: usePhone ? TextInputType.phone : TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  _field(
                    controller: passwordController,
                    label: copy('পাসওয়ার্ড', 'Password'),
                    hint: copy('আপনার পাসওয়ার্ড লিখুন', 'Enter your password'),
                    icon: Icons.lock_outline_rounded,
                    obscure: obscurePassword,
                    suffix: IconButton(
                      onPressed: () => setState(() => obscurePassword = !obscurePassword),
                      icon: Icon(obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  ),
                  if (isRegister) ...[
                    const SizedBox(height: 9),
                    Text(
                      copy('কমপক্ষে ৮ অক্ষরের শক্তিশালী পাসওয়ার্ড ব্যবহার করুন।', 'Use a strong password with at least 8 characters.'),
                      style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
                    ),
                  ],
                  if (!isRegister)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: showPrototypeNotice,
                        child: Text(copy('পাসওয়ার্ড ভুলে গেছেন?', 'Forgot password?')),
                      ),
                    ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: showPrototypeNotice,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    child: Text(isRegister ? copy('অ্যাকাউন্ট তৈরি করুন', 'Create account') : copy('প্রবেশ করুন', 'Sign in')),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shield_outlined, size: 17, color: Color(0xFF23856B)),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          copy('আপনার পরিবারের তথ্য নিরাপদ ও ব্যক্তিগত থাকবে', 'Your family information stays private and secure'),
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    copy('শিশুরা আলাদা পাসওয়ার্ড ছাড়াই নিজেদের প্রোফাইল থেকে শিখতে পারবে।', 'Children enter through their own profile without a separate password.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, height: 1.5, color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _modeTab(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(13),
            boxShadow: selected ? [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)] : null,
          ),
          child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: selected ? FontWeight.w800 : FontWeight.w500)),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
      ),
    );
  }
}
