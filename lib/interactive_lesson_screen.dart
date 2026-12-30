import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'widgets/three_d_learning_button.dart';

class InteractiveLessonScreen extends StatefulWidget {
  const InteractiveLessonScreen({super.key, required this.skill, required this.isBangla, required this.childId});
  final Map<String, dynamic> skill;
  final bool isBangla;
  final String childId;

  @override
  State<InteractiveLessonScreen> createState() => _InteractiveLessonScreenState();
}

class _InteractiveLessonScreenState extends State<InteractiveLessonScreen> {
  final client = Supabase.instance.client;
  bool loading = true;
  bool quizLoading = false;
  bool submitting = false;
  String? error;
  String? lessonTitle;
  String? lessonId;
  Map<String, dynamic> body = {};
  List<Map<String, dynamic>> questions = [];
  final Map<String, String> answers = {};
  Map<String, dynamic>? quizResult;
  int stepIndex = 0;
  DateTime? startedAt;

  bool get bn => widget.isBangla;
  String localized(dynamic value) {
    if (value is Map) return (value[bn ? 'bn' : 'en'] ?? value['en'] ?? '').toString();
    return value?.toString() ?? '';
  }

  @override
  void initState() {
    super.initState();
    loadLesson();
  }

  Future<void> loadLesson() async {
    setState(() { loading = true; error = null; });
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

      final quizRows = await client.from('questions')
          .select('id, prompt, options, explanation, question_type, sort_order')
          .eq('lesson_id', lesson['id'])
          .eq('is_active', true)
          .order('sort_order');

      if (!mounted) return;
      setState(() {
        lessonId = lesson['id'].toString();
        lessonTitle = (bn ? lesson['title_bn'] : lesson['title_en']).toString();
        body = selected!;
        questions = List<Map<String, dynamic>>.from(quizRows);
        startedAt = DateTime.now();
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = bn ? 'পাঠটি লোড করা যায়নি। আবার চেষ্টা করো।' : 'Could not load this lesson. Please try again.';
        loading = false;
      });
    }
  }

  Future<void> submitQuiz() async {
    if (submitting || lessonId == null || questions.isEmpty) return;
    if (answers.length != questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(bn ? 'সব প্রশ্নের উত্তর নির্বাচন করো।' : 'Please answer every question.'),
      ));
      return;
    }
    setState(() => submitting = true);
    try {
      final seconds = DateTime.now().difference(startedAt ?? DateTime.now()).inSeconds;
      final result = await client.rpc('submit_lesson_quiz', params: {
        'p_child_id': widget.childId,
        'p_lesson_id': lessonId,
        'p_answers': answers,
        'p_time_spent_seconds': seconds,
      });
      if (!mounted) return;
      setState(() => quizResult = Map<String, dynamic>.from(result as Map));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(bn ? 'কুইজ জমা হয়নি। সংযোগ পরীক্ষা করে আবার চেষ্টা করো।' : 'Quiz could not be submitted. Check your connection and try again.'),
      ));
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  Widget buildQuiz() {
    if (questions.isEmpty) {
      return Card(elevation: 0, child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(bn ? 'এই পাঠের কুইজ এখনো প্রস্তুত নয়।' : 'The quiz for this lesson is not available yet.'),
      ));
    }

    if (quizResult != null) {
      final score = quizResult!['score'] ?? 0;
      final maxScore = quizResult!['max_score'] ?? 0;
      final feedback = List<Map<String, dynamic>>.from(quizResult!['feedback'] as List? ?? const []);
      return Card(elevation: 0, child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('🏆', textAlign: TextAlign.center, style: TextStyle(fontSize: 48)),
          Text(bn ? 'তোমার ফলাফল' : 'Your result',
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text('$score / $maxScore',
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Color(0xFF5148C8))),
          const SizedBox(height: 14),
          ...feedback.map((item) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(item['is_correct'] == true ? Icons.check_circle_rounded : Icons.info_outline_rounded,
              color: item['is_correct'] == true ? Colors.green : Colors.orange),
            title: Text(localized(item['prompt'])),
            subtitle: Text(localized(item['explanation'])),
          )),
          const SizedBox(height: 10),
          ThreeDLearningButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icons.check_circle_outline_rounded,
            label: bn ? 'শেষ করো' : 'Finish',
            backgroundColor: const Color(0xFF239B72),
          ),
        ]),
      ));
    }

    return Card(elevation: 0, child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(bn ? 'এবার ছোট্ট কুইজ!' : 'Quick quiz time!',
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        ...questions.map((question) {
          final id = question['id'].toString();
          final options = List<Map<String, dynamic>>.from(question['options'] as List? ?? const []);
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(localized(question['prompt']), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            ...options.map((option) {
              final optionId = option['id'].toString();
              final selected = answers[id] == optionId;
              return Card(
                elevation: selected ? 4 : 2,
                shadowColor: const Color(0x33635BDA),
                margin: const EdgeInsets.symmetric(vertical: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(color: selected ? const Color(0xFF635BDA) : const Color(0xFFE5E4F2), width: selected ? 2 : 1),
                ),
                child: RadioListTile<String>(
                  value: optionId,
                  groupValue: answers[id],
                  onChanged: (value) => setState(() { if (value != null) answers[id] = value; }),
                  title: Text(localized(option), style: const TextStyle(fontWeight: FontWeight.w700)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                  dense: false,
                  activeColor: const Color(0xFF635BDA),
                ),
              );
            }),
            const Divider(height: 20),
          ]);
        }),
        ThreeDLearningButton(
          onPressed: submitting ? null : submitQuiz,
          icon: Icons.send_rounded,
          loading: submitting,
          label: submitting ? (bn ? 'জমা হচ্ছে…' : 'Submitting…') : (bn ? 'উত্তর জমা দাও' : 'Submit answers'),
          backgroundColor: const Color(0xFF239B72),
        ),
      ]),
    ));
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
                            ThreeDLearningButton(
                              onPressed: () => setState(() => stepIndex++),
                              icon: Icons.arrow_forward_rounded,
                              label: bn ? 'পরের ধাপ' : 'Next step',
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
                            buildQuiz(),
                          ],
                        ],
                      ),
      ),
    );
  }
}
