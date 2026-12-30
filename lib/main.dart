// Little Genius BD Flutter application entry point.
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'interactive_lesson_screen.dart';
import 'parent_child_report_screen.dart';
import 'widgets/three_d_learning_button.dart';

const supabaseUrl = 'https://bmpbymvoallbqpkgsgpp.supabase.co';
const supabasePublishableKey = 'sb_publishable_JHSrQwTaD7Uk9Ja0vpTUUw_DlIH4n4E';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabasePublishableKey);
  runApp(const LittleGeniusApp());
}

final supabase = Supabase.instance.client;

// Kept only in memory; server-side PIN session expires after 10 minutes.
String? parentPinSessionToken;
DateTime? parentPinSessionExpiresAt;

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
  bool obscurePassword = true;
  bool busy = false;

  final nameController = TextEditingController();
  final identifierController = TextEditingController();
  final passwordController = TextEditingController();

  bool get bn => useBangla;
  String copy(String bangla, String english) => bn ? bangla : english;

  @override
  void dispose() {
    nameController.dispose();
    identifierController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void message(String text, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
    ));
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
      message(copy('ইমেইল ঠিকানা লিখুন।', 'Enter your email address.'), error: true);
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
          emailRedirectTo: 'littlegeniusbd://login-callback',
        );
        if (response.session != null) {
          openHome();
        } else {
          message(copy('ইমেইলে পাঠানো নিশ্চিতকরণ লিংক খুলুন।', 'Check your email and open the confirmation link.'));
        }
      } else {
        await supabase.auth.signInWithPassword(email: identifier, password: password);
        await supabase.auth.updateUser(UserAttributes(data: {'parent_ui_language': bn ? 'bn' : 'en'}));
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

  Future<void> resetPassword() async {
    final email = identifierController.text.trim();
    if (email.isEmpty) {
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
                    _tab(copy('লগ ইন', 'Log in'), !isRegister, () => setState(() { isRegister = false; })),
                    _tab(copy('নতুন অ্যাকাউন্ট', 'Create account'), isRegister, () => setState(() { isRegister = true; })),
                  ]),
                ),
                const SizedBox(height: 24),
                Text(
                  isRegister ? copy('অভিভাবক অ্যাকাউন্ট তৈরি করুন', 'Create a parent account') : copy('অভিভাবক হিসেবে প্রবেশ করুন', 'Parent sign in'),
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 7),
                Text(copy('আপনার সন্তানের শেখার যাত্রা পরিচালনা করুন।', 'Manage your child’s learning journey.'), style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13)),
                if (isRegister) ...[
                  const SizedBox(height: 20),
                  _field(nameController, copy('অভিভাবকের নাম', 'Parent name'), copy('আপনার পূর্ণ নাম', 'Your full name'), Icons.person_outline_rounded),
                ],
                ...[
                  const SizedBox(height: 14),
                  _field(identifierController, copy('ইমেইল ঠিকানা', 'Email address'), 'name@example.com', Icons.email_outlined, keyboard: TextInputType.emailAddress),
                    const SizedBox(height: 16),
                    _field(passwordController, copy('পাসওয়ার্ড', 'Password'), copy('আপনার পাসওয়ার্ড লিখুন', 'Enter your password'), Icons.lock_outline_rounded, obscure: obscurePassword, suffix: IconButton(onPressed: () => setState(() => obscurePassword = !obscurePassword), icon: Icon(obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined))),
                    if (isRegister) Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(copy('কমপক্ষে ৮ অক্ষরের পাসওয়ার্ড ব্যবহার করুন।', 'Use a password with at least 8 characters.'), style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12)),
                    ),
                    if (!isRegister) Align(alignment: Alignment.centerRight, child: TextButton(onPressed: busy ? null : resetPassword, child: Text(copy('পাসওয়ার্ড ভুলে গেছেন?', 'Forgot password?')))),
                  ],
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: busy ? null : submit,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17))),
                  child: busy
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(isRegister ? copy('অ্যাকাউন্ট তৈরি করুন', 'Create account') : copy('প্রবেশ করুন', 'Sign in'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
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

const Map<String, IconData> childAvatars = {
  'apple': Icons.eco_rounded, 'bear': Icons.pets_rounded,
  'cat': Icons.catching_pokemon_rounded, 'dog': Icons.pets_rounded,
  'elephant': Icons.emoji_nature_rounded, 'fox': Icons.toys_rounded,
  'lion': Icons.pets_rounded, 'monkey': Icons.face_rounded,
  'panda': Icons.cruelty_free_rounded, 'rabbit': Icons.forest_rounded,
  'tiger': Icons.pets_rounded, 'turtle': Icons.spa_rounded,
};

class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({super.key});
  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}
class _ParentHomeScreenState extends State<ParentHomeScreen> {
  bool loading = true;
  bool parentBn = true;
  List<Map<String, dynamic>> children = [];
  String copy(String bn, String en) => parentBn ? bn : en;
  @override
  void initState() { super.initState(); loadParentLanguage(); loadChildren(); }
  Future<void> loadParentLanguage() async {
    final metadata = supabase.auth.currentUser?.userMetadata ?? {};
    final language = metadata['parent_ui_language'] ?? metadata['preferred_language'];
    if (mounted && (language == 'bn' || language == 'en')) setState(() => parentBn = language == 'bn');
  }
  Future<void> changeParentLanguage(bool bangla) async {
    setState(() => parentBn = bangla);
    try { await supabase.auth.updateUser(UserAttributes(data: {'parent_ui_language': bangla ? 'bn' : 'en'})); }
    catch (_) { notice(copy('ভাষার পছন্দ সংরক্ষণ করা যায়নি।','Could not save the language preference.'), error: true); }
  }
  void notice(String value, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null));
  }
  Future<void> loadChildren() async {
    setState(() => loading = true);
    try {
      final rows = await supabase.from('child_profiles')
        .select('id, display_name, birth_date, age_years, avatar_key, preferred_language, daily_goal_minutes')
        .eq('is_active', true).order('created_at');
      if (mounted) setState(() => children = List<Map<String, dynamic>>.from(rows));
    } on PostgrestException catch (e) { notice(e.message, error: true); }
    catch (_) { notice(copy('শিশুর প্রোফাইল লোড করা যায়নি।', 'Could not load child profiles.'), error: true); }
    finally { if (mounted) setState(() => loading = false); }
  }
  Future<void> addChild() async {
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ChildProfileCreateScreen(isBangla: parentBn)));
    if (done == true) loadChildren();
  }
  Future<void> signOut() async {
    parentPinSessionToken = null;
    parentPinSessionExpiresAt = null;
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ParentAuthScreen()), (_) => false);
  }
  @override
  Widget build(BuildContext context) {
    final email = supabase.auth.currentUser?.email ?? 'Parent';
    return Scaffold(appBar: AppBar(title: const Text('Little Genius BD'),
      actions: [
        PopupMenuButton<bool>(tooltip: 'Language', onSelected: changeParentLanguage,
          itemBuilder: (_) => const [PopupMenuItem(value: true, child: Text('বাংলা')), PopupMenuItem(value: false, child: Text('English'))], icon: const Icon(Icons.language_rounded)),
        IconButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ParentPinScreen(isBangla: parentBn))), icon: const Icon(Icons.lock_outline_rounded), tooltip: copy('অভিভাবক নিরাপত্তা', 'Parent Security')),
        IconButton(onPressed: signOut, icon: const Icon(Icons.logout_rounded)),
      ]),
      body: SafeArea(child: loading ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(onRefresh: loadChildren, child: ListView(padding: const EdgeInsets.all(20),
          children: [
            const Icon(Icons.family_restroom_rounded, size: 58, color: Color(0xFF635BDA)),
            const SizedBox(height: 12),
            Text(copy('অভিভাবক ড্যাশবোর্ড', 'Parent Dashboard'), textAlign: TextAlign.center,
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text(email, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Text(copy('শিশুর প্রোফাইল (', 'Child Profiles (') + children.length.toString() + ')',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            if (children.isEmpty) Padding(padding: const EdgeInsets.all(22),
              child: Column(children: [
                Icon(Icons.child_care_rounded, size: 48, color: Color(0xFF8B83E8)),
                SizedBox(height: 10),
                Text(copy('এখনো কোনো শিশুর প্রোফাইল তৈরি হয়নি', 'No child profiles yet.'), textAlign: TextAlign.center),
              ])),
            ...children.map((child) => Card(elevation: 0, child: ListTile(
              leading: CircleAvatar(backgroundColor: const Color(0xFFECEBFA),
                child: Icon(childAvatars[child['avatar_key']] ?? Icons.face_rounded,
                  color: const Color(0xFF635BDA))),
              title: Text(child['display_name'] as String),
              subtitle: Text((child['age_years'] ?? '—').toString() + (parentBn ? ' বছর' : ' years')),
              trailing: IconButton(
                tooltip: copy('শেখার রিপোর্ট', 'Learning report'),
                icon: const Icon(Icons.analytics_outlined, color: Color(0xFF635BDA)),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ParentChildReportScreen(child: child, isBangla: parentBn))),
              ),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ChildLearningHomeScreen(child: child)))))),
            const SizedBox(height: 12),
            ThreeDLearningButton(onPressed: addChild, icon: Icons.add_rounded,
              label: copy('নতুন শিশুর প্রোফাইল তৈরি করুন', 'Create child profile'), backgroundColor: const Color(0xFF635BDA)),
          ]))),
    );
  }
}

