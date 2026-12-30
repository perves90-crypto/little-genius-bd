import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InteractiveLessonScreen extends StatefulWidget {
  const InteractiveLessonScreen({super.key, required this.skill, required this.isBangla});
  final Map<String, dynamic> skill;
  final bool isBangla;

  @override
  State<InteractiveLessonScreen> createState() => _InteractiveLessonScreenState();
}

class _InteractiveLessonScreenState extends State<InteractiveLessonScreen> {
  final client = Supabase.instance.client;
  bool loading = true;
  String? error;
  String? lessonTitle;
  Map<String, dynamic> body = {};
  int stepIndex = 0;

  bool get bn => widget.isBangla;

  @override
  void initState() {
    super.initState();
    loadLesson();
  }

  Future<void> loadLesson() async {
    try {
      final course = await client.from('courses')
          .select('id')
          .eq('subject_id', widget.skill['subject_id'])
          .eq('age_level_id', widget.skill['age_level_id'])
          .eq('status', 'published')
          .eq('access_tier', 'free')
          .order('sort_order')
          .limit(1)
          .maybeSingle();
      if (course == null) throw Exception(bn ? 'এই দক্ষতার পাঠ এখনো তৈরি হয়নি।' : 'No lesson is available for this skill yet.');

      final lesson = await client.from('lessons')
          .select('id, title_bn, title_en')
          .eq('course_id', course['id'])
          .eq('status', 'published')
          .eq('access_tier', 'free')
          .order('sort_order')
          .limit(1)
          .maybeSingle();
      if (lesson == null) throw Exception(bn ? 'প্রকাশিত পাঠ পাওয়া যায়নি।' : 'No published lesson was found.');

      final contents = await client.from('lesson_contents')
          .select('language, body')
          .eq('lesson_id', lesson['id'])
          .eq('is_active', true);
      if ((contents as List).isEmpty) throw Exception(bn ? 'পাঠের কনটেন্ট পাওয়া যায়নি।' : 'Lesson content was not found.');

      Map<String, dynamic>? selected;
      for (final row in contents) {
        if (row['language'] == (bn ? 'bn' : 'en')) {
          selected = Map<String, dynamic>.from(row['body'] as Map);
          break;
        }
      }
      selected ??= Map<String, dynamic>.from(contents.first['body'] as Map);
      if (!mounted) return;
      setState(() {
        lessonTitle = (bn ? lesson['title_bn'] : lesson['title_en']).toString();
        body = selected!;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = List<Map<String, dynamic>>.from(body['steps'] as List? ?? const []);
    final current = steps.isEmpty ? <String, dynamic>{} : steps[stepIndex];
    final title = current['title']?.toString() ?? '';
    final subtitle = current['subtitle']?.toString() ?? '';
    final instruction = current['instruction']?.toString() ?? '';
    final emoji = current['emoji']?.toString() ?? '⭐';

    return Scaffold(
      appBar: AppBar(title: Text(lessonTitle ?? (bn ? 'শেখার পাঠ' : 'Learning lesson'))),
      body: SafeArea(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? Center(child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.menu_book_rounded, size: 48),
                      const SizedBox(height: 12),
                      Text(error!, textAlign: TextAlign.center),
                      const SizedBox(height: 14),
                      FilledButton.icon(onPressed: loadLesson, icon: const Icon(Icons.refresh), label: Text(bn ? 'আবার চেষ্টা করুন' : 'Try again')),
                    ]),
                  ))
                : steps.isEmpty
                    ? Center(child: Text(bn ? 'এই পাঠে এখনো কোনো ধাপ নেই।' : 'This lesson has no steps yet.'))
                    : ListView(
                        padding: const EdgeInsets.all(22),
                        children: [
                          Text(body['intro']?.toString() ?? '', textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 18),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(value: (stepIndex + 1) / steps.length, minHeight: 9),
                          ),
                          const SizedBox(height: 10),
                          Text(bn ? 'ধাপ ${stepIndex + 1} / ${steps.length}' : 'Step ${stepIndex + 1} of ${steps.length}',
                              textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                          const SizedBox(height: 20),
                          Card(
                            elevation: 0,
                            color: const Color(0xFFECEBFA),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                              child: Column(children: [
                                Text(emoji, style: const TextStyle(fontSize: 72)),
                                const SizedBox(height: 14),
                                Text(title, textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: Color(0xFF5148C8))),
                                const SizedBox(height: 8),
                                Text(subtitle, textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 14),
                                Text(instruction, textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 16, height: 1.5)),
                              ]),
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (stepIndex < steps.length - 1)
                            FilledButton.icon(
                              onPressed: () => setState(() => stepIndex++),
                              icon: const Icon(Icons.arrow_forward_rounded),
                              label: Text(bn ? 'পরের ধাপ' : 'Next step'),
                              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                            )
                          else ...[
                            Card(
                              elevation: 0,
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(children: [
                                  const Text('🎉', style: TextStyle(fontSize: 48)),
                                  Text(body['completion']?.toString() ?? (bn ? 'দারুণ কাজ!' : 'Well done!'),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                                ]),
                              ),
                            ),
                            FilledButton.icon(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.check_circle_outline_rounded),
                              label: Text(bn ? 'শেষ করুন' : 'Finish lesson'),
                              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                            ),
                          ],
                        ],
                      ),
      ),
    );
  }
}
