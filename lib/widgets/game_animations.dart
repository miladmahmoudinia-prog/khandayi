import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/persian_digits.dart';

/// Smoothly animates coin/key count changes with a golden pop pulse.
class AnimatedCoinCounter extends StatefulWidget {
  final int value;
  final TextStyle? style;

  const AnimatedCoinCounter({
    super.key,
    required this.value,
    this.style,
  });

  @override
  State<AnimatedCoinCounter> createState() => _AnimatedCoinCounterState();
}

class _AnimatedCoinCounterState extends State<AnimatedCoinCounter>
    with SingleTickerProviderStateMixin {
  late int _oldValue;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _oldValue = widget.value;
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.24), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.24, end: 1.0), weight: 60),
    ]).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeOutCubic));
  }

  @override
  void didUpdateWidget(covariant AnimatedCoinCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _oldValue = oldWidget.value;
      _pulseCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(
          begin: _oldValue.toDouble(),
          end: widget.value.toDouble(),
        ),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        builder: (context, val, _) {
          return Text(
            val.round().fa,
            style: widget.style ??
                const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: Colors.white,
                ),
          );
        },
      ),
    );
  }
}

/// Spring-like bouncy button wrapper with tactile haptic feedback.
class BouncyButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  const BouncyButton({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.94,
  });

  @override
  State<BouncyButton> createState() => _BouncyButtonState();
}

class _BouncyButtonState extends State<BouncyButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: widget.onTap == null
          ? null
          : (_) {
              setState(() => _pressed = true);
              HapticFeedback.lightImpact();
            },
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Launches spinning golden coins flying along curved Bézier paths
/// from [from] to [to] (e.g. from the daily wheel to the top coin wallet).
class CoinFlyOverlay {
  static void show(
    BuildContext context, {
    required Offset from,
    required Offset to,
    int coinCount = 12,
    bool isKey = false,
  }) {
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _CoinFlyLayer(
        from: from,
        to: to,
        coinCount: coinCount,
        isKey: isKey,
        onComplete: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }
}

class _CoinFlyLayer extends StatefulWidget {
  final Offset from;
  final Offset to;
  final int coinCount;
  final bool isKey;
  final VoidCallback onComplete;

  const _CoinFlyLayer({
    required this.from,
    required this.to,
    required this.coinCount,
    required this.isKey,
    required this.onComplete,
  });

  @override
  State<_CoinFlyLayer> createState() => _CoinFlyLayerState();
}

class _CoinFlyLayerState extends State<_CoinFlyLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_CoinParticle> _particles;

