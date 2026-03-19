import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:noodle_timer/constants.dart';
import 'package:noodle_timer/l10n/app_localizations.dart';
import 'package:noodle_timer/providers/timer_provider.dart';
import 'package:noodle_timer/services/database_service.dart';
import 'package:noodle_timer/screens/timer_screen.dart';
import 'package:noodle_timer/screens/analytics_screen.dart';
import 'package:noodle_timer/screens/encyclopedia_screen.dart';
import 'package:noodle_timer/screens/settings_screen.dart';

class ScreenshotApp extends StatefulWidget {
  final int initialTab;
  final GlobalKey repaintKey;
  const ScreenshotApp(
      {super.key, this.initialTab = 0, required this.repaintKey});

  @override
  State<ScreenshotApp> createState() => _ScreenshotAppState();
}

class _ScreenshotAppState extends State<ScreenshotApp> {
  late int _currentIndex;
  final _analyticsKey = GlobalKey<AnalyticsScreenState>();

  late final List<Widget> _screens = [
    const TimerScreen(),
    AnalyticsScreen(key: _analyticsKey),
    const EncyclopediaScreen(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
    if (_currentIndex == 1) {
      Future.microtask(() => _analyticsKey.currentState?.reload());
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: widget.repaintKey,
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) {
            setState(() => _currentIndex = i);
            if (i == 1) {
              Future.microtask(() => _analyticsKey.currentState?.reload());
            }
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.slate400,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: [
            BottomNavigationBarItem(
                icon: const Icon(Icons.timer),
                label: AppL10n.t('tab_timer')),
            BottomNavigationBarItem(
                icon: const Icon(Icons.bar_chart),
                label: AppL10n.t('tab_analytics')),
            BottomNavigationBarItem(
                icon: const Icon(Icons.menu_book),
                label: AppL10n.t('tab_encyclopedia')),
            BottomNavigationBarItem(
                icon: const Icon(Icons.settings),
                label: AppL10n.t('tab_settings')),
          ],
        ),
      ),
    );
  }
}

/// Copy asset image to app documents directory, return file path
Future<String> copyAssetToDocuments(String assetPath, String filename) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/$filename');
  if (!file.existsSync()) {
    final data = await rootBundle.load(assetPath);
    await file.writeAsBytes(data.buffer.asUint8List());
  }
  return file.path;
}

Future<void> seedData() async {
  final db = await DatabaseService.database;
  await db.delete('timer_logs');
  await db.delete('ramen_entries');

  // Copy ramen images from assets to documents
  final img01 =
      await copyAssetToDocuments('assets/images/ramen_01.jpg', 'ramen_01.jpg');
  final img02 =
      await copyAssetToDocuments('assets/images/ramen_02.jpg', 'ramen_02.jpg');
  final img03 =
      await copyAssetToDocuments('assets/images/ramen_03.jpg', 'ramen_03.jpg');

  final now = DateTime.now();

  // Timer logs - this week
  final weekStart = now.subtract(Duration(days: now.weekday - 1));
  final weekDayCounts = [2, 1, 3, 0, 2, 4, 1];
  for (int d = 0; d < 7; d++) {
    final day = weekStart.add(Duration(days: d));
    if (day.isAfter(now)) break;
    for (int c = 0; c < weekDayCounts[d]; c++) {
      final ts = DateTime(day.year, day.month, day.day, 7 + c * 4, 30);
      await db.insert('timer_logs', {
        'timestamp': ts.toIso8601String(),
        'target_time': 180,
        'actual_time': 180,
        'diff': 0,
        'noodle_name': 'カップ麺',
      });
    }
  }

  // Past months
  for (int m = 1; m <= 11; m++) {
    final month = DateTime(now.year, now.month - m, 15);
    final count = (15 - m).clamp(2, 14);
    for (int c = 0; c < count; c++) {
      final day = month.add(Duration(days: c - count ~/ 2));
      final ts = DateTime(day.year, day.month, day.day, 8 + (c % 12), 0);
      await db.insert('timer_logs', {
        'timestamp': ts.toIso8601String(),
        'target_time': 180,
        'actual_time': 180 + c,
        'diff': c,
        'noodle_name': 'カップ麺',
      });
    }
  }

  // Past years
  for (int y = 1; y <= 3; y++) {
    final yearDate = DateTime(now.year - y, 6, 15);
    for (int c = 0; c < (30 + y * 10); c++) {
      final ts = yearDate.add(Duration(days: c));
      await db.insert('timer_logs', {
        'timestamp': ts.toIso8601String(),
        'target_time': 180,
        'actual_time': 180,
        'diff': 0,
        'noodle_name': 'カップ麺',
      });
    }
  }

  // Ramen entries with real images
  await db.insert('ramen_entries', {
    'name': '天下一品',
    'category': '豚骨',
    'rating': 5,
    'comment': '濃厚な豚骨ラーメン。癖になる味',
    'image_uri': img01,
    'created_at': now.subtract(const Duration(days: 3)).toIso8601String(),
  });
  await db.insert('ramen_entries', {
    'name': '喜多方ラーメン坂内',
    'category': '醤油',
    'rating': 5,
    'comment': '太麺の喜多方ラーメン',
    'image_uri': img03,
    'created_at': now.subtract(const Duration(days: 2)).toIso8601String(),
  });
  await db.insert('ramen_entries', {
    'name': 'ばんから',
    'category': '豚骨',
    'rating': 5,
    'comment': '背脂で麺が見えない濃厚な豚骨ラーメン',
    'image_uri': img02,
    'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
  });
}

Future<void> saveScreenshot(
    GlobalKey key, String filename, String outDir) async {
  final boundary =
      key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 3.0);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  if (byteData != null) {
    final dir = Directory(outDir);
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final file = File('$outDir/$filename.png');
    await file.writeAsBytes(byteData.buffer.asUint8List());
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const languages = [
    'ja', 'en', 'ko', 'zh_Hans', 'zh_Hant',
    'id', 'vi', 'th', 'pt', 'es',
  ];
  const screens = ['timer', 'analytics', 'encyclopedia', 'settings'];
  const outBase = '/Volumes/AI/claude/noodle-timer/screenshots';

  for (final lang in languages) {
    for (int tabIdx = 0; tabIdx < screens.length; tabIdx++) {
      final screen = screens[tabIdx];

      testWidgets('screenshot_${lang}_$screen', (tester) async {
        AppL10n.init();
        AppL10n.setLang(lang);

        await seedData();

        final repaintKey = GlobalKey();

        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => TimerProvider(),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                useMaterial3: true,
                colorSchemeSeed: AppColors.primary,
                scaffoldBackgroundColor: AppColors.backgroundLight,
              ),
              home: ScreenshotApp(
                  initialTab: tabIdx, repaintKey: repaintKey),
            ),
          ),
        );

        // Wait for images to load
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();

        final outDir = '$outBase/$lang';
        final filename =
            '${(tabIdx + 1).toString().padLeft(2, '0')}_$screen';
        await saveScreenshot(repaintKey, filename, outDir);
      });
    }
  }
}
