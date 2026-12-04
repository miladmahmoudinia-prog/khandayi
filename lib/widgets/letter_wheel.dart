import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LetterWheel extends StatefulWidget {
  final List<String> letters;
  final ValueChanged<String> onSelectionChanged;
  final ValueChanged<String> onWordSubmitted;
  final VoidCallback onShuffle;
  final Color accentColor;

  const LetterWheel({
    super.key,
    required this.letters,
    required this.onSelectionChanged,
    required this.onWordSubmitted,
    required this.onShuffle,
    required this.accentColor,
  });

  @override
  State<LetterWheel> createState() => _LetterWheelState();
}

class _LetterWheelState extends State<LetterWheel> {
  final List<int> _selectedIndices = [];
  Offset? _currentDragPos;

  static const double _wheelSize = 250;
  static const double _nodeRadius = 29;
  static const double _orbitRadius = 86;

  Offset _nodeCenter(int index, int count) {
    final angle = (2 * math.pi * index / count) - (math.pi / 2);
    const center = Offset(_wheelSize / 2, _wheelSize / 2);
    return Offset(
      center.dx + _orbitRadius * math.cos(angle),
      center.dy + _orbitRadius * math.sin(angle),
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

  @override
  Widget build(BuildContext context) {
    final count = widget.letters.length;
    final centers = List.generate(count, (i) => _nodeCenter(i, count));

    return SizedBox(
      width: _wheelSize,
      height: _wheelSize,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (d) => _handleStart(d.localPosition),
        onPanUpdate: (d) => _handleUpdate(d.localPosition),
        onPanEnd: (_) => _handleEnd(),
        onPanCancel: _handleEnd,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer glassmorphic Persian medallion wheel
            Container(
              width: _wheelSize,
              height: _wheelSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF0F2C3F).withValues(alpha: 0.82),
                    const Color(0xFF091B28).withValues(alpha: 0.90),
                  ],
                ),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.65),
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
            ),

            // Connection line painter
            CustomPaint(
              size: const Size(_wheelSize, _wheelSize),
              painter: _WheelLinePainter(
                centers: centers,
                selectedIndices: _selectedIndices,
                dragPosition: _currentDragPos,
                lineColor: const Color(0xFFF59E0B),
              ),
            ),

            // Center shuffle button
            if (_selectedIndices.isEmpty)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    widget.onShuffle();
                  },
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
                    child: const Icon(
                      Icons.shuffle_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),

            // Letter nodes
            for (int i = 0; i < count; i++)
              Positioned(
                left: centers[i].dx - _nodeRadius,
                top: centers[i].dy - _nodeRadius,
                child: AnimatedScale(
                  scale: _selectedIndices.contains(i) ? 1.14 : 1.0,
                  duration: const Duration(milliseconds: 110),
                  child: Container(
                    width: _nodeRadius * 2,
                    height: _nodeRadius * 2,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: _selectedIndices.contains(i)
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
                          color: _selectedIndices.contains(i)
                              ? const Color(0xFFF59E0B).withValues(alpha: 0.65)
                              : Colors.black.withValues(alpha: 0.35),
                          blurRadius: _selectedIndices.contains(i) ? 14 : 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      border: Border.all(
                        color: _selectedIndices.contains(i)
                            ? Colors.white
                            : const Color(0xFFD97706).withValues(alpha: 0.45),
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      widget.letters[i],
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: _selectedIndices.contains(i)
                            ? Colors.white
                            : const Color(0xFF1E293B),
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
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