class ChildProfileCreateScreen extends StatefulWidget {
  const ChildProfileCreateScreen({super.key, this.isBangla = true});
  final bool isBangla;
  @override
  State<ChildProfileCreateScreen> createState() => _ChildProfileCreateScreenState();
}
class _ChildProfileCreateScreenState extends State<ChildProfileCreateScreen> {
  bool get bn => widget.isBangla;
  String copy(String bangla, String english) => bn ? bangla : english;
  final nameController = TextEditingController();
  DateTime? birthDate;
  String avatar = 'panda';
  String language = 'bn';
  bool saving = false;
  @override
  void dispose() { nameController.dispose(); super.dispose(); }
  int ageOn(DateTime date) {
    final now = DateTime.now();
    var age = now.year - date.year;
    if (now.month < date.month || (now.month == date.month && now.day < date.day)) age--;
    return age;
  }
  Future<void> chooseDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(context: context,
      initialDate: birthDate ?? DateTime(now.year - 5, now.month, now.day),
      firstDate: DateTime(now.year - 10, 1, 1),
      lastDate: DateTime(now.year - 2, 12, 31),
      helpText: copy('শিশুর জন্মতারিখ নির্বাচন করুন', 'Select child date of birth'));
    if (picked != null) setState(() => birthDate = picked);
  }
  Future<void> save() async {
    final name = nameController.text.trim();
    if (name.isEmpty || name.length > 60 || birthDate == null ||
        ageOn(birthDate!) < 2 || ageOn(birthDate!) > 10) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(copy('নাম দিন এবং শিশুর বয়স ২ থেকে ১০ বছরের মধ্যে নির্বাচন করুন।', 'Enter a name and select an age between 2 and 10 years.'))));
      return;
    }
    final parentId = supabase.auth.currentUser?.id;
    if (parentId == null) return;
    setState(() => saving = true);
    try {
      final date = birthDate!;
      final dateText = date.year.toString().padLeft(4, '0') + '-' +
        date.month.toString().padLeft(2, '0') + '-' + date.day.toString().padLeft(2, '0');
      await supabase.from('child_profiles').insert({
        'parent_id': parentId, 'display_name': name, 'birth_date': dateText,
        'avatar_key': avatar, 'preferred_language': language, 'is_active': true,
      });
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on PostgrestException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(copy('প্রোফাইল সংরক্ষণ করা যায়নি। আবার চেষ্টা করুন।', 'Could not save the profile. Please try again.')), backgroundColor: Theme.of(context).colorScheme.error));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(copy('প্রোফাইল তৈরি করা যায়নি। আবার চেষ্টা করুন।', 'Could not create the profile. Please try again.'))));
    } finally { if (mounted) setState(() => saving = false); }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(copy('শিশুর প্রোফাইল তৈরি করুন', 'Create Child Profile'))),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
        Text(copy('শিশুর তথ্য দিন', 'Child Information'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        TextField(controller: nameController, maxLength: 60,
          decoration: InputDecoration(labelText: copy('শিশুর নাম', 'Child name'), hintText: copy('যেমন: আয়ান', 'e.g. Ayan'),
            prefixIcon: Icon(Icons.person_outline_rounded))),
        const SizedBox(height: 12),
        ThreeDLearningButton(onPressed: chooseDate, icon: Icons.calendar_month_rounded,
          label: birthDate == null ? 'জন্মতারিখ নির্বাচন করুন' :
            birthDate!.day.toString() + '/' + birthDate!.month.toString() + '/' +
            birthDate!.year.toString() + (bn ? ' • বয়স ' : ' • Age ') + ageOn(birthDate!).toString() + (bn ? ' বছর' : ' years'),
          backgroundColor: const Color(0xFF3986D8)),
        const SizedBox(height: 20),
        Text(copy('Avatar নির্বাচন করুন', 'Choose an avatar'), style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, children: childAvatars.entries.map((entry) {
          final selected = avatar == entry.key;
          return Material(color: Colors.transparent, child: InkWell(
            borderRadius: BorderRadius.circular(15),
            onTap: () => setState(() => avatar = entry.key),
            child: AnimatedContainer(duration: const Duration(milliseconds: 160),
              width: 56, height: 56,
              decoration: BoxDecoration(
                gradient: selected ? const LinearGradient(colors: [Color(0xFFE2DFFF), Color(0xFFC8C1FF)]) : null,
                color: selected ? null : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: selected ? const Color(0xFF635BDA) : const Color(0xFFE5E4F2), width: selected ? 2 : 1),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(selected ? .14 : .06), blurRadius: selected ? 8 : 4, offset: Offset(0, selected ? 4 : 2))]),
              child: Icon(entry.value, color: const Color(0xFF635BDA)))));
        }).toList()),
        const SizedBox(height: 20),
        Text(copy('শেখার ভাষা', 'Learning language'), style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        SegmentedButton<String>(segments: const [
          ButtonSegment(value: 'bn', label: Text('বাংলা')),
          ButtonSegment(value: 'en', label: Text('English'))],
          selected: {language}, showSelectedIcon: false,
          onSelectionChanged: (v) => setState(() => language = v.first)),
        const SizedBox(height: 26),
        ThreeDLearningButton(onPressed: saving ? null : save, loading: saving,
          icon: Icons.save_rounded, label: copy('প্রোফাইল সংরক্ষণ করুন', 'Save Profile'),
          backgroundColor: const Color(0xFF239B72)),
      ])));
  }
}

