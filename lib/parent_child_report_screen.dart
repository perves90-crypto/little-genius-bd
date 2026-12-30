import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ParentChildReportScreen extends StatefulWidget {
  const ParentChildReportScreen({super.key, required this.child, this.isBangla = true});
  final bool isBangla;
  final Map<String, dynamic> child;

  @override
  State<ParentChildReportScreen> createState() => _ParentChildReportScreenState();
}

class _ParentChildReportScreenState extends State<ParentChildReportScreen> {
  final client = Supabase.instance.client;
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> progressRows = [];
  List<Map<String, dynamic>> quizRows = [];
  List<Map<String, dynamic>> dailyRows = [];
  List<Map<String, dynamic>> earnedRewardRows = [];

  bool get bn => widget.isBangla;

  String localized(dynamic value, String language) {
    if (value is Map) return (value[language] ?? '').toString();
    return '';
  }

  IconData get avatarIcon {
    switch (widget.child['avatar_key']) {
      case 'apple': return Icons.eco_rounded;
      case 'bear': return Icons.pets_rounded;
      case 'cat': return Icons.pets_rounded;
      case 'dog': return Icons.pets_rounded;
      case 'elephant': return Icons.pets_rounded;
      case 'fox': return Icons.pets_rounded;
      case 'lion': return Icons.pets_rounded;
      case 'monkey': return Icons.pets_rounded;
      case 'panda': return Icons.pets_rounded;
      case 'rabbit': return Icons.pets_rounded;
      case 'tiger': return Icons.pets_rounded;
      case 'turtle': return Icons.pets_rounded;
      default: return Icons.face_rounded;
    }
  }

  @override
  void initState() {
    super.initState();
    loadReport();
  }

  Future<void> loadReport() async {
    setState(() { loading = true; error = null; });
    try {
      final progress = await client.from('learning_progress')
        .select('status, progress_percent, time_spent_seconds, completed_at, lessons(title_bn, title_en, courses(subjects(title_bn, title_en)))')
        .eq('child_id', widget.child['id'])
        .order('updated_at', ascending: false);
      final quizzes = await client.from('quiz_attempts')
        .select('score, max_score, completed_at, lessons(title_bn, title_en, courses(subjects(title_bn, title_en)))')
        .eq('child_id', widget.child['id'])
        .order('completed_at', ascending: false)
        .limit(30);
      final since = DateTime.now().subtract(const Duration(days: 30));
      final sinceText = '${since.year.toString().padLeft(4, '0')}-${since.month.toString().padLeft(2, '0')}-${since.day.toString().padLeft(2, '0')}';
      final activities = await client.from('daily_learning_activity')
        .select('activity_date, time_spent_seconds, completed_lessons')
        .eq('child_id', widget.child['id'])
        .gte('activity_date', sinceText)
        .order('activity_date', ascending: false);
      final rewards = await client.from('child_rewards')
        .select('awarded_at, rewards(points, title_bn, title_en)')
        .eq('child_id', widget.child['id'])
        .order('awarded_at', ascending: false);
      if (!mounted) return;
      setState(() {
        progressRows = List<Map<String, dynamic>>.from(progress);
        quizRows = List<Map<String, dynamic>>.from(quizzes);
        dailyRows = List<Map<String, dynamic>>.from(activities);
        earnedRewardRows = List<Map<String, dynamic>>.from(rewards);
        loading = false;
      });
    } on PostgrestException catch (_) {
      if (mounted) setState(() { error = bn ? 'শেখার রিপোর্ট লোড করা যায়নি। আবার চেষ্টা করুন।' : 'Could not load the learning report. Please try again.'; loading = false; });
    } catch (_) {
      if (mounted) setState(() { error = bn ? 'শেখার রিপোর্ট লোড করা যায়নি।' : 'Could not load the learning report.'; loading = false; });
    }
  }

