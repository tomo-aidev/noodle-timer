import 'package:flutter/material.dart';
import '../constants.dart';
import '../l10n/app_localizations.dart';
import '../providers/timer_provider.dart';

class NoodleProgressBar extends StatelessWidget {
  final int targetSeconds;
  final int elapsedSeconds;
  final TimerPhase phase;

  const NoodleProgressBar({
    super.key,
    required this.targetSeconds,
    required this.elapsedSeconds,
    required this.phase,
  });

  @override
  Widget build(BuildContext context) {
    final topStages = AppL10n.firmnessStages;
    final readyLabel = AppL10n.t('ready');
    final currentStageKey = _getCurrentStageKey();
    final currentIndex = _stageKeyToIndex(currentStageKey);
    final progress = _getProgress();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top stage labels
          Row(
            children: List.generate(topStages.length, (i) {
              final isActive = i == currentIndex;
              final color = _colorByIndex(i);
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: isActive
                      ? BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: color.withValues(alpha: 0.4),
                            width: 1.5,
                          ),
                        )
                      : null,
                  child: Text(
                    topStages[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: isActive ? 11 : 9,
                      fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
                      color: isActive ? color : AppColors.slate400,
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 12),

          // Progress bar
          SizedBox(
            height: 14,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.slate100, AppColors.slate200],
                      ),
                    ),
                  ),
                  AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    widthFactor: progress.clamp(0.0, 1.0),
                    alignment: Alignment.centerLeft,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _getGradientColors(currentIndex),
                        ),
                        borderRadius: BorderRadius.circular(7),
                        boxShadow: [
                          BoxShadow(
                            color: _colorByIndex(currentIndex)
                                .withValues(alpha: 0.4),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0.0, 0.0),
                    child: Container(
                      width: 3,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.slate700,
                        borderRadius: BorderRadius.circular(1.5),
                      ),
                    ),
                  ),
                  if (currentStageKey == 'ready')
                    Center(
                      child: Container(
                        width: 20,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.emerald.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(7),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.emerald.withValues(alpha: 0.4),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Bottom label: 出来上がり / Ready
          Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: currentStageKey == 'ready'
                    ? AppColors.emerald.withValues(alpha: 0.15)
                    : AppColors.emerald.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
                border: currentStageKey == 'ready'
                    ? Border.all(
                        color: AppColors.emerald.withValues(alpha: 0.5),
                        width: 1.5)
                    : null,
              ),
              child: Text(
                readyLabel,
                style: TextStyle(
                  fontSize: currentStageKey == 'ready' ? 13 : 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.emerald,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getCurrentStageKey() {
    if (phase == TimerPhase.idle) return 'firm';
    final ratio = elapsedSeconds / targetSeconds;
    if (ratio < 0.5) return 'firm';
    if (ratio < 0.8) return 'slightly_firm';
    if (ratio < 1.0) return 'almost';
    if (ratio < 1.05) return 'ready';
    if (ratio < 1.2) return 'slightly_soft';
    return 'soft';
  }

  int _stageKeyToIndex(String key) {
    switch (key) {
      case 'firm': return 0;
      case 'slightly_firm': return 1;
      case 'almost': return 2;
      case 'ready': return -1;
      case 'slightly_soft': return 3;
      case 'soft': return 4;
      default: return -1;
    }
  }

  double _getProgress() {
    if (phase == TimerPhase.idle) return 0.0;
    return (elapsedSeconds / (targetSeconds * 2)).clamp(0.0, 1.0);
  }

  Color _colorByIndex(int index) {
    switch (index) {
      case 0: return AppColors.primary;
      case 1: return const Color(0xFFFF6B35);
      case 2: return AppColors.amber;
      case 3: return AppColors.amber;
      case 4: return const Color(0xFFE65100);
      default: return AppColors.emerald;
    }
  }

  List<Color> _getGradientColors(int index) {
    final color = _colorByIndex(index);
    return [color.withValues(alpha: 0.7), color];
  }
}
