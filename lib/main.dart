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
  'apple': Icons.apple_rounded, 'bear': Icons.pets_rounded,
  'cat': Icons.catching_pokemon_rounded, 'dog': Icons.cruelty_free_rounded,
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
  List<Map<String, dynamic>> children = [];
  @override
  void initState() { super.initState(); loadChildren(); }
  void notice(String value, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null));
  }
  Future<void> loadChildren() async {
    setState(() => loading = true);
    try {
      final rows = await supabase.from('child_profiles')
        .select('id, display_name, birth_date, age_years, avatar_key, preferred_language')
        .eq('is_active', true).order('created_at');
      if (mounted) setState(() => children = List<Map<String, dynamic>>.from(rows));
    } on PostgrestException catch (e) { notice(e.message, error: true); }
    catch (_) { notice('শিশুর প্রোফাইল লোড করা যায়নি।', error: true); }
    finally { if (mounted) setState(() => loading = false); }
  }
  Future<void> addChild() async {
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ChildProfileCreateScreen()));
    if (done == true) loadChildren();
  }
  Future<void> signOut() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ParentAuthScreen()), (_) => false);
  }
  @override
  Widget build(BuildContext context) {
    final email = supabase.auth.currentUser?.email ?? 'Parent';
    return Scaffold(appBar: AppBar(title: const Text('Little Genius BD'),
      actions: [IconButton(onPressed: signOut, icon: const Icon(Icons.logout_rounded))]),
      body: SafeArea(child: loading ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(onRefresh: loadChildren, child: ListView(padding: const EdgeInsets.all(20),
          children: [
            const Icon(Icons.family_restroom_rounded, size: 58, color: Color(0xFF635BDA)),
            const SizedBox(height: 12),
            const Text('অভিভাবক ড্যাশবোর্ড', textAlign: TextAlign.center,
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text(email, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Text('শিশুর প্রোফাইল (' + children.length.toString() + ')',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            if (children.isEmpty) const Padding(padding: EdgeInsets.all(22),
              child: Column(children: [
                Icon(Icons.child_care_rounded, size: 48, color: Color(0xFF8B83E8)),
                SizedBox(height: 10),
                Text('এখনো কোনো শিশুর প্রোফাইল তৈরি হয়নি', textAlign: TextAlign.center),
              ])),
            ...children.map((child) => Card(elevation: 0, child: ListTile(
              leading: CircleAvatar(backgroundColor: const Color(0xFFECEBFA),
                child: Icon(childAvatars[child['avatar_key']] ?? Icons.face_rounded,
                  color: const Color(0xFF635BDA))),
              title: Text(child['display_name'] as String),
              subtitle: Text((child['age_years'] ?? '—').toString() + ' বছর'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ChildLearningHomeScreen(child: child)))))),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: addChild, icon: const Icon(Icons.add_rounded),
              label: const Text('নতুন শিশুর প্রোফাইল তৈরি করুন'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54))),
          ]))),
    );
  }
}

class ChildProfileCreateScreen extends StatefulWidget {
  const ChildProfileCreateScreen({super.key});
  @override
  State<ChildProfileCreateScreen> createState() => _ChildProfileCreateScreenState();
}
class _ChildProfileCreateScreenState extends State<ChildProfileCreateScreen> {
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
      helpText: 'শিশুর জন্মতারিখ নির্বাচন করুন');
    if (picked != null) setState(() => birthDate = picked);
  }
  Future<void> save() async {
    final name = nameController.text.trim();
    if (name.isEmpty || name.length > 60 || birthDate == null ||
        ageOn(birthDate!) < 2 || ageOn(birthDate!) > 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('নাম দিন এবং শিশুর বয়স ২ থেকে ১০ বছরের মধ্যে নির্বাচন করুন।')));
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
        content: Text(e.message), backgroundColor: Theme.of(context).colorScheme.error));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('প্রোফাইল তৈরি করা যায়নি। আবার চেষ্টা করুন।')));
    } finally { if (mounted) setState(() => saving = false); }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('শিশুর প্রোফাইল তৈরি করুন')),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('শিশুর তথ্য দিন', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        TextField(controller: nameController, maxLength: 60,
          decoration: const InputDecoration(labelText: 'শিশুর নাম', hintText: 'যেমন: আয়ান',
            prefixIcon: Icon(Icons.person_outline_rounded))),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: chooseDate, icon: const Icon(Icons.calendar_month_rounded),
          label: Text(birthDate == null ? 'জন্মতারিখ নির্বাচন করুন' :
            birthDate!.day.toString() + '/' + birthDate!.month.toString() + '/' +
            birthDate!.year.toString() + ' • বয়স ' + ageOn(birthDate!).toString() + ' বছর')),
        const SizedBox(height: 20),
        const Text('Avatar নির্বাচন করুন', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, children: childAvatars.entries.map((entry) {
          final selected = avatar == entry.key;
          return InkWell(onTap: () => setState(() => avatar = entry.key),
            child: Container(width: 56, height: 56,
              decoration: BoxDecoration(color: selected ? const Color(0xFFE2DFFF) : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: selected ? const Color(0xFF635BDA) : const Color(0xFFE5E4F2),
                  width: selected ? 2 : 1)),
              child: Icon(entry.value, color: const Color(0xFF635BDA))));
        }).toList()),
        const SizedBox(height: 20),
        const Text('শেখার ভাষা', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        SegmentedButton<String>(segments: const [
          ButtonSegment(value: 'bn', label: Text('বাংলা')),
          ButtonSegment(value: 'en', label: Text('English'))],
          selected: {language}, showSelectedIcon: false,
          onSelectionChanged: (v) => setState(() => language = v.first)),
        const SizedBox(height: 26),
        FilledButton(onPressed: saving ? null : save,
          child: saving ? const CircularProgressIndicator() : const Text('প্রোফাইল সংরক্ষণ করুন'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54))),
      ])));
  }
}

class ChildLearningHomeScreen extends StatelessWidget {
  const ChildLearningHomeScreen({super.key, required this.child});
  final Map<String, dynamic> child;
  @override
  Widget build(BuildContext context) {
    final name = child['display_name'] as String? ?? 'বন্ধু';
    return Scaffold(appBar: AppBar(title: const Text('Little Genius BD')),
      body: ListView(padding: const EdgeInsets.all(22), children: [
        CircleAvatar(radius: 42, backgroundColor: const Color(0xFFECEBFA),
          child: Icon(childAvatars[child['avatar_key']] ?? Icons.face_rounded,
            size: 46, color: const Color(0xFF635BDA))),
        const SizedBox(height: 14),
        Text('হ্যালো, ' + name + '!', textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 24),
        const _LearningTile(icon: Icons.menu_book_rounded, title: 'বাংলা', subtitle: 'অক্ষর ও শব্দ শিখি'),
        const _LearningTile(icon: Icons.translate_rounded, title: 'English', subtitle: 'Letters and words'),
        const _LearningTile(icon: Icons.calculate_rounded, title: 'গণিত', subtitle: 'সংখ্যা ও হিসাব'),
        const _LearningTile(icon: Icons.extension_rounded, title: 'শিক্ষামূলক গেম', subtitle: 'খেলতে খেলতে শিখি'),
        const SizedBox(height: 14),
        const Text('শেখার বিষয়গুলো পরবর্তী ধাপে যুক্ত করা হবে।', textAlign: TextAlign.center),
      ]));
  }
}
class _LearningTile extends StatelessWidget {
  const _LearningTile({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Card(elevation: 0,
    child: ListTile(leading: CircleAvatar(child: Icon(icon)),
      title: Text(title), subtitle: Text(subtitle)));
}