  Map<String, dynamic> getLesson(Map<String, dynamic> row) =>
      row['lessons'] is Map ? Map<String, dynamic>.from(row['lessons'] as Map) : {};
  Map<String, dynamic> getCourse(Map<String, dynamic> row) {
    final lesson = getLesson(row);
    return lesson['courses'] is Map ? Map<String, dynamic>.from(lesson['courses'] as Map) : {};
  }
  Map<String, dynamic> getSubject(Map<String, dynamic> row) {
    final course = getCourse(row);
    return course['subjects'] is Map ? Map<String, dynamic>.from(course['subjects'] as Map) : {};
  }
  String lessonName(Map<String, dynamic> row) {
    final lesson = getLesson(row);
    return (lesson[bn ? 'title_bn' : 'title_en'] ?? (bn ? 'শেখার পাঠ' : 'Learning lesson')).toString();
  }
  String subjectName(Map<String, dynamic> row) {
    final subject = getSubject(row);
    return (subject[bn ? 'title_bn' : 'title_en'] ?? '').toString();
  }

  int secondsSince(DateTime start) => dailyRows.where((row) {
    final date = DateTime.tryParse(row['activity_date']?.toString() ?? '');
    return date != null && !date.isBefore(start);
  }).fold<int>(0, (sum, row) => sum + ((row['time_spent_seconds'] as num?)?.toInt() ?? 0));

  int lessonsSince(DateTime start) => dailyRows.where((row) {
    final date = DateTime.tryParse(row['activity_date']?.toString() ?? '');
    return date != null && !date.isBefore(start);
  }).fold<int>(0, (sum, row) => sum + ((row['completed_lessons'] as num?)?.toInt() ?? 0));