class ChildLearningHomeScreen extends StatefulWidget {
  const ChildLearningHomeScreen({super.key, required this.child});
  final Map<String, dynamic> child;
  @override
  State<ChildLearningHomeScreen> createState() => _ChildLearningHomeScreenState();
}

class _ChildLearningHomeScreenState extends State<ChildLearningHomeScreen> {
  bool loading = true;
  String? error;
  Map<String, dynamic>? ageLevel;
  List<Map<String, dynamic>> skills = [];
  int completedLessons = 0;
  int totalLearningSeconds = 0;
  int todayLearningSeconds = 0;
  int dailyGoalMinutes = 15;
  List<Map<String, dynamic>> earnedRewards = [];

  int? get childAge {
    final value = widget.child['age_years'];
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  @override
  void initState() { super.initState(); loadCurriculum(); }

  Future<void> loadCurriculum() async {
    setState(() { loading = true; error = null; });
    try {
      final age = childAge;
      if (age == null || age < 2 || age > 10) {
        throw Exception('শিশুর বয়সের তথ্য পাওয়া যায়নি। অভিভাবক ড্যাশবোর্ড থেকে প্রোফাইল আপডেট করুন।');
      }
      final levels = await supabase.from('age_levels')
        .select('id, code, title_bn, title_en, min_age, max_age')
        .eq('is_active', true).lte('min_age', age).gte('max_age', age).limit(1);
      if (levels.isEmpty) throw Exception('এই বয়সের জন্য শেখার স্তর পাওয়া যায়নি।');
      final selectedLevel = Map<String, dynamic>.from(levels.first);
      final rows = await supabase.from('curriculum_skills')
        .select('id, code, title_bn, title_en, learning_objective_bn, learning_objective_en, subject_id, age_level_id, sort_order, subjects!inner(id, code, title_bn, title_en, icon_key, sort_order)')
        .eq('age_level_id', selectedLevel['id']).eq('is_active', true)
        .order('sort_order');
      final progressRows = await supabase.from('learning_progress')
        .select('status, time_spent_seconds')
        .eq('child_id', widget.child['id']);
      final progress = List<Map<String, dynamic>>.from(progressRows);
      final completed = progress.where((row) => row['status'] == 'completed').length;
      final seconds = progress.fold<int>(0, (sum, row) =>
        sum + ((row['time_spent_seconds'] as num?)?.toInt() ?? 0));
      final now = DateTime.now();
      final today = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final todayRows = await supabase.from('daily_learning_activity')
        .select('time_spent_seconds, completed_lessons')
        .eq('child_id', widget.child['id']).eq('activity_date', today).limit(1);
      final todaySeconds = todayRows.isEmpty ? 0 :
        ((todayRows.first['time_spent_seconds'] as num?)?.toInt() ?? 0);
      final rewardsRows = await supabase.from('child_rewards')
        .select('awarded_at, rewards(code, title_bn, title_en, icon_key, points)')
        .eq('child_id', widget.child['id']).order('awarded_at', ascending: false);
      if (!mounted) return;
      setState(() {
        ageLevel = selectedLevel;
        skills = List<Map<String, dynamic>>.from(rows);
        completedLessons = completed;
        totalLearningSeconds = seconds;
        todayLearningSeconds = todaySeconds;
        dailyGoalMinutes = ((widget.child['daily_goal_minutes'] as num?)?.toInt() ?? 15);
        earnedRewards = List<Map<String, dynamic>>.from(rewardsRows);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { error = widget.child['preferred_language'] == 'en' ? 'Could not load learning content. Please check your connection and try again.' : 'শেখার বিষয়বস্তু লোড করা যায়নি। ইন্টারনেট সংযোগ পরীক্ষা করে আবার চেষ্টা করো।'; loading = false; });
    }
  }

  IconData subjectIcon(String? code) {
    switch (code) {
      case 'BANGLA': return Icons.menu_book_rounded;
      case 'ENGLISH': return Icons.translate_rounded;
      case 'MATHEMATICS': return Icons.calculate_rounded;
      case 'GENERAL_KNOWLEDGE': return Icons.public_rounded;
      case 'SCIENCE': return Icons.science_rounded;
      case 'ETHICS_SOCIAL': return Icons.volunteer_activism_rounded;
      case 'CREATIVE_LEARNING': return Icons.palette_rounded;
      case 'BRAIN_DEVELOPMENT': return Icons.psychology_rounded;
      case 'SPEAKING_LISTENING': return Icons.record_voice_over_rounded;
      case 'EDUCATIONAL_GAMES': return Icons.extension_rounded;
      case 'ASSESSMENT': return Icons.quiz_rounded;
      default: return Icons.school_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.child['display_name'] as String? ?? 'বন্ধু';
    final bn = widget.child['preferred_language'] != 'en';
    final age = childAge?.toString() ?? '';
    final stage = ageLevel == null ? '' : (bn ? ageLevel!['title_bn'] : ageLevel!['title_en']).toString();
    return Scaffold(
      appBar: AppBar(title: const Text('Little Genius BD')),
      body: SafeArea(
        child: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
            ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
                mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.cloud_off_rounded, size: 48),
                  const SizedBox(height: 12),
                  Text(error!, textAlign: TextAlign.center),
                  const SizedBox(height: 14),
                  ThreeDLearningButton(onPressed: loadCurriculum, icon: Icons.refresh_rounded,
                    label: bn ? 'আবার চেষ্টা করো' : 'Try again', backgroundColor: const Color(0xFF3986D8)),
                ])))
            : RefreshIndicator(onRefresh: loadCurriculum, child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Center(child: CircleAvatar(radius: 38, backgroundColor: const Color(0xFFECEBFA),
                    child: Icon(childAvatars[widget.child['avatar_key']] ?? Icons.face_rounded,
                      size: 42, color: const Color(0xFF635BDA)))),
                  const SizedBox(height: 12),
                  Text((bn ? 'হ্যালো, ' : 'Hello, ') + name + '!',
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text(bn ? age + ' বছর • ' + stage : 'Age ' + age + ' • ' + stage,
                    textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 18),
                  Card(
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xFFECEBFA),
                          child: Icon(Icons.emoji_events_rounded, color: Color(0xFF635BDA)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(bn ? 'তোমার শেখার অগ্রগতি' : 'Your learning progress',
                            style: const TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(bn
                            ? '$completedLessons টি পাঠ সম্পন্ন • ${(totalLearningSeconds ~/ 60)} মিনিট শেখা'
                            : '$completedLessons lessons completed • ${(totalLearningSeconds ~/ 60)} min learning',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
                        ])),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 0,
                    color: const Color(0xFFFFF7E5),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          const Icon(Icons.flag_rounded, color: Color(0xFFE39A20)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(bn ? 'আজকের শেখার লক্ষ্য' : 'Today’s learning goal',
                            style: const TextStyle(fontWeight: FontWeight.w900))),
                          Text('${(todayLearningSeconds ~/ 60)} / $dailyGoalMinutes min',
                            style: const TextStyle(fontWeight: FontWeight.w800)),
                        ]),
                        const SizedBox(height: 10),
                        ClipRRect(borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            minHeight: 11,
                            value: (todayLearningSeconds / (dailyGoalMinutes * 60)).clamp(0.0, 1.0).toDouble(),
                            backgroundColor: Colors.white,
                            color: todayLearningSeconds >= dailyGoalMinutes * 60 ? Colors.green : const Color(0xFFE6A52E),
                          )),
                        const SizedBox(height: 7),
                        Text(todayLearningSeconds >= dailyGoalMinutes * 60
                          ? (bn ? 'দারুণ! আজকের লক্ষ্য পূরণ হয়েছে।' : 'Great! Today’s goal is complete.')
                          : (bn ? 'প্রতিদিন $dailyGoalMinutes মিনিট শেখার চেষ্টা করো।' : 'Try to learn for $dailyGoalMinutes minutes every day.'),
                          style: const TextStyle(fontSize: 12)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(elevation: 0, child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(children: [
                      const Icon(Icons.stars_rounded, color: Color(0xFFE6A52E), size: 30),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(bn ? 'তোমার অর্জন' : 'Your achievements',
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                        Text('${earnedRewards.fold<int>(0, (sum, item) {
                          final reward = item['rewards'];
                          return sum + (reward is Map ? ((reward['points'] as num?)?.toInt() ?? 0) : 0);
                        })} ${bn ? 'স্টার পয়েন্ট' : 'star points'}',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
                      ])),
                      Text(earnedRewards.length.toString(), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                    ]),
                  )),
                  if (earnedRewards.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SizedBox(height: 90, child: ListView(scrollDirection: Axis.horizontal, children:
                      earnedRewards.map((item) {
                        final reward = item['rewards'] is Map ? Map<String, dynamic>.from(item['rewards']) : <String, dynamic>{};
                        return Container(width: 112, margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: const Color(0xFFECEBFA), borderRadius: BorderRadius.circular(14)),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            const Icon(Icons.workspace_premium_rounded, color: Color(0xFF635BDA), size: 24),
                            const SizedBox(height: 4),
                            Text((bn ? reward['title_bn'] : reward['title_en'])?.toString() ?? '',
                              textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                          ]),
                        );
                      }).toList(),
                    )),
                  ],
                  const SizedBox(height: 22),
                  Text(bn ? 'আজ কী শিখবে?' : 'What will you learn today?',
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  if (skills.isEmpty)
                    Padding(padding: const EdgeInsets.all(20), child: Text(bn ? 'এই স্তরে এখনো কোনো বিষয় যুক্ত হয়নি।' : 'No subjects have been added to this level yet.', textAlign: TextAlign.center)),
                  ..._groupSkills(skills).map((group) {
                    final subject = group['subject'] as Map<String, dynamic>;
                    final subjectSkills = group['skills'] as List<Map<String, dynamic>>;
                    final title = bn ? subject['title_bn'] : subject['title_en'];
                    final preview = subjectSkills.take(2).map((s) => bn ? s['title_bn'] : s['title_en']).join(' • ');
                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(radius: 25, backgroundColor: const Color(0xFFECEBFA),
                          child: Icon(subjectIcon(subject['code']?.toString()), color: const Color(0xFF635BDA))),
                        title: Text(title?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(subjectSkills.length.toString() + (bn ? ' টি শেখার দক্ষতা\n' : ' learning skills\n') + preview,
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                        isThreeLine: true,
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () async {
                          await Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => SubjectSkillScreen(subject: subject, skills: subjectSkills, isBangla: bn, childId: widget.child['id'].toString())));
                          if (mounted) loadCurriculum();
                        },
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                  Text(bn
                    ? 'তোমার বয়স অনুযায়ী বিষয়গুলো সাজানো হয়েছে। প্রতিটি দক্ষতায় Beginner, Intermediate ও Advanced ধাপ থাকবে।'
                    : 'Subjects are selected for your age. Each skill has Beginner, Intermediate and Advanced steps.',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ],
              )),
      ),
    );
  }

  List<Map<String, dynamic>> _groupSkills(List<Map<String, dynamic>> rows) {
    final groups = <String, Map<String, dynamic>>{};
    for (final row in rows) {
      final subject = Map<String, dynamic>.from(row['subjects'] as Map);
      final id = subject['id'].toString();
      groups.putIfAbsent(id, () => {'subject': subject, 'skills': <Map<String, dynamic>>[]});
      (groups[id]!['skills'] as List<Map<String, dynamic>>).add(row);
    }
    final result = groups.values.toList();
    result.sort((a, b) => ((a['subject'] as Map)['sort_order'] as num)
      .compareTo(((b['subject'] as Map)['sort_order'] as num)));
    return result;
  }
}

