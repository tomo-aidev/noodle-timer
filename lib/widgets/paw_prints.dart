import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Paw print icons marching left to right, looping while timer runs
class PawPrints extends StatefulWidget {
  final bool isRunning;

  const PawPrints({super.key, this.isRunning = false});

  @override
  State<PawPrints> createState() => _PawPrintsState();
}

class _PawPrintsState extends State<PawPrints> {
  static const int _maxPaws = 10;
  int _currentPaw = 0; // 0.._maxPaws, how many paws are visible
  Timer? _timer;

  @override
  void didUpdateWidget(PawPrints oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRunning && !oldWidget.isRunning) {
      _startAnimation();
    } else if (!widget.isRunning && oldWidget.isRunning) {
      _stopAnimation();
    }
  }

  void _startAnimation() {
    _currentPaw = 0;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _currentPaw++;
        if (_currentPaw > _maxPaws) {
          // Reset — loop from left
          _currentPaw = 0;
        }
      });
    });
  }

  void _stopAnimation() {
    _timer?.cancel();
    _timer = null;
    setState(() => _currentPaw = 0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: LayoutBuilder(builder: (context, constraints) {
        final w = constraints.maxWidth;
        final spacing = w / (_maxPaws + 1);

        return Stack(
          clipBehavior: Clip.none,
          children: List.generate(_currentPaw, (i) {
            final x = spacing * (i + 1) - 14;
            final y = i.isEven ? 2.0 : 20.0;
            // Newer paws are more opaque
            final age = _currentPaw - 1 - i;
            final opacity = (1.0 - age * 0.08).clamp(0.3, 1.0);

            return Positioned(
              left: x,
              top: y,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 400),
                opacity: opacity,
                child: Transform.rotate(
                  angle: math.pi / 2,
                  child: const Icon(
                    Icons.pets,
                    size: 26,
                    color: Color(0xFF5C5C5C),
                  ),
                ),
              ),
            );
          }),
        );
      }),
    );
  }
}