  @override
  Widget build(BuildContext context) {
    final completed = progressRows.where((row) => row['status'] == 'completed').length;
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final weekStart = todayStart.subtract(const Duration(days: 6));
    final monthStart = todayStart.subtract(const Duration(days: 29));
    final weeklySeconds = secondsSince(weekStart);
    final monthlySeconds = secondsSince(monthStart);
    final starPoints = earnedRewardRows.fold<int>(0, (sum, item) {
      final reward = item['rewards'];
      return sum + (reward is Map ? ((reward['points'] as num?)?.toInt() ?? 0) : 0);
    });
    final seconds = progressRows.fold<int>(0, (sum, row) =>
      sum + ((row['time_spent_seconds'] as num?)?.toInt() ?? 0));
    final scoreSum = quizRows.fold<double>(0, (sum, row) => sum + ((row['score'] as num?)?.toDouble() ?? 0));
    final maxSum = quizRows.fold<double>(0, (sum, row) => sum + ((row['max_score'] as num?)?.toDouble() ?? 0));
    final scoreRate = maxSum > 0 ? (scoreSum / maxSum * 100).round() : 0;
    final bySubject = <String, int>{};
    for (final row in progressRows.where((r) => r['status'] == 'completed')) {
      final name = subjectName(row);
      if (name.isNotEmpty) bySubject[name] = (bySubject[name] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(title: Text(bn ? 'শেখার রিপোর্ট' : 'Learning report')),
      body: SafeArea(child: loading
        ? const Center(child: CircularProgressIndicator())
        : error != null
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
              mainAxisSize: MainAxisSize.min, children: [
                Text(error!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(onPressed: loadReport, icon: const Icon(Icons.refresh),
                  label: Text(bn ? 'আবার চেষ্টা করুন' : 'Try again')),
              ])))
          : RefreshIndicator(onRefresh: loadReport, child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Row(children: [
                  CircleAvatar(radius: 28, backgroundColor: const Color(0xFFECEBFA),
                    child: Icon(avatarIcon, color: const Color(0xFF635BDA), size: 30)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.child['display_name']?.toString() ?? '',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                    Text(bn ? 'বয়স: ${widget.child['age_years'] ?? '—'} বছর' : 'Age: ${widget.child['age_years'] ?? '—'}'),
                  ])),
                ]),
                const SizedBox(height: 18),
                GridView.count(
                  crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.65,
                  children: [
                    metric(Icons.menu_book_rounded, completed.toString(), bn ? 'সম্পন্ন পাঠ' : 'Lessons completed'),
                    metric(Icons.schedule_rounded, (seconds ~/ 60).toString(), bn ? 'শেখার মিনিট' : 'Learning minutes'),
                    metric(Icons.quiz_rounded, quizRows.length.toString(), bn ? 'কুইজ চেষ্টা' : 'Quiz attempts'),
                    metric(Icons.emoji_events_rounded, maxSum > 0 ? '$scoreRate%' : '—', bn ? 'গড় নম্বর' : 'Score rate'),
                  ],
                ),
                const SizedBox(height: 12),
                Card(elevation: 0, child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(bn ? 'সময়ভিত্তিক শেখার সারাংশ' : 'Learning summary by period',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: _periodStat(bn ? 'আজ' : 'Today', '${secondsSince(todayStart) ~/ 60}m', '${lessonsSince(todayStart)} ${bn ? 'পাঠ' : 'lessons'}')),
                      Expanded(child: _periodStat(bn ? '৭ দিন' : '7 days', '${weeklySeconds ~/ 60}m', '${lessonsSince(weekStart)} ${bn ? 'পাঠ' : 'lessons'}')),
                      Expanded(child: _periodStat(bn ? '৩০ দিন' : '30 days', '${monthlySeconds ~/ 60}m', '${lessonsSince(monthStart)} ${bn ? 'পাঠ' : 'lessons'}')),
                    ]),
                    const Divider(height: 22),
                    Row(children: [
                      const Icon(Icons.stars_rounded, color: Color(0xFFE6A52E)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(bn ? 'মোট অর্জিত Star Points' : 'Total earned Star Points')),
                      Text(starPoints.toString(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                    ]),
                  ]),
                )),
                const SizedBox(height: 20),
                Text(bn ? 'বিষয়ভিত্তিক অগ্রগতি' : 'Progress by subject',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                if (bySubject.isEmpty) Text(bn ? 'এখনো কোনো পাঠ সম্পন্ন হয়নি।' : 'No completed lessons yet.'),
                ...bySubject.entries.map((entry) => Card(elevation: 0, child: ListTile(
                  leading: const Icon(Icons.auto_stories_rounded, color: Color(0xFF635BDA)),
                  title: Text(entry.key),
                  trailing: Text('${entry.value} ${bn ? 'পাঠ' : 'lessons'}', style: const TextStyle(fontWeight: FontWeight.w800)),
                ))),
                const SizedBox(height: 18),
                Text(bn ? 'সাম্প্রতিক শেখা' : 'Recent learning',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                if (progressRows.isEmpty) Text(bn ? 'শেখার কার্যক্রম শুরু হলে এখানে দেখা যাবে।' : 'Learning activity will appear here.'),
                ...progressRows.take(20).map((row) => Card(elevation: 0, child: ListTile(
                  leading: Icon(row['status'] == 'completed' ? Icons.check_circle_rounded : Icons.timelapse_rounded,
                    color: row['status'] == 'completed' ? Colors.green : Colors.orange),
                  title: Text(lessonName(row)),
                  subtitle: Text('${subjectName(row)} • ${row['progress_percent'] ?? 0}%'),
                  trailing: Text('${((row['time_spent_seconds'] as num?)?.toInt() ?? 0) ~/ 60}m'),
                ))),
                const SizedBox(height: 18),
                Text(bn ? 'কুইজের ফলাফল' : 'Quiz results',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                if (quizRows.isEmpty) Text(bn ? 'এখনো কোনো কুইজ জমা হয়নি।' : 'No quiz attempts yet.'),
                ...quizRows.map((row) {
                  final score = (row['score'] as num?)?.toDouble() ?? 0;
                  final max = (row['max_score'] as num?)?.toDouble() ?? 0;
                  final rate = max > 0 ? (score / max * 100).round() : 0;
                  return Card(elevation: 0, child: ListTile(
                    leading: const Icon(Icons.quiz_rounded, color: Color(0xFF635BDA)),
                    title: Text(lessonName(row)),
                    subtitle: Text(subjectName(row)),
                    trailing: Text('$score / $max • $rate%', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ));
                }),
              ],
            )),
      ),
    );
  }

  Widget _periodStat(String title, String value, String detail) => Column(children: [
    Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
    const SizedBox(height: 4),
    Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
    Text(detail, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10)),
  ]);

  Widget metric(IconData icon, String value, String label) => Card(elevation: 0,
    child: Padding(padding: const EdgeInsets.all(12), child: Column(
      mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: const Color(0xFF635BDA)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
      ],
    )));
}
