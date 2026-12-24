import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const BaseFitnessApp());
}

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
        child: HomePage(),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Base Fitness'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF176B5B),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'نسخه آزمایشی ۰.۱',
                  style: TextStyle(color: Colors.white70),
                ),
                SizedBox(height: 10),
                Text(
                  'تمرینت را هوشمندانه بساز',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'هسته اولیه اپلیکیشن با موفقیت اجرا شده است.',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _FeatureTile(
            icon: Icons.fitness_center,
            title: 'کتابخانه حرکات',
            subtitle: 'در مرحله ۲ به اپ اضافه می‌شود.',
          ),
          const _FeatureTile(
            icon: Icons.play_circle_outline,
            title: 'آموزش تصویری حرکات',
            subtitle: 'در مرحله ۳ پیاده‌سازی می‌شود.',
          ),
          const _FeatureTile(
            icon: Icons.menu_book_outlined,
            title: 'راهنمای اجرای صحیح',
            subtitle: 'در مرحله ۴ اضافه خواهد شد.',
          ),
          const SizedBox(height: 18),
          const Center(
            child: Text(
              'این نسخه، نقطه شروع ساخت اپلیکیشن است.',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, size: 30),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
      ),
    );
  }
}
