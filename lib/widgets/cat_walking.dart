import 'package:flutter/material.dart';

/// Cat walking with paw print trail
class CatWalking extends StatefulWidget {
  final double progress; // 0.0 - 1.0, how far the paws should reach

  const CatWalking({super.key, this.progress = 0.0});

  @override
  State<CatWalking> createState() => _CatWalkingState();
}

class _CatWalkingState extends State<CatWalking>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _positionAnimation;
  bool _facingRight = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _positionAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _facingRight = false);
        _controller.reverse();
      } else if (status == AnimationStatus.dismissed) {
        setState(() => _facingRight = true);
        _controller.forward();
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: AnimatedBuilder(
        animation: _positionAnimation,
        builder: (context, child) {
          return LayoutBuilder(builder: (context, constraints) {
            final w = constraints.maxWidth;
            final catW = 64.0;
            final maxX = w - catW;
            final x = _positionAnimation.value * maxX;

            // Generate paw prints along the cat's current path
            final pawCount = 8;
            final pawPrints = <Widget>[];
            for (int i = 0; i < pawCount; i++) {
              final pawProgress = i / (pawCount - 1);
              // Only show paws behind the cat
              final catProgress = _positionAnimation.value;
              final showPaw = _facingRight
                  ? pawProgress < catProgress
                  : pawProgress > catProgress;
              if (!showPaw) continue;

              final px = pawProgress * maxX + catW / 2 - 8;
              final py = i.isEven ? 2.0 : 18.0; // zigzag
              final opacity = (1.0 - (catProgress - pawProgress).abs() * 2)
                  .clamp(0.15, 0.6);

              pawPrints.add(
                Positioned(
                  left: px,
                  top: py,
                  child: Opacity(
                    opacity: opacity,
                    child: _buildPawPrint(),
                  ),
                ),
              );
            }

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Paw prints
                ...pawPrints,
                // Cat
                Positioned(
                  left: x,
                  bottom: 0,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: _facingRight
                        ? Matrix4.identity()
                        : (Matrix4.identity()..setEntry(0, 0, -1.0)),
                    child: _buildCat(),
                  ),
                ),
              ],
            );
          });
        },
      ),
    );
  }

  Widget _buildPawPrint() {
    return SizedBox(
      width: 16,
      height: 20,
      child: CustomPaint(painter: _PawPrintPainter()),
    );
  }

  Widget _buildCat() {
    return SizedBox(
      width: 64,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Body
          Positioned(
            bottom: 8,
            child: Container(
              width: 40,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFFFB74D),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          // Head
          Positioned(
            top: 6,
            child: Container(
              width: 32,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFFFFB74D),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Stack(
                children: [
                  // Left ear
                  Positioned(
                    top: -5, left: 2,
                    child: Transform.rotate(
                      angle: -0.3,
                      child: Container(
                        width: 10, height: 14,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB74D),
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(7)),
                        ),
                      ),
                    ),
                  ),
                  // Right ear
                  Positioned(
                    top: -5, right: 2,
                    child: Transform.rotate(
                      angle: 0.3,
                      child: Container(
                        width: 10, height: 14,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB74D),
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(7)),
                        ),
                      ),
                    ),
                  ),
                  // Eyes
                  Positioned(
                    top: 12, left: 6,
                    child: Container(
                      width: 5, height: 5,
                      decoration: const BoxDecoration(
                          color: Color(0xFF3E2723), shape: BoxShape.circle),
                    ),
                  ),
                  Positioned(
                    top: 12, right: 6,
                    child: Container(
                      width: 5, height: 5,
                      decoration: const BoxDecoration(
                          color: Color(0xFF3E2723), shape: BoxShape.circle),
                    ),
                  ),
                  // Nose
                  Positioned(
                    top: 18, left: 12,
                    child: Container(
                      width: 7, height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF8A80),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Tail
          Positioned(
            bottom: 16, right: 0,
            child: Container(
              width: 24, height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFFFFB74D),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          // Legs
          Positioned(bottom: 0, left: 14, child: _buildLeg()),
          Positioned(bottom: 0, right: 14, child: _buildLeg()),
        ],
      ),
    );
  }

  Widget _buildLeg() {
    return Container(
      width: 7, height: 12,
      decoration: BoxDecoration(
        color: const Color(0xFFFFB74D),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _PawPrintPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFFFB6C1);
    final cx = size.width / 2;
    final cy = size.height / 2 + 2;

    // Main pad
    canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy + 2), width: 8, height: 6),
        paint);
    // Toe pads
    canvas.drawCircle(Offset(cx - 3, cy - 4), 2.2, paint);
    canvas.drawCircle(Offset(cx + 3, cy - 4), 2.2, paint);
    canvas.drawCircle(Offset(cx - 5, cy - 1), 2.0, paint);
    canvas.drawCircle(Offset(cx + 5, cy - 1), 2.0, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
