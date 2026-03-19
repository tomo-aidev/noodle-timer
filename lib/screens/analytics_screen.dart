import 'package:flutter/material.dart';
import '../constants.dart';
import '../l10n/app_localizations.dart';
import '../services/database_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => AnalyticsScreenState();
}

class AnalyticsScreenState extends State<AnalyticsScreen> {
  int _weeklyCount = 0;
  int _totalCount = 0;
  List<int> _weeklyChart = List.filled(7, 0);
  List<int> _hourlyDist = List.filled(24, 0);
  List<Map<String, dynamic>> _monthlyData = [];
  List<Map<String, dynamic>> _yearlyData = [];

  // For tooltip overlay
  OverlayEntry? _tooltipOverlay;

  void reload() => _doLoad();

  Future<void> _doLoad() async {
    final db = await DatabaseService.database;
    final now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final weekStartStr =
        '${weekStart.year}-${_p(weekStart.month)}-${_p(weekStart.day)}';

    // Total
    final tRes =
        await db.rawQuery('SELECT COUNT(*) as c FROM timer_logs');
    final totalCount = tRes.first['c'] as int;

    // Weekly count
    final wRes = await db.rawQuery(
      'SELECT COUNT(*) as c FROM timer_logs WHERE timestamp >= ?',
      [weekStartStr],
    );
    final weeklyCount = wRes.first['c'] as int;

    // Weekly chart (Mon-Sun)
    final weeklyChart = <int>[];
    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final dayStr = '${day.year}-${_p(day.month)}-${_p(day.day)}';
      final next = day.add(const Duration(days: 1));
      final nextStr = '${next.year}-${_p(next.month)}-${_p(next.day)}';
      final r = await db.rawQuery(
        'SELECT COUNT(*) as c FROM timer_logs WHERE timestamp >= ? AND timestamp < ?',
        [dayStr, nextStr],
      );
      weeklyChart.add(r.first['c'] as int);
    }

    // Hourly distribution
    final hourlyDist = List.filled(24, 0);
    final allLogs = await db.rawQuery('SELECT timestamp FROM timer_logs');
    for (final row in allLogs) {
      final dt = DateTime.tryParse(row['timestamp'] as String);
      if (dt != null) hourlyDist[dt.hour]++;
    }