class SubjectSkillScreen extends StatelessWidget {
  const SubjectSkillScreen({super.key, required this.subject, required this.skills, required this.isBangla, required this.childId});
  final Map<String, dynamic> subject;
  final List<Map<String, dynamic>> skills;
  final bool isBangla;
  final String childId;

  @override
  Widget build(BuildContext context) {
    final title = isBangla ? subject['title_bn'] : subject['title_en'];
    return Scaffold(
      appBar: AppBar(title: Text(title?.toString() ?? 'Subject')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(isBangla ? 'এই বিষয়ের শেখার দক্ষতা' : 'Skills in this subject',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        ...skills.map((skill) {
          final skillTitle = isBangla ? skill['title_bn'] : skill['title_en'];
          final objective = isBangla ? skill['learning_objective_bn'] : skill['learning_objective_en'];
          return Card(elevation: 3, shadowColor: const Color(0x33635BDA), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)), child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.lightbulb_outline_rounded)),
            title: Text(skillTitle?.toString() ?? ''),
            subtitle: Text(objective?.toString() ?? ''),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => SkillLevelScreen(skill: skill, isBangla: isBangla, childId: childId))),
          ));
        }),
      ]),
    );
  }
}

class SkillLevelScreen extends StatefulWidget {
  const SkillLevelScreen({super.key, required this.skill, required this.isBangla, required this.childId});
  final Map<String, dynamic> skill;
  final bool isBangla;
  final String childId;
  @override
  State<SkillLevelScreen> createState() => _SkillLevelScreenState();
}

