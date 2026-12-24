import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

Future<AppData> loadAppData() async {
  final results = await Future.wait([
    rootBundle.loadString('assets/catalogue/exercises.json'),
    rootBundle.loadString('assets/catalogue/muscles.json'),
    rootBundle.loadString('assets/catalogue/videos.json'),
  ]);
  return AppData(
    exercises: (jsonDecode(results[0])['exercises'] as List)
        .cast<Map<String, dynamic>>(),
    groups: (jsonDecode(results[1])['groups'] as List)
        .cast<Map<String, dynamic>>(),
    muscles: (jsonDecode(results[1])['muscles'] as List)
        .cast<Map<String, dynamic>>(),
    videos: (jsonDecode(results[2])['exercises'] as List)
        .cast<Map<String, dynamic>>(),
  );
}

class AppData {
  const AppData({
    required this.exercises,
    required this.groups,
    required this.muscles,
    required this.videos,
  });
  final List<Map<String, dynamic>> exercises;
  final List<Map<String, dynamic>> groups;
  final List<Map<String, dynamic>> muscles;
  final List<Map<String, dynamic>> videos;
}

void main() => runApp(const BaseFitnessApp());

class BaseFitnessApp extends StatelessWidget {
  const BaseFitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF176B5B);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Base Fitness',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF6F7F5),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: LibraryHomePage(),
      ),
    );
  }
}

class LibraryHomePage extends StatefulWidget {
  const LibraryHomePage({super.key});

  @override
  State<LibraryHomePage> createState() => _LibraryHomePageState();
}

class _LibraryHomePageState extends State<LibraryHomePage> {
  late final Future<AppData> dataFuture = loadAppData();
  int tab = 0;
  String query = '';

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppData>(
      future: dataFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Base Fitness')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('خطا در بارگذاری کتابخانه: ${snapshot.error}'),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final data = snapshot.data!;
        final filtered = data.exercises.where((e) {
          final name = (e['name_en'] ?? '').toString().toLowerCase();
          final rawEquipment = e['equipment'];
          final equipment = rawEquipment is List
              ? rawEquipment.join(' ').toLowerCase()
              : (rawEquipment ?? '').toString().toLowerCase();
          final q = query.trim().toLowerCase();
          return q.isEmpty || name.contains(q) || equipment.contains(q);
        }).toList()
          ..sort((a, b) => (a['name_en'] as String)
              .compareTo(b['name_en'] as String));

        return Scaffold(
          appBar: AppBar(
            title: const Text('Base Fitness'),
            centerTitle: true,
          ),
          body: Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF176B5B),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('کتابخانه تمرین',
                        style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 6),
                    Text(
                      '${data.exercises.length} حرکت ورزشی',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${data.groups.length} گروه عضلانی',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('حرکات')),
                    ButtonSegment(value: 1, label: Text('عضلات')),
                  ],
                  selected: {tab},
                  onSelectionChanged: (value) =>
                      setState(() => tab = value.first),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: tab == 0
                    ? Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                            child: TextField(
                              textDirection: TextDirection.rtl,
                              decoration: InputDecoration(
                                hintText: 'جست‌وجوی نام حرکت یا وسیله',
                                prefixIcon: const Icon(Icons.search),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onChanged: (value) =>
                                  setState(() => query = value),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text('نمایش ${filtered.length} حرکت',
                                  style: Theme.of(context).textTheme.bodySmall),
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final exercise = filtered[index];
                                return Card(
                                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                                  child: ListTile(
                                    title: Text(exercise['name_en'] ?? ''),
                                    subtitle: Text(
                                      '${exercise['body_part'] ?? ''} • ${exercise['equipment'] ?? ''}',
                                    ),
                                    trailing: const Icon(Icons.chevron_left),
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ExerciseDetailPage(
                                          exercise: exercise,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        children: data.groups.map((group) {
                          final items = data.muscles
                              .where((m) => m['group_id'] == group['id'])
                              .toList();
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ExpansionTile(
                              title: Text(group['name_fa'] ?? ''),
                              subtitle: Text('${items.length} عضله'),
                              children: items.map((muscle) => ListTile(
                                dense: true,
                                title: Text(muscle['name_fa'] ?? ''),
                                subtitle: Text(muscle['name_en'] ?? ''),
                              )).toList(),
                            ),
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ExerciseDetailPage extends StatelessWidget {
  const ExerciseDetailPage({super.key, required this.exercise});
  final Map<String, dynamic> exercise;

  @override
  Widget build(BuildContext context) {
    final steps = (exercise['instruction_steps_en'] as List? ?? []);
    final secondary =
        (exercise['secondary_muscles_source_labels'] as List? ?? []);
    return Scaffold(
      appBar: AppBar(title: const Text('جزئیات حرکت')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(exercise['name_en'] ?? '',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          _InfoRow(label: 'گروه بدن', value: exercise['body_part'] ?? '—'),
          _InfoRow(label: 'وسیله', value: exercise['equipment'] ?? '—'),
          _InfoRow(
            label: 'عضله اصلی (برچسب منبع)',
            value: exercise['primary_muscle_source_label'] ?? '—',
          ),
          _InfoRow(
            label: 'عضلات کمکی (برچسب منبع)',
            value: secondary.isEmpty ? '—' : secondary.join('، '),
          ),
          const SizedBox(height: 18),
          const Text('راهنمای اجرای منبع',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8),
          ...steps.asMap().entries.map((entry) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text('${entry.key + 1}. ${entry.value}'),
          )),
          const SizedBox(height: 12),
          const Text(
            'اطلاعات این صفحه از منبع وارد شده است؛ جزئیات تکمیلی مانند تنفس و هشدارهای ایمنی تا زمان تأیید تخصصی نمایش داده نمی‌شوند.',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 145,
          child: Text(label,
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );
}
