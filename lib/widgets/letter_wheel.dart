import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LetterWheel extends StatefulWidget {
  final List<String> letters;
  final ValueChanged<String> onSelectionChanged;
  final ValueChanged<String> onWordSubmitted;
  final VoidCallback onShuffle;
  final Color accentColor;
  final int chapterId;

  const LetterWheel({
    super.key,
    required this.letters,
    required this.onSelectionChanged,
    required this.onWordSubmitted,
    required this.onShuffle,
    required this.accentColor,
    this.chapterId = 1,
  });

  @override
  State<LetterWheel> createState() => _LetterWheelState();
}

class _LetterWheelState extends State<LetterWheel>
    with SingleTickerProviderStateMixin {
  final List<int> _selectedIndices = [];
  Offset? _currentDragPos;

  late final AnimationController _shuffleController;
  bool _hasShuffledMidway = false;

  static const double _wheelSize = 250;
  static const double _nodeRadius = 29;
  static const double _orbitRadius = 86;
  static const Offset _wheelCenter = Offset(_wheelSize / 2, _wheelSize / 2);

  @override
  void initState() {
    super.initState();
    _shuffleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 440),
    )..addListener(_onShuffleTick);
  }

  void _onShuffleTick() {
    if (!_hasShuffledMidway && _shuffleController.value >= 0.5) {
      _hasShuffledMidway = true;
      widget.onShuffle();
    }
  }

  void _triggerShuffle() {
    if (_shuffleController.isAnimating || _selectedIndices.isNotEmpty) return;
    HapticFeedback.mediumImpact();
    _hasShuffledMidway = false;
    _shuffleController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _shuffleController.removeListener(_onShuffleTick);
    _shuffleController.dispose();
    super.dispose();
  }

  Offset _nodeCenter(int index, int count) {
    final angle = (2 * math.pi * index / count) - (math.pi / 2);
    return Offset(
      _wheelCenter.dx + _orbitRadius * math.cos(angle),
      _wheelCenter.dy + _orbitRadius * math.sin(angle),
    );
  }

  int? _hitTestNode(Offset localPos) {
    final count = widget.letters.length;
    for (int i = 0; i < count; i++) {
      final c = _nodeCenter(i, count);
      if ((localPos - c).distance <= _nodeRadius + 6) {
        return i;
      }
    }
    return null;
  }

  String get _currentWord =>
      _selectedIndices.map((i) => widget.letters[i]).join();

  void _handleStart(Offset localPos) {
    if (_shuffleController.isAnimating) return;
    final hit = _hitTestNode(localPos);
    if (hit != null) {
      HapticFeedback.selectionClick();
      setState(() {
        _selectedIndices
          ..clear()
          ..add(hit);
        _currentDragPos = localPos;
      });
      widget.onSelectionChanged(_currentWord);
    }
  }

  void _handleUpdate(Offset localPos) {
    if (_shuffleController.isAnimating) return;
    if (_selectedIndices.isEmpty) {
      _handleStart(localPos);
      return;
    }
    setState(() {
      _currentDragPos = localPos;
    });
    final hit = _hitTestNode(localPos);
    if (hit == null) return;

    // Backtrack if user drags back onto the second-to-last node
    if (_selectedIndices.length >= 2 &&
        _selectedIndices[_selectedIndices.length - 2] == hit) {
      HapticFeedback.selectionClick();
      setState(() {
        _selectedIndices.removeLast();
      });
      widget.onSelectionChanged(_currentWord);
      return;
    }

    if (!_selectedIndices.contains(hit)) {
      HapticFeedback.lightImpact();
      setState(() {
        _selectedIndices.add(hit);
      });
      widget.onSelectionChanged(_currentWord);
    }
  }

  void _handleEnd() {
    if (_selectedIndices.isEmpty) return;
    final submitted = _currentWord;
    setState(() {
      _selectedIndices.clear();
      _currentDragPos = null;
    });
    widget.onSelectionChanged('');
    if (submitted.length >= 2) {
      widget.onWordSubmitted(submitted);
    }
  }

  Color _chapterThemeColor() {
    switch (widget.chapterId) {
      case 1:
        return const Color(0xFF2EC4B6); // حیاط خان‌دایی - فیروزه‌ای
      case 2:
        return const Color(0xFFF59E0B); // بازارچه قدیم - طلایی
      case 3:
        return const Color(0xFF10B981); // باغ بهارنارنج - زمردی
      case 4:
        return const Color(0xFF8B5CF6); // شب‌های کویر - بنفش لاجوردی
      case 5:
        return const Color(0xFFEC4899); // کاخ فیروزه - رزگلد شاهانه
      default:
        return widget.accentColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.letters.length;
    final baseCenters = List.generate(count, (i) => _nodeCenter(i, count));
    final themeColor = _chapterThemeColor();

    return SizedBox(
      width: _wheelSize,
      height: _wheelSize,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (d) => _handleStart(d.localPosition),
        onPanUpdate: (d) => _handleUpdate(d.localPosition),
        onPanEnd: (_) => _handleEnd(),
        onPanCancel: _handleEnd,
        child: AnimatedBuilder(
          animation: _shuffleController,
          builder: (context, _) {
            // Compute animated collapse-to-center & expand-out progress
            final t = _shuffleController.value;
            double pullToCenter = 0.0;
            if (t > 0.0 && t < 1.0) {
              if (t <= 0.5) {
                pullToCenter = Curves.easeInCubic.transform(t / 0.5);
              } else {
                pullToCenter =
                    1.0 - Curves.easeOutBack.transform((t - 0.5) / 0.5).clamp(0.0, 1.08);
              }
            }
            final shuffleScale = (1.0 - (pullToCenter.clamp(0.0, 1.0) * 0.28));

            return Stack(
              alignment: Alignment.center,
              children: [
                // Outer glassmorphic Persian medallion wheel with chapter-themed subtle pattern
                Container(
                  width: _wheelSize,
                  height: _wheelSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Color.lerp(const Color(0xFF0F2C3F), themeColor, 0.14)!
                            .withValues(alpha: 0.86),
                        const Color(0xFF091B28).withValues(alpha: 0.92),
                      ],
                    ),
                    border: Border.all(
                      color: Color.lerp(const Color(0xFFF59E0B), themeColor, 0.35)!
                          .withValues(alpha: 0.72),
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: CustomPaint(
                      size: const Size(_wheelSize, _wheelSize),
                      painter: _ChapterWheelPatternPainter(
                        chapterId: widget.chapterId,
                        themeColor: themeColor,
                      ),
                    ),
                  ),
                ),

                // Connection line painter
                CustomPaint(
                  size: const Size(_wheelSize, _wheelSize),
                  painter: _WheelLinePainter(
                    centers: baseCenters,
                    selectedIndices: _selectedIndices,
                    dragPosition: _currentDragPos,
                    lineColor: const Color(0xFFF59E0B),
                  ),
                ),

                // Center shuffle button (spins during shuffle)
                if (_selectedIndices.isEmpty)
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _triggerShuffle,
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Transform.rotate(
                          angle: t * math.pi,
                          child: const Icon(
                            Icons.shuffle_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),

                // Letter nodes (animate to center and back out on shuffle)
                for (int i = 0; i < count; i++)
                  Builder(
                    builder: (_) {
                      final pos = Offset.lerp(
                        baseCenters[i],
                        _wheelCenter,
                        pullToCenter,
                      )!;
                      final isSelected = _selectedIndices.contains(i);
                      return Positioned(
                        left: pos.dx - _nodeRadius,
                        top: pos.dy - _nodeRadius,
                        child: Transform.scale(
                          scale: shuffleScale,
                          child: AnimatedScale(
                            scale: isSelected ? 1.14 : 1.0,
                            duration: const Duration(milliseconds: 110),
                            child: Container(
                              width: _nodeRadius * 2,
                              height: _nodeRadius * 2,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: isSelected
                                      ? [
                                          const Color(0xFFFBBF24),
                                          const Color(0xFFD97706),
                                        ]
                                      : [
                                          const Color(0xFFFFFBEB),
                                          const Color(0xFFFEF3C7),
                                        ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isSelected
                                        ? const Color(0xFFF59E0B)
                                            .withValues(alpha: 0.65)
                                        : Colors.black.withValues(alpha: 0.35),
                                    blurRadius: isSelected ? 14 : 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFFD97706)
                                          .withValues(alpha: 0.45),
                                  width: 2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                widget.letters[i],
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF1E293B),
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Subtle, low-opacity Persian ornamental artwork tailored to each chapter
/// so the letter wheel looks rich while keeping letters crisp and readable.
class _ChapterWheelPatternPainter extends CustomPainter {
  final int chapterId;
  final Color themeColor;

  _ChapterWheelPatternPainter({
    required this.chapterId,
    required this.themeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final strokePaint = Paint()
      ..color = themeColor.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final softFillPaint = Paint()
      ..color = themeColor.withValues(alpha: 0.07)
      ..style = PaintingStyle.fill;

    final goldAccentPaint = Paint()
      ..color = const Color(0xFFFDE68A).withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    // Subtle outer ornamental ring for all chapters
    canvas.drawCircle(center, radius - 10, goldAccentPaint);

    switch (chapterId) {
      case 1:
        // حیاط خان‌دایی: 8-point turquoise tile rosette (شمسه) + fountain ripples
        canvas.drawCircle(center, radius * 0.42, strokePaint);
        canvas.drawCircle(center, radius * 0.68, strokePaint);
        _drawStarPolygon(canvas, center, radius * 0.86, radius * 0.56, 8, strokePaint);
        _drawStarPolygon(canvas, center, radius * 0.54, radius * 0.34, 8, softFillPaint);
        break;

      case 2:
        // بازارچه قدیم: Arched bazaar dome ribs & warm geometric lattice
        for (int i = 0; i < 12; i++) {
          final a = (2 * math.pi * i) / 12;
          final p1 = Offset(
            center.dx + radius * 0.28 * math.cos(a),
            center.dy + radius * 0.28 * math.sin(a),
          );
          final p2 = Offset(
            center.dx + (radius - 10) * math.cos(a),
            center.dy + (radius - 10) * math.sin(a),
          );
          canvas.drawLine(p1, p2, strokePaint);
        }
        // Scalloped bazaar arches around the inner rim
        for (int i = 0; i < 8; i++) {
          final a = (2 * math.pi * i) / 8;
          final archCenter = Offset(
            center.dx + radius * 0.62 * math.cos(a),
            center.dy + radius * 0.62 * math.sin(a),
          );
          canvas.drawCircle(archCenter, radius * 0.22, strokePaint);
        }
        canvas.drawCircle(center, radius * 0.45, softFillPaint);
        break;

      case 3:
        // باغ بهارنارنج: 8-petal Persian blossom mandala
        for (int i = 0; i < 8; i++) {
          final angle = (2 * math.pi * i) / 8;
          canvas.save();
          canvas.translate(center.dx, center.dy);
          canvas.rotate(angle);
          final petal = Path()
            ..moveTo(0, -radius * 0.22)
            ..quadraticBezierTo(radius * 0.22, -radius * 0.55, 0, -radius * 0.84)
            ..quadraticBezierTo(-radius * 0.22, -radius * 0.55, 0, -radius * 0.22)
            ..close();
          canvas.drawPath(petal, softFillPaint);
          canvas.drawPath(petal, strokePaint);
          canvas.restore();
        }
        break;

      case 4:
        // شب‌های کویر: Crescent moon, 4-point desert stars & subtle dune waves
        final moonCenter = Offset(center.dx - radius * 0.34, center.dy - radius * 0.32);
        final moonPath = Path()
          ..addOval(Rect.fromCircle(center: moonCenter, radius: 20));
        final cutPath = Path()
          ..addOval(Rect.fromCircle(
            center: Offset(moonCenter.dx + 8, moonCenter.dy - 4),
            radius: 17,
          ));
        final crescent = Path.combine(PathOperation.difference, moonPath, cutPath);
        canvas.drawPath(
          crescent,
          Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.16),
        );
        // Subtle 4-point stars
        final stars = [
          Offset(center.dx + radius * 0.42, center.dy - radius * 0.36),
          Offset(center.dx + radius * 0.52, center.dy + radius * 0.12),
          Offset(center.dx - radius * 0.48, center.dy + radius * 0.24),
          Offset(center.dx + radius * 0.08, center.dy - radius * 0.58),
        ];
        for (final s in stars) {
          _drawStarPolygon(canvas, s, 8, 2.5, 4, goldAccentPaint);
        }
        // Soft dune curves at bottom
        final dune = Path()
          ..moveTo(0, size.height * 0.72)
          ..quadraticBezierTo(
            size.width * 0.32,
            size.height * 0.58,
            size.width * 0.62,
            size.height * 0.70,
          )
          ..quadraticBezierTo(
            size.width * 0.82,
            size.height * 0.78,
            size.width,
            size.height * 0.66,
          )
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
        canvas.drawPath(dune, softFillPaint);
        canvas.drawPath(dune, strokePaint);
        break;

      case 5:
      default:
        // کاخ فیروزه: Royal 12-point Persian geometric star & diamond filigree
        _drawStarPolygon(canvas, center, radius * 0.88, radius * 0.62, 12, strokePaint);
        _drawStarPolygon(canvas, center, radius * 0.62, radius * 0.40, 12, goldAccentPaint);
        canvas.drawCircle(center, radius * 0.40, softFillPaint);
        break;
    }
  }

  void _drawStarPolygon(
    Canvas canvas,
    Offset center,
    double outerR,
    double innerR,
    int points,
    Paint paint,
  ) {
    final path = Path();
    final total = points * 2;
    for (int i = 0; i < total; i++) {
      final r = i.isEven ? outerR : innerR;
      final a = (math.pi * i / points) - (math.pi / 2);
      final pt = Offset(center.dx + r * math.cos(a), center.dy + r * math.sin(a));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChapterWheelPatternPainter oldDelegate) =>
      oldDelegate.chapterId != chapterId || oldDelegate.themeColor != themeColor;
}

class _WheelLinePainter extends CustomPainter {
  final List<Offset> centers;
  final List<int> selectedIndices;
  final Offset? dragPosition;
  final Color lineColor;

  _WheelLinePainter({
    required this.centers,
    required this.selectedIndices,
    required this.dragPosition,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (selectedIndices.isEmpty) return;

    final glowPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.35)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final mainPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    final first = centers[selectedIndices.first];
    path.moveTo(first.dx, first.dy);

    for (int i = 1; i < selectedIndices.length; i++) {
      final pt = centers[selectedIndices[i]];
      path.lineTo(pt.dx, pt.dy);
    }

    if (dragPosition != null) {
      path.lineTo(dragPosition!.dx, dragPosition!.dy);
    }

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, mainPaint);
  }

  @override
  bool shouldRepaint(covariant _WheelLinePainter oldDelegate) => true;
}