class _SkillLevelScreenState extends State<SkillLevelScreen> {
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> steps = [];

  @override
  void initState() { super.initState(); loadSteps(); }

  Future<void> loadSteps() async {
    try {
      final rows = await supabase.from('skill_level_steps')
        .select('id, level_code, title_bn, title_en, success_criteria_bn, success_criteria_en, sort_order')
        .eq('skill_id', widget.skill['id']).order('sort_order');
      if (!mounted) return;
      setState(() { steps = List<Map<String, dynamic>>.from(rows); loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { error = widget.isBangla ? 'শেখার ধাপ লোড করা যায়নি।' : 'Could not load learning steps.'; loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bn = widget.isBangla;
    final title = bn ? widget.skill['title_bn'] : widget.skill['title_en'];
    return Scaffold(
      appBar: AppBar(title: Text(title?.toString() ?? 'Learning skill')),
      body: SafeArea(child: loading
        ? const Center(child: CircularProgressIndicator())
        : error != null
          ? Center(child: Text(error!))
          : ListView(padding: const EdgeInsets.all(20), children: [
              Text(bn ? 'তোমার শেখার ৩টি ধাপ' : 'Your 3 learning stages',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              ...steps.map((step) {
                final level = step['level_code'].toString();
                final icon = level == 'BEGINNER' ? Icons.looks_one_rounded
                  : level == 'INTERMEDIATE' ? Icons.looks_two_rounded : Icons.looks_3_rounded;
                return Card(elevation: 2, shadowColor: const Color(0x22635BDA), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: ListTile(
                  leading: CircleAvatar(child: Icon(icon)),
                  title: Text((bn ? step['title_bn'] : step['title_en']).toString()),
                  subtitle: Text((bn ? step['success_criteria_bn'] : step['success_criteria_en']).toString()),
                ));
              }),
              const SizedBox(height: 18),
              ThreeDLearningButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => InteractiveLessonScreen(skill: widget.skill, isBangla: bn, childId: widget.childId))),
                icon: Icons.play_circle_fill_rounded,
                label: bn ? 'এই দক্ষতার পাঠ শুরু করো' : 'Start this skill lesson',
                backgroundColor: const Color(0xFF239B72),
              ),
              const SizedBox(height: 12),
              Text(bn
                ? 'পাঠটি তোমার বয়স ও বিষয়ের সঙ্গে মিলিয়ে দেখানো হবে।'
                : 'The lesson is selected for your age and subject.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ])),
    );
  }
}


class ParentPinScreen extends StatefulWidget {
  const ParentPinScreen({super.key, this.isBangla = true});
  final bool isBangla;
  @override
  State<ParentPinScreen> createState() => _ParentPinScreenState();
}

class _ParentPinScreenState extends State<ParentPinScreen> {
  bool get bn => widget.isBangla;
  String copy(String bangla, String english) => bn ? bangla : english;
  String copy(String bangla, String english) => bn ? bangla : english;
  final pinController = TextEditingController();
  final confirmController = TextEditingController();
  final currentController = TextEditingController();
  final newController = TextEditingController();
  bool loading = true;
  bool busy = false;
  bool pinExists = false;
  bool unlocked = false;
  bool changing = false;
  String? errorText;

  @override
  void initState() { super.initState(); checkPinStatus(); }

  @override
  void dispose() {
    pinController.dispose();
    confirmController.dispose();
    currentController.dispose();
    newController.dispose();
    super.dispose();
  }

  Future<void> checkPinStatus() async {
    try {
      final result = await supabase.rpc('has_parent_pin');
      if (mounted) setState(() { pinExists = result == true; loading = false; });
    } catch (_) {
      if (mounted) setState(() { loading = false; errorText = copy('PIN status যাচাই করা যায়নি।', 'Could not check PIN status.'); });
    }
  }

  void showError(String message) {
    if (mounted) setState(() => errorText = message);
  }

  Future<void> createPin() async {
    final pin = pinController.text;
    if ((pin.length != 6 || int.tryParse(pin) == null)) { showError(copy('৬ সংখ্যার PIN লিখুন।', 'Enter a 6-digit PIN.')); return; }
    if (pin != confirmController.text) { showError(copy('দুইটি PIN মিলছে না।', 'The PIN entries do not match.')); return; }
    setState(() { busy = true; errorText = null; });
    try {
      await supabase.rpc('set_parent_pin', params: {'p_new_pin': pin});
      await unlockWith(pin);
      if (mounted) setState(() => pinExists = true);
    } catch (e) {
      showError(copy('PIN তৈরি করা যায়নি। আগে PIN তৈরি থাকলে বর্তমান PIN দিয়ে আনলক করুন।', 'Could not create the PIN. If one already exists, unlock with your current PIN.'));
    } finally { if (mounted) setState(() => busy = false); }
  }

  Future<void> unlockWith(String pin) async {
    final token = await supabase.rpc('verify_parent_pin_session', params: {'p_pin': pin});
    if (token is! String || token.isEmpty) {
      showError(copy('PIN সঠিক নয় অথবা সাময়িকভাবে লক হয়েছে। আবার চেষ্টা করুন।', 'Incorrect PIN or temporarily locked. Please try again.'));
      return;
    }
    parentPinSessionToken = token;
    parentPinSessionExpiresAt = DateTime.now().add(const Duration(minutes: 10));
    if (mounted) setState(() { unlocked = true; changing = false; errorText = null; });
  }

  Future<void> verifyPin() async {
    final pin = pinController.text;
    if ((pin.length != 6 || int.tryParse(pin) == null)) { showError('৬ সংখ্যার PIN লিখুন।'); return; }
    setState(() { busy = true; errorText = null; });
    try { await unlockWith(pin); }
    catch (_) { showError(copy('PIN যাচাই করা যায়নি। আবার চেষ্টা করুন।', 'Could not verify the PIN. Please try again.')); }
    finally { if (mounted) setState(() => busy = false); }
  }

  Future<void> changePin() async {
    final current = currentController.text;
    final next = newController.text;
    if ((current.length != 6 || int.tryParse(current) == null) || (next.length != 6 || int.tryParse(next) == null)) {
      showError(copy('বর্তমান ও নতুন PIN—দুটিই ৬ সংখ্যার হতে হবে।', 'Both current and new PINs must be 6 digits.')); return;
    }
    if (next != confirmController.text) { showError(copy('নতুন PIN ও নিশ্চিতকরণ PIN মিলছে না।', 'The new PIN and confirmation do not match.')); return; }
    setState(() { busy = true; errorText = null; });
    try {
      final ok = await supabase.rpc('change_parent_pin', params: {'p_current_pin': current, 'p_new_pin': next});
      if (ok != true) { showError(copy('বর্তমান PIN সঠিক নয় অথবা PIN পরিবর্তন করা যায়নি।', 'Current PIN is incorrect or could not be changed.')); return; }
      parentPinSessionToken = null;
      parentPinSessionExpiresAt = null;
      await unlockWith(next);
      if (mounted) {
        currentController.clear(); newController.clear(); confirmController.clear();
      }
    } catch (_) { showError(copy('PIN পরিবর্তন করা যায়নি। আবার চেষ্টা করুন।', 'Could not change the PIN. Please try again.')); }
    finally { if (mounted) setState(() => busy = false); }
  }

  Widget pinField(TextEditingController controller, String label) => TextField(
    controller: controller, keyboardType: TextInputType.number, maxLength: 6,
    obscureText: true, decoration: InputDecoration(labelText: label, prefixIcon: const Icon(Icons.password_rounded)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(copy('অভিভাবক নিরাপত্তা PIN', 'Parent Security PIN'))),
      body: SafeArea(child: loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(padding: const EdgeInsets.all(22), children: [
          const Icon(Icons.lock_outline_rounded, size: 64, color: Color(0xFF635BDA)),
          const SizedBox(height: 14),
          Text(unlocked ? copy('অভিভাবক নিরাপত্তা', 'Parent Security') : (pinExists ? copy('অভিভাবক PIN দিয়ে আনলক করুন', 'Unlock with Parent PIN') : copy('৬ সংখ্যার Parent PIN তৈরি করুন', 'Create a 6-digit Parent PIN')),
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(unlocked
            ? copy('এই ডিভাইসের বর্তমান অ্যাপ সেশনে PIN যাচাই হয়েছে। সার্ভার-সাইড PIN session ১০ মিনিটে শেষ হবে।', 'The PIN is verified for this app session on this device. The server-side PIN session expires in 10 minutes.')
            : copy('Parent Settings, account ও payment-এর মতো অভিভাবক-নিয়ন্ত্রিত অংশের জন্য PIN ব্যবহার করুন।', 'Use a PIN to protect parent-controlled areas such as settings, account and payments.'),
            textAlign: TextAlign.center),
          const SizedBox(height: 22),
          if (!unlocked && !pinExists) ...[
            pinField(pinController, copy('নতুন ৬ সংখ্যার PIN', 'New 6-digit PIN')),
            pinField(confirmController, copy('PIN আবার লিখুন', 'Confirm PIN')),
            FilledButton(onPressed: busy ? null : createPin, child: Text(busy ? copy('অপেক্ষা করুন…', 'Please wait…') : copy('PIN তৈরি করুন', 'Create PIN'))),
          ] else if (!unlocked) ...[
            pinField(pinController, copy('৬ সংখ্যার Parent PIN', '6-digit Parent PIN')),
            FilledButton(onPressed: busy ? null : verifyPin, child: Text(busy ? copy('যাচাই হচ্ছে…', 'Verifying…') : copy('আনলক করুন', 'Unlock'))),
          ] else if (changing) ...[
            pinField(currentController, copy('বর্তমান PIN', 'Current PIN')),
            pinField(newController, copy('নতুন ৬ সংখ্যার PIN', 'New 6-digit PIN')),
            pinField(confirmController, copy('নতুন PIN নিশ্চিত করুন', 'Confirm new PIN')),
            FilledButton(onPressed: busy ? null : changePin, child: Text(busy ? copy('সংরক্ষণ হচ্ছে…', 'Saving…') : copy('PIN পরিবর্তন করুন', 'Change PIN'))),
            TextButton(onPressed: () => setState(() { changing = false; errorText = null; }), child: Text(copy('ফিরে যান', 'Back'))),
          ] else ...[
            Card(elevation: 0, child: ListTile(
              leading: const Icon(Icons.verified_user_rounded, color: Colors.green),
              title: Text(copy('PIN যাচাই সফল', 'PIN verified')),
              subtitle: Text(copy('Session token শুধু অ্যাপের মেমোরিতে রাখা হয়েছে।', 'The session token is stored in app memory only.')),
            )),
            OutlinedButton.icon(onPressed: () => setState(() { changing = true; confirmController.clear(); }),
              icon: const Icon(Icons.password_rounded), label: Text(copy('PIN পরিবর্তন করুন', 'Change PIN'))),
            Text(copy('নোট: এখনো Parent Settings বা Payment-এর কোনো সংবেদনশীল backend action এই token দিয়ে চালু করা হয়নি। সেগুলো যুক্ত করার সময় server-এ token যাচাই বাধ্যতামূলক হবে।', 'Note: This token does not yet enable sensitive Parent Settings or Payment backend actions. Server-side token verification will be required when those features are added.'),
              style: const TextStyle(fontSize: 12, height: 1.5)),
          ],
          if (errorText != null) Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(errorText!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ])),
    );
  }
}
