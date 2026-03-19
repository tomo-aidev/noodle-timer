import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants.dart';
import '../l10n/app_localizations.dart';
import '../providers/timer_provider.dart';
import '../services/database_service.dart';
import '../models/timer_log.dart';
import '../widgets/circular_progress.dart';
import '../widgets/paw_prints.dart';
import '../widgets/noodle_progress_bar.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  int _customSeconds = 180;
  Timer? _holdTimer;

  @override
  Widget build(BuildContext context) {
    return Consumer<TimerProvider>(
      builder: (context, timer, _) {
        return Scaffold(
          backgroundColor: AppColors.backgroundLight,
          appBar: AppBar(
            backgroundColor: AppColors.backgroundLight,
            elevation: 0,
            centerTitle: true,
            title: Text(
              AppL10n.t('app_title'),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.slate800,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // Paw prints (animated only while running)
                PawPrints(isRunning: timer.isRunning),

                const SizedBox(height: 12),

                // Circular progress + timer display (always centered)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgress(
                      progress: timer.progress,
                      isOvertime: timer.phase == TimerPhase.overtime,
                    ),
                    _buildFixedWidthTimer(timer),
                  ],
                ),

                // Stop button below the circle
                if (timer.isRunning) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _handleStop(timer),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.slate700,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.slate700.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.pause,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ] else
                  const SizedBox(height: 20),

                // Noodle firmness indicator
                NoodleProgressBar(
                  targetSeconds: timer.targetSeconds,
                  elapsedSeconds: timer.elapsedSeconds,
                  phase: timer.phase,
                ),

                const SizedBox(height: 24),

                // Preset buttons (always visible)
                Row(
                  children:
                      List.generate(TimerPresets.values.length, (i) {
                    final isSelected = timer.isRunning &&
                        timer.targetSeconds == TimerPresets.values[i];
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                            left: i == 0 ? 0 : 6, right: i == 2 ? 0 : 6),
                        child: _buildNeumorphicButton(
                          label: AppL10n.presetLabels[i],
                          isSelected: isSelected,
                          onTap: timer.isRunning
                              ? null
                              : () => _handleStart(
                                  timer, TimerPresets.values[i]),
                        ),
                      ),
                    );
                  }),
                ),

                if (!timer.isRunning) ...[
                  const SizedBox(height: 20),

                  // Custom timer counter: [ - ] 03:00 [ + ] [スタート]
                  _buildCustomTimerRow(timer),
                ],

                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFixedWidthTimer(TimerProvider timer) {
    String timeStr;
    if (timer.phase == TimerPhase.idle) {
      final m = timer.targetSeconds ~/ 60;
      final s = timer.targetSeconds % 60;
      timeStr =
          '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    } else {
      timeStr = timer.countdownDisplay;
    }

    final parts = timeStr.split('');
    final isOvertime = timer.phase == TimerPhase.overtime;

    // Target time label (shown while running)
    String? targetLabel;
    if (timer.isRunning) {
      final tm = timer.targetSeconds ~/ 60;
      final ts = timer.targetSeconds % 60;
      targetLabel =
          '${tm.toString().padLeft(2, '0')}:${ts.toString().padLeft(2, '0')}';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (targetLabel != null)
          Text(
            targetLabel,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.slate400,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        if (targetLabel != null) const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: parts.map((ch) {
            final isColon = ch == ':';
            return SizedBox(
              width: isColon ? 20 : 42,
              child: Text(
                ch,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.w900,
                  color: isOvertime ? AppColors.amber : AppColors.slate900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  height: 1.0,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildNeumorphicButton({
    required String label,
    VoidCallback? onTap,
    bool isSelected = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.backgroundLight,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    offset: const Offset(0, 3),
                    blurRadius: 8,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.white,
                    offset: const Offset(-3, -3),
                    blurRadius: 6,
                  ),
                  BoxShadow(
                    color: const Color(0xFFD1C4C4),
                    offset: const Offset(3, 3),
                    blurRadius: 6,
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: isSelected
                ? Colors.white
                : onTap != null
                    ? AppColors.slate700
                    : AppColors.slate400,
          ),
        ),
      ),
    );
  }

  Widget _buildCustomTimerRow(TimerProvider timer) {
    final min = _customSeconds ~/ 60;
    final sec = _customSeconds % 60;
    final display =
        '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Minus button
          _buildHoldableButton(
            icon: Icons.remove,
            enabled: _customSeconds > 1,
            onStep: () {
              if (_customSeconds > 1) {
                setState(() => _customSeconds -= 1);
              }
            },
          ),
          const SizedBox(width: 12),
          // Time display
          Expanded(
            child: Text(
              display,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: AppColors.slate800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Plus button
          _buildHoldableButton(
            icon: Icons.add,
            enabled: _customSeconds < 600,
            onStep: () {
              if (_customSeconds < 600) {
                setState(() => _customSeconds += 1);
              }
            },
          ),
          const SizedBox(width: 12),
          // Start button
          GestureDetector(
            onTap: () => _handleStart(timer, _customSeconds),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                AppL10n.t('start'),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHoldableButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onStep,
  }) {
    return GestureDetector(
      onTap: enabled ? onStep : null,
      onLongPressStart: enabled
          ? (_) {
              _holdTimer?.cancel();
              _holdTimer =
                  Timer.periodic(const Duration(milliseconds: 80), (_) {
                onStep();
              });
            }
          : null,
      onLongPressEnd: (_) {
        _holdTimer?.cancel();
        _holdTimer = null;
      },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.backgroundLight,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.white,
              offset: const Offset(-2, -2),
              blurRadius: 4,
            ),
            BoxShadow(
              color: const Color(0xFFD1C4C4),
              offset: const Offset(2, 2),
              blurRadius: 4,
            ),
          ],
        ),
        child: Icon(
          icon,
          color: enabled ? AppColors.primary : AppColors.slate300,
          size: 20,
        ),
      ),
    );
  }

  void _handleStart(TimerProvider timer, int seconds) {
    timer.setTarget(seconds);
    timer.start();
  }

  Future<void> _handleStop(TimerProvider timer) async {
    final result = timer.stop();
    // Save log and wait for it to complete before reset
    await DatabaseService.saveTimerLog(TimerLog(
      timestamp: DateTime.now().toIso8601String(),
      targetTime: result['targetTime']!,
      actualTime: result['actualTime']!,
      diff: result['diff']!,
      noodleName: 'カップ麺',
    ));
    timer.reset();
  }
}
