import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'constants.dart';
import 'l10n/app_localizations.dart';
import 'providers/timer_provider.dart';
import 'services/ad_service.dart';
import 'services/database_service.dart';
import 'services/sound_service.dart';
import 'screens/splash_screen.dart';
import 'screens/timer_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/encyclopedia_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppL10n.init();
  try {
    await DatabaseService.database;
    await SoundService.init();
    await AdService.init();
  } catch (e) {
    debugPrint('Initialization error: $e');
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => TimerProvider(),
      child: const NoodleTimerApp(),
    ),
  );
}

class NoodleTimerApp extends StatelessWidget {
  const NoodleTimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppL10n.t('app_title'),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.primary,
        scaffoldBackgroundColor: AppColors.backgroundLight,
      ),
      home: const AppRoot(),
    );
  }
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> with WidgetsBindingObserver {
  bool _showSplash = true;
  bool _hasLaunched = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _showSplash) {
        setState(() {
          _showSplash = false;
          _hasLaunched = true;
        });
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _hasLaunched) {
      setState(() => _showSplash = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return SplashScreen(
        onStart: () => setState(() {
          _showSplash = false;
          _hasLaunched = true;
        }),
      );
    }
    return const MainTabScreen();
  }
}

class MainTabScreen extends StatefulWidget {
  const MainTabScreen({super.key});

  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends State<MainTabScreen> {
  int _currentIndex = 0;
  BannerAd? _bannerAd;
  bool _isBannerReady = false;

  // Use GlobalKey so we can call reload() on AnalyticsScreen
  final _analyticsKey = GlobalKey<AnalyticsScreenState>();

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const TimerScreen(),
      AnalyticsScreen(key: _analyticsKey),
      const EncyclopediaScreen(),
      const SettingsScreen(),
    ];
    _loadBannerAd();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-4861952933639074/9728751248',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _isBannerReady = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _bannerAd = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  void _onTabTap(int i) {
    setState(() => _currentIndex = i);
    // Always reload analytics when switching to that tab
    if (i == 1) {
      // Small delay to ensure setState has completed
      Future.microtask(() {
        _analyticsKey.currentState?.reload();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isBannerReady && _bannerAd != null)
            SizedBox(
              width: _bannerAd!.size.width.toDouble(),
              height: _bannerAd!.size.height.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            ),
          BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onTabTap,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.slate400,
            selectedFontSize: 11,
            unselectedFontSize: 11,
            items: [
              BottomNavigationBarItem(icon: const Icon(Icons.timer), label: AppL10n.t('tab_timer')),
              BottomNavigationBarItem(icon: const Icon(Icons.bar_chart), label: AppL10n.t('tab_analytics')),
              BottomNavigationBarItem(icon: const Icon(Icons.menu_book), label: AppL10n.t('tab_encyclopedia')),
              BottomNavigationBarItem(icon: const Icon(Icons.settings), label: AppL10n.t('tab_settings')),
            ],
          ),
        ],
      ),
    );
  }
}