  @override
  void initState() {
    super.initState();
    final rng = math.Random();
    _particles = List.generate(widget.coinCount, (i) {
      final angle = rng.nextDouble() * math.pi * 2;
      final spread = 36.0 + rng.nextDouble() * 72.0;
      final burstOffset = Offset(
        math.cos(angle) * spread,
        math.sin(angle) * spread,
      );
      final controlOffset = Offset(
        (widget.from.dx + widget.to.dx) / 2 + (rng.nextDouble() - 0.5) * 140,
        math.min(widget.from.dy, widget.to.dy) - 60 - rng.nextDouble() * 80,
      );
      return _CoinParticle(
        delay: (i / widget.coinCount) * 0.28,
        burstTarget: widget.from + burstOffset,
        controlPoint: controlOffset,
        spinSpeed: 4 + rng.nextDouble() * 5,
      );
    });

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onComplete();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Offset _quadraticBezier(Offset p0, Offset p1, Offset p2, double t) {
    final u = 1 - t;
    return Offset(
      u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx,
      u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy,
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          return Stack(
            children: _particles.map((p) {
              final rawT = ((_ctrl.value - p.delay) / (1.0 - p.delay))
                  .clamp(0.0, 1.0);
              if (rawT <= 0.0 || rawT >= 1.0) {
                return const SizedBox.shrink();
              }
              Offset pos;
              double scale;
              if (rawT < 0.25) {
                final bt = Curves.easeOutBack.transform(rawT / 0.25);
                pos = Offset.lerp(widget.from, p.burstTarget, bt)!;
                scale = 0.5 + 0.65 * (rawT / 0.25);
              } else {
                final ft = Curves.easeInOutCubic.transform((rawT - 0.25) / 0.75);
                pos = _quadraticBezier(
                  p.burstTarget,
                  p.controlPoint,
                  widget.to,
                  ft,
                );
                scale = 1.15 - 0.45 * ft;
              }
              final flip = math.cos(rawT * math.pi * p.spinSpeed);
              return Positioned(
                left: pos.dx - 14,
                top: pos.dy - 14,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..scale(scale * (0.35 + 0.65 * flip.abs()), scale),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: widget.isKey
                            ? const [Color(0xFFE9D5FF), Color(0xFFA855F7)]
                            : const [Color(0xFFFEF08A), Color(0xFFF59E0B)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (widget.isKey
                                  ? const Color(0xFFA855F7)
                                  : const Color(0xFFF59E0B))
                              .withValues(alpha: 0.65),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Icon(
                      widget.isKey
                          ? Icons.vpn_key_rounded
                          : Icons.monetization_on_rounded,
                      size: 18,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _CoinParticle {
  final double delay;
  final Offset burstTarget;
  final Offset controlPoint;
  final double spinSpeed;

  _CoinParticle({
    required this.delay,
    required this.burstTarget,
    required this.controlPoint,
    required this.spinSpeed,
  });
}

/// 60fps celebratory confetti burst overlay using CustomPainter.
class ConfettiBurstOverlay {
  static void show(BuildContext context, {Offset? origin}) {
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    final size = MediaQuery.of(context).size;
    final center = origin ?? Offset(size.width / 2, size.height * 0.42);

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ConfettiLayer(
        origin: center,
        onComplete: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }
}

class _ConfettiLayer extends StatefulWidget {
  final Offset origin;
  final VoidCallback onComplete;

  const _ConfettiLayer({required this.origin, required this.onComplete});

  @override
  State<_ConfettiLayer> createState() => _ConfettiLayerState();
}

class _ConfettiLayerState extends State<_ConfettiLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_ConfettiPiece> _pieces;

  static const _colors = [
    Color(0xFFFBBF24),
    Color(0xFF2EC4B6),
    Color(0xFFEF4444),
    Color(0xFFA855F7),
    Color(0xFF34D399),
    Color(0xFFF472B6),
  ];

  @override
  void initState() {
    super.initState();
    final rng = math.Random();
    _pieces = List.generate(48, (i) {
      final angle = -math.pi + rng.nextDouble() * math.pi * 2;
      final speed = 120 + rng.nextDouble() * 260;
      return _ConfettiPiece(
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed - 130,
        rotationSpeed: (rng.nextDouble() - 0.5) * 14,
        color: _colors[i % _colors.length],
        width: 6 + rng.nextDouble() * 6,
        height: 10 + rng.nextDouble() * 8,
      );
    });
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    )
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) widget.onComplete();
      })
      ..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          return CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _ConfettiPainter(
              origin: widget.origin,
              progress: _ctrl.value,
              pieces: _pieces,
            ),
          );
        },
      ),
    );
  }
}

class _ConfettiPiece {
  final double vx;
  final double vy;
  final double rotationSpeed;
  final Color color;
  final double width;
  final double height;

  _ConfettiPiece({
    required this.vx,
    required this.vy,
    required this.rotationSpeed,
    required this.color,
    required this.width,
    required this.height,
  });
}

class _ConfettiPainter extends CustomPainter {
  final Offset origin;
  final double progress;
  final List<_ConfettiPiece> pieces;

  _ConfettiPainter({
    required this.origin,
    required this.progress,
    required this.pieces,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 1.45;
    final opacity = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);
    const gravity = 460.0;

    for (final p in pieces) {
      final x = origin.dx + p.vx * t * (1 - 0.25 * progress);
      final y = origin.dy + p.vy * t + 0.5 * gravity * t * t;
      final paint = Paint()..color = p.color.withValues(alpha: opacity);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotationSpeed * t);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.width,
            height: p.height,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
