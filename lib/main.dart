import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _planKey = 'my_exercise_plan_v1';

Future<AppData> loadAppData() async {
  final results = await Future.wait([
    rootBundle.loadString('assets/catalogue/exercises.json'),
    rootBundle.loadString('assets/catalogue/muscles.json'),
    rootBundle.loadString('assets/catalogue/videos.json'),
  ]);
  final muscleData = jsonDecode(results[1]) as Map<String, dynamic>;
  return AppData(
    exercises: (jsonDecode(results[0])['exercises'] as List)
        .cast<Map<String, dynamic>>(),
    groups: (muscleData['groups'] as List).cast<Map<String, dynamic>>(),
    muscles: (muscleData['muscles'] as List).cast<Map<String, dynamic>>(),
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

class MuscleOption {
  const MuscleOption({
    required this.id,
    required this.nameFa,
    required this.nameEn,
    this.sourceLabels = const [],
    this.region = '',
  });

  final String id;
  final String nameFa;
  final String nameEn;
  final List<String> sourceLabels;
  final String region;
}

const _optionsByGroup = <String, List<MuscleOption>>{
  'back': [
    MuscleOption(
      id: 'lats',
      nameFa: 'پهن پشتی',
      nameEn: 'Latissimus / Lats',
      sourceLabels: ['lats'],
    ),
    MuscleOption(
      id: 'upper_back',
      nameFa: 'عضلات پشت فوقانی',
      nameEn: 'Upper back',
      sourceLabels: ['upper back'],
    ),
    MuscleOption(
      id: 'traps',
      nameFa: 'ذوزنقه‌ای',
      nameEn: 'Trapezius',
      sourceLabels: ['traps'],
    ),
    MuscleOption(
      id: 'levator_scapulae',
      nameFa: 'بالابرنده کتف',
      nameEn: 'Levator scapulae',
      sourceLabels: ['levator scapulae'],
    ),
  ],
  'lower_back': [
    MuscleOption(
      id: 'spine',
      nameFa: 'راست‌کننده‌های ستون مهره‌ها',
      nameEn: 'Spinal erectors / Spine',
      sourceLabels: ['spine'],
    ),
  ],
  'chest': [
    MuscleOption(
      id: 'upper_chest',
      nameFa: 'بالاسینه',
      nameEn: 'Upper chest',
      region: 'upper',
    ),
    MuscleOption(
      id: 'general_chest',
      nameFa: 'سینه؛ حرکات عمومی',
      nameEn: 'General pectoral exercises',
      sourceLabels: ['pectorals'],
      region: 'general',
    ),
    MuscleOption(
      id: 'lower_chest',
      nameFa: 'زیرسینه',
      nameEn: 'Lower chest',
      region: 'lower',
    ),
    MuscleOption(
      id: 'serratus_anterior',
      nameFa: 'دندانه‌ای قدامی',
      nameEn: 'Serratus anterior',
      sourceLabels: ['serratus anterior'],
    ),
  ],
  'shoulders': [
    MuscleOption(
      id: 'delts',
      nameFa: 'دلتوئید (تفکیک‌نشده در منبع)',
      nameEn: 'Deltoids',
      sourceLabels: ['delts'],
    ),
  ],
  'arms': [
    MuscleOption(
      id: 'biceps',
      nameFa: 'دوسر بازویی',
      nameEn: 'Biceps',
      sourceLabels: ['biceps'],
    ),
    MuscleOption(
      id: 'triceps',
      nameFa: 'سه‌سر بازویی',
      nameEn: 'Triceps',
      sourceLabels: ['triceps'],
    ),
  ],
  'forearms': [
    MuscleOption(
      id: 'forearms',
      nameFa: 'عضلات ساعد',
      nameEn: 'Forearms',
      sourceLabels: ['forearms'],
    ),
  ],
  'core': [
    MuscleOption(
      id: 'abs',
      nameFa: 'عضلات شکم',
      nameEn: 'Abdominals',
      sourceLabels: ['abs'],
    ),
  ],
  'upper_legs': [
    MuscleOption(
      id: 'glutes',
      nameFa: 'عضلات سرینی',
      nameEn: 'Glutes',
      sourceLabels: ['glutes'],
    ),
    MuscleOption(
      id: 'quads',
      nameFa: 'چهارسر ران',
      nameEn: 'Quadriceps',
      sourceLabels: ['quads'],
    ),
    MuscleOption(
      id: 'hamstrings',
      nameFa: 'همسترینگ',
      nameEn: 'Hamstrings',
      sourceLabels: ['hamstrings'],
    ),
    MuscleOption(
      id: 'adductors',
      nameFa: 'نزدیک‌کننده‌های ران',
      nameEn: 'Adductors',
      sourceLabels: ['adductors'],
    ),
    MuscleOption(
      id: 'abductors',
      nameFa: 'دورکننده‌های ران',
      nameEn: 'Abductors',
      sourceLabels: ['abductors'],
    ),
  ],
  'lower_legs': [
    MuscleOption(
      id: 'calves',
      nameFa: 'عضلات ساق',
      nameEn: 'Calves',
      sourceLabels: ['calves'],
    ),
  ],
};

String _primaryLabel(Map<String, dynamic> exercise) =>
    (exercise['primary_muscle_source_label'] ?? '')
        .toString()
        .trim()
        .toLowerCase();

String _exerciseName(Map<String, dynamic> exercise) =>
    (exercise['name_en'] ?? '').toString().toLowerCase();

bool _isUpperChest(Map<String, dynamic> exercise) {
  if (_primaryLabel(exercise) != 'pectorals') return false;
  final name = _exerciseName(exercise);
  if (name.contains('incline push')) return false;
  return name.contains('incline') || name.contains('upper chest');
}

bool _isLowerChest(Map<String, dynamic> exercise) {
  if (_primaryLabel(exercise) != 'pectorals') return false;
  final name = _exerciseName(exercise);
  return name.contains('decline') ||
      name.contains('chest dip') ||
      name.contains('weighted straight bar dip');
}

bool _matchesOption(
  Map<String, dynamic> exercise,
  MuscleOption option,
) {
  if (option.id == 'upper_chest') return _isUpperChest(exercise);
  if (option.id == 'lower_chest') return _isLowerChest(exercise);
  if (option.id == 'general_chest') {
    return _primaryLabel(exercise) == 'pectorals' &&
        !_isUpperChest(exercise) &&
        !_isLowerChest(exercise);
  }
  return option.sourceLabels.contains(_primaryLabel(exercise));
}

List<MuscleOption> _availableOptions(
  String groupId,
  List<Map<String, dynamic>> exercises,
) {
  final candidates = _optionsByGroup[groupId] ?? const <MuscleOption>[];
  return candidates
      .where((option) => exercises.any((e) => _matchesOption(e, option)))
      .toList();
}

List<Map<String, dynamic>> _exercisesForOption(
  MuscleOption option,
  List<Map<String, dynamic>> exercises,
) {
  final result = exercises.where((e) => _matchesOption(e, option)).toList();
  result.sort((a, b) => _exerciseName(a).compareTo(_exerciseName(b)));
  return result;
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
  List<String> planIds = [];
  bool planLoaded = false;
  int selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  Future<void> _loadPlan() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      planIds = prefs.getStringList(_planKey) ?? [];
      planLoaded = true;
    });
  }

  Future<void> _togglePlan(String sourceId) async {
    final next = [...planIds];
    if (next.contains(sourceId)) {
      next.remove(sourceId);
    } else {
      next.add(sourceId);
    }
    setState(() => planIds = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_planKey, next);
  }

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
        if (!snapshot.hasData || !planLoaded) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data!;
        final exercisesById = <String, Map<String, dynamic>>{
          for (final e in data.exercises)
            (e['source_id'] ?? '').toString(): e,
        };

        return Scaffold(
          appBar: AppBar(
            title: const Text('Base Fitness'),
            centerTitle: true,
          ),
          body: selectedTab == 0
              ? _buildLibrary(data)
              : _buildPlan(exercisesById),
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedTab,
            onDestinationSelected: (value) =>
                setState(() => selectedTab = value),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.account_tree_outlined),
                selectedIcon: Icon(Icons.account_tree),
                label: 'کتابخانه',
              ),
              NavigationDestination(
                icon: Icon(Icons.playlist_add_check),
                selectedIcon: Icon(Icons.playlist_add_check_circle),
                label: 'فهرست تمرین من',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLibrary(AppData data) {
    return Column(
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
              const Text(
                'ابتدا گروه عضلانی و سپس عضله را انتخاب کن.',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: data.groups.map((group) {
              final groupId = (group['id'] ?? '').toString();
              final options = _availableOptions(groupId, data.exercises);
              if (options.isEmpty) return const SizedBox.shrink();
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  title: Text(
                    (group['name_fa'] ?? '').toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${options.length} بخش عضلانی دارای حرکت'),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MuscleSelectionPage(
                        group: group,
                        options: options,
                        exercises: data.exercises,
                        planIds: planIds,
                        onTogglePlan: _togglePlan,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildPlan(Map<String, Map<String, dynamic>> exercisesById) {
    final selected = planIds
        .map((id) => exercisesById[id])
        .whereType<Map<String, dynamic>>()
        .toList();

    if (selected.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.playlist_add, size: 52, color: Colors.black38),
              SizedBox(height: 12),
              Text(
                'فهرست تمرینت هنوز خالی است',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('از کتابخانه یک عضله و سپس حرکت موردنظرت را انتخاب کن.'),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '${selected.length} حرکت انتخاب‌شده',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        ...selected.map((exercise) {
          final id = (exercise['source_id'] ?? '').toString();
          return Card(
            child: ListTile(
              title: Text((exercise['name_en'] ?? '').toString()),
              subtitle: Text(
                '${exercise['primary_muscle_source_label'] ?? ''} • ${exercise['equipment'] ?? ''}',
              ),
              trailing: IconButton(
                tooltip: 'حذف از فهرست تمرین',
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: () => _togglePlan(id),
              ),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ExerciseDetailPage(
                    exercise: exercise,
                    initiallySelected: true,
                    onTogglePlan: () => _togglePlan(id),
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class MuscleSelectionPage extends StatelessWidget {
  const MuscleSelectionPage({
    super.key,
    required this.group,
    required this.options,
    required this.exercises,
    required this.planIds,
    required this.onTogglePlan,
  });

  final Map<String, dynamic> group;
  final List<MuscleOption> options;
  final List<Map<String, dynamic>> exercises;
  final List<String> planIds;
  final Future<void> Function(String) onTogglePlan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text((group['name_fa'] ?? 'عضلات').toString())),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'حالا عضله یا بخش عضلانی موردنظرت را انتخاب کن.',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ...options.map((option) {
            final count = _exercisesForOption(option, exercises).length;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(option.nameFa),
                subtitle: Text('${option.nameEn} • ${count} حرکت'),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExerciseSelectionPage(
                      option: option,
                      exercises: exercises,
                      planIds: planIds,
                      onTogglePlan: onTogglePlan,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class ExerciseSelectionPage extends StatefulWidget {
  const ExerciseSelectionPage({
    super.key,
    required this.option,
    required this.exercises,
    required this.planIds,
    required this.onTogglePlan,
  });

  final MuscleOption option;
  final List<Map<String, dynamic>> exercises;
  final List<String> planIds;
  final Future<void> Function(String) onTogglePlan;

  @override
  State<ExerciseSelectionPage> createState() => _ExerciseSelectionPageState();
}

class _ExerciseSelectionPageState extends State<ExerciseSelectionPage> {
  late List<String> selectedIds;

  @override
  void initState() {
    super.initState();
    selectedIds = [...widget.planIds];
  }

  Future<void> _toggle(Map<String, dynamic> exercise) async {
    final id = (exercise['source_id'] ?? '').toString();
    await widget.onTogglePlan(id);
    if (!mounted) return;
    setState(() {
      if (selectedIds.contains(id)) {
        selectedIds.remove(id);
      } else {
        selectedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _exercisesForOption(widget.option, widget.exercises);
    return Scaffold(
      appBar: AppBar(title: Text(widget.option.nameFa)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${items.length} حرکت مرتبط',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          if (widget.option.id == 'upper_chest' ||
              widget.option.id == 'lower_chest' ||
              widget.option.id == 'general_chest')
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'این دسته‌بندی اولیه بر اساس برچسب عضله و نام حرکت در منبع است؛ برای بعضی حرکات هنوز تأیید تخصصیِ تفکیک ناحیه‌ای انجام نشده است.',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('حرکتی برای این بخش ثبت نشده است.'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final exercise = items[index];
                      final id = (exercise['source_id'] ?? '').toString();
                      final added = selectedIds.contains(id);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text((exercise['name_en'] ?? '').toString()),
                          subtitle: Text(
                            '${exercise['equipment'] ?? ''} • شناسه ${id}',
                          ),
                          trailing: IconButton(
                            tooltip: added
                                ? 'حذف از فهرست تمرین'
                                : 'افزودن به فهرست تمرین',
                            icon: Icon(
                              added
                                  ? Icons.check_circle
                                  : Icons.add_circle_outline,
                              color: added
                                  ? const Color(0xFF176B5B)
                                  : null,
                            ),
                            onPressed: () => _toggle(exercise),
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ExerciseDetailPage(
                                exercise: exercise,
                                initiallySelected: added,
                                onTogglePlan: () => _toggle(exercise),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class ExerciseDetailPage extends StatefulWidget {
  const ExerciseDetailPage({
    super.key,
    required this.exercise,
    required this.initiallySelected,
    required this.onTogglePlan,
  });

  final Map<String, dynamic> exercise;
  final bool initiallySelected;
  final Future<void> Function() onTogglePlan;

  @override
  State<ExerciseDetailPage> createState() => _ExerciseDetailPageState();
}

class _ExerciseDetailPageState extends State<ExerciseDetailPage> {
  late bool isSelected;

  @override
  void initState() {
    super.initState();
    isSelected = widget.initiallySelected;
  }

  @override
  Widget build(BuildContext context) {
    final steps = (widget.exercise['instruction_steps_en'] as List? ?? []);
    final secondary =
        (widget.exercise['secondary_muscles_source_labels'] as List? ?? []);
    return Scaffold(
      appBar: AppBar(title: const Text('جزئیات حرکت')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            (widget.exercise['name_en'] ?? '').toString(),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          _InfoRow(
            label: 'گروه بدن',
            value: (widget.exercise['body_part'] ?? '—').toString(),
          ),
          _InfoRow(
            label: 'وسیله',
            value: (widget.exercise['equipment'] ?? '—').toString(),
          ),
          _InfoRow(
            label: 'عضله اصلی (برچسب منبع)',
            value: (widget.exercise['primary_muscle_source_label'] ?? '—')
                .toString(),
          ),
          _InfoRow(
            label: 'عضلات کمکی (برچسب منبع)',
            value: secondary.isEmpty ? '—' : secondary.join('، '),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async {
              await widget.onTogglePlan();
              if (!mounted) return;
              setState(() => isSelected = !isSelected);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isSelected
                        ? 'حرکت به فهرست تمرین اضافه شد.'
                        : 'حرکت از فهرست تمرین حذف شد.',
                  ),
                ),
              );
            },
            icon: Icon(
              isSelected ? Icons.playlist_remove : Icons.playlist_add,
            ),
            label: Text(
              isSelected
                  ? 'حذف از فهرست تمرین من'
                  : 'افزودن به فهرست تمرین من',
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'راهنمای اجرای منبع',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 8),
          ...steps.asMap().entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text('${entry.key + 1}. ${entry.value}'),
                ),
              ),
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
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(child: Text(value)),
          ],
        ),
      );
}