    // Monthly (last 12 months)
    final monthlyData = <Map<String, dynamic>>[];
    for (int i = 11; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i, 1);
      final nm = DateTime(m.year, m.month + 1, 1);
      final r = await db.rawQuery(
        'SELECT COUNT(*) as c FROM timer_logs WHERE timestamp >= ? AND timestamp < ?',
        ['${m.year}-${_p(m.month)}-${_p(m.day)}',
         '${nm.year}-${_p(nm.month)}-${_p(nm.day)}'],
      );
      monthlyData.add({'label': '${m.month}', 'count': r.first['c'] as int});
    }

    // Yearly (last 5 years)
    final yearlyData = <Map<String, dynamic>>[];
    for (int i = 4; i >= 0; i--) {
      final y = now.year - i;
      final r = await db.rawQuery(
        'SELECT COUNT(*) as c FROM timer_logs WHERE timestamp >= ? AND timestamp < ?',
        ['$y-01-01', '${y + 1}-01-01'],
      );
      yearlyData.add({'label': '$y', 'count': r.first['c'] as int});
    }

    if (mounted) {
      setState(() {
        _totalCount = totalCount;
        _weeklyCount = weeklyCount;
        _weeklyChart = weeklyChart;
        _hourlyDist = hourlyDist;
        _monthlyData = monthlyData;
        _yearlyData = yearlyData;
      });
    }
  }

  String _p(int n) => n.toString().padLeft(2, '0');

  @override
  void initState() {
    super.initState();
    _doLoad();
  }

  @override
  void dispose() {
    _tooltipOverlay?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
        centerTitle: true,
        title: Text(
          AppL10n.t('analytics_title'),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.slate800,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _doLoad,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildWeeklyCountCard(),
            const SizedBox(height: 16),
            _buildBarChart(
              title: AppL10n.t('weekly_stats'),
              count: 7,
              getValue: (i) => _weeklyChart[i],
              getLabel: (i) => AppL10n.weekdayLabels[i],
              highlightIndex: DateTime.now().weekday - 1,
            ),
            const SizedBox(height: 16),
            _buildBarChart(
              title: AppL10n.t('hourly_stats'),
              count: 24,
              getValue: (i) => _hourlyDist[i],
              getLabel: (i) => '$i',
              barWidth: 10,
              labelFontSize: 7,
            ),
            const SizedBox(height: 16),
            _buildBarChart(
              title: AppL10n.t('monthly_stats'),
              count: _monthlyData.length,
              getValue: (i) =>
                  i < _monthlyData.length ? _monthlyData[i]['count'] as int : 0,
              getLabel: (i) =>
                  i < _monthlyData.length ? _monthlyData[i]['label'] as String : '',
              highlightIndex: _monthlyData.isNotEmpty ? _monthlyData.length - 1 : null,
              barWidth: 18,
              showTooltipOnTap: true,
            ),
            const SizedBox(height: 16),
            _buildBarChart(
              title: AppL10n.t('yearly_stats'),
              count: _yearlyData.length,
              getValue: (i) =>
                  i < _yearlyData.length ? _yearlyData[i]['count'] as int : 0,
              getLabel: (i) =>
                  i < _yearlyData.length ? _yearlyData[i]['label'] as String : '',
              highlightIndex: _yearlyData.isNotEmpty ? _yearlyData.length - 1 : null,
              showTooltipOnTap: true,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // --- Big weekly count card with total ---
  Widget _buildWeeklyCountCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: [
          Text(AppL10n.t('weekly_slurp'),
              style: const TextStyle(fontSize: 16, color: AppColors.slate500)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$_weeklyCount',
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w900,
                  color: AppColors.slate900,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                AppL10n.cups(_weeklyCount),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Total line
          Text(
            '${AppL10n.isJapanese ? "累計" : "Total"} $_totalCount${AppL10n.cups(_totalCount)}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.slate400,
            ),
          ),
        ],
      ),
    );
  }

  // --- Reusable bar chart ---
  Widget _buildBarChart({
    required String title,
    required int count,
    required int Function(int) getValue,
    required String Function(int) getLabel,
    int? highlightIndex,
    double barWidth = 28,
    double? labelFontSize,
    bool showTooltipOnTap = false,
  }) {
    if (count == 0) return const SizedBox.shrink();

    int rawMax = 0;
    for (int i = 0; i < count; i++) {
      final v = getValue(i);
      if (v > rawMax) rawMax = v;
    }
    final maxVal = _niceMax(rawMax);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(count, (i) {
                final value = getValue(i);
                final label = getLabel(i);
                final isHl = i == highlightIndex;
                final h = value > 0 ? (value / maxVal) * 110.0 : 4.0;
                final fSize = labelFontSize ?? (count > 12 ? 8.0 : 11.0);

                Widget bar = Container(
                  width: barWidth,
                  height: h,
                  decoration: BoxDecoration(
                    color: isHl
                        ? AppColors.primary
                        : AppColors.primary.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );

                // Wrap with GestureDetector for tooltip if values can be large
                if (showTooltipOnTap && value > 0) {
                  bar = GestureDetector(
                    onTap: () => _showTooltip(context, value),
                    child: bar,
                  );
                }

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (value > 0)
                        Text(
                          '$value',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate600,
                          ),
                          overflow: TextOverflow.visible,
                          softWrap: false,
                        ),
                      const SizedBox(height: 2),
                      bar,
                      const SizedBox(height: 6),
                      if (label.isNotEmpty)
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: fSize,
                            fontWeight:
                                isHl ? FontWeight.w700 : FontWeight.w500,
                            color:
                                isHl ? AppColors.primary : AppColors.slate400,
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  void _showTooltip(BuildContext ctx, int value) {
    _tooltipOverlay?.remove();
    final overlay = Overlay.of(ctx);
    final entry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).size.height / 2 - 30,
        left: MediaQuery.of(context).size.width / 2 - 60,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.slate900,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$value ${AppL10n.cups(value)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
    _tooltipOverlay = entry;
    overlay.insert(entry);
    Future.delayed(const Duration(seconds: 2), () {
      entry.remove();
      if (_tooltipOverlay == entry) _tooltipOverlay = null;
    });
  }

  int _niceMax(int raw) {
    if (raw <= 5) return 5;
    if (raw <= 10) return 10;
    if (raw <= 20) return 20;
    if (raw <= 50) return 50;
    if (raw <= 100) return 100;
    return ((raw / 50).ceil() * 50);
  }
}
