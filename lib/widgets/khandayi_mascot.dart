import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum KhanDayiMood { welcome, celebrate, clue, unlock, coins }

/// Standalone animated Khan-Dayi character with transparent background
/// and distinct illustrated poses per mood:
/// - welcome: waving hello
/// - celebrate: thumbs up + raised fist in victory
/// - coins: holding a handful of gold coins
/// - clue: thinking hand-on-chin & pointing up
/// - unlock: mystical aura + clue/welcome pose
class AnimatedKhanDayiAvatar extends StatefulWidget {
  final double size;
  final Color accentColor;
  final KhanDayiMood mood;
  final VoidCallback? onTap;
  final bool showSparkles;

  const AnimatedKhanDayiAvatar({
    super.key,
    this.size = 128,
    this.accentColor = const Color(0xFFFBBF24),
    this.mood = KhanDayiMood.welcome,
    this.onTap,
    this.showSparkles = true,
  });

  @override
  State<AnimatedKhanDayiAvatar> createState() => _AnimatedKhanDayiAvatarState();
}

class _AnimatedKhanDayiAvatarState extends State<AnimatedKhanDayiAvatar>
    with TickerProviderStateMixin {
  late final AnimationController _idleCtrl;
  late final AnimationController _bounceCtrl;
  bool _tapCelebrating = false;
  Timer? _tapTimer;

  @override
  void initState() {
    super.initState();
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
  }

  @override
  void dispose() {
    _tapTimer?.cancel();
    _idleCtrl.dispose();
    _bounceCtrl.dispose();
    super.dispose();
  }

  String _assetForMood(KhanDayiMood mood) {
    switch (mood) {
      case KhanDayiMood.celebrate:
        return 'assets/images/khandayi_celebrate.png';
      case KhanDayiMood.coins:
        return 'assets/images/khandayi_coins.png';
      case KhanDayiMood.clue:
      case KhanDayiMood.unlock:
        return 'assets/images/khandayi_clue.png';
      case KhanDayiMood.welcome:
        return 'assets/images/khandayi_welcome.png';
    }
  }

  void _handleTap() {
    HapticFeedback.selectionClick();
    _bounceCtrl.forward(from: 0);
    _tapTimer?.cancel();
    setState(() => _tapCelebrating = true);
    _tapTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _tapCelebrating = false);
    });
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final activeMood =
        _tapCelebrating ? KhanDayiMood.celebrate : widget.mood;
    final assetPath = _assetForMood(activeMood);

    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_idleCtrl, _bounceCtrl]),
        builder: (context, child) {
          final t = _idleCtrl.value * math.pi * 2;
          double floatY;
          double tilt;
          double breathX;
          double breathY;
          double glow;

          switch (activeMood) {
            case KhanDayiMood.celebrate:
              floatY = -math.sin(t * 2).abs() * 7.0;
              tilt = math.sin(t * 2) * 0.055;
              breathX = 1.0 + math.sin(t * 2) * 0.035;
              breathY = 1.0 - math.sin(t * 2) * 0.035;
              glow = 0.42 + (math.sin(t * 2) + 1) * 0.16;
            case KhanDayiMood.coins:
              floatY = math.sin(t) * 3.5;
              tilt = math.sin(t * 0.7) * 0.03;
              breathX = 1.0 + math.sin(t) * 0.02;
              breathY = 1.0 - math.sin(t) * 0.02;
              glow = 0.40 + (math.sin(t * 1.5) + 1) * 0.14;
            case KhanDayiMood.clue:
              floatY = math.sin(t) * 2.0;
              tilt = 0.03 + math.sin(t) * 0.025;
              breathX = 1.0 + math.sin(t) * 0.015;
              breathY = 1.0 - math.sin(t) * 0.015;
              glow = 0.30 + (math.sin(t) + 1) * 0.12;
            case KhanDayiMood.unlock:
              floatY = math.sin(t * 1.4) * 5.0;
              tilt = math.sin(t) * 0.035;
              breathX = 1.0 + math.sin(t * 1.4) * 0.025;
              breathY = 1.0 + math.sin(t * 1.4) * 0.025;
              glow = 0.45 + (math.sin(t * 2) + 1) * 0.18;
            case KhanDayiMood.welcome:
              floatY = math.sin(t) * 3.0;
              tilt = math.sin(t * 0.5) * 0.025;
              breathX = 1.0 + math.sin(t) * 0.018;
              breathY = 1.0 - math.sin(t) * 0.018;
              glow = 0.30 + (math.sin(t) + 1) * 0.12;
          }

          final bt = _bounceCtrl.value;
          final bounceScale = bt == 0
              ? 1.0
              : 1.0 + math.sin(bt * math.pi) * 0.12 * (1 - bt * 0.4);

          return Transform.translate(
            offset: Offset(0, floatY),
            child: Transform.rotate(
              angle: tilt,
              child: Transform.scale(
                scaleX: breathX * bounceScale,
                scaleY: breathY * bounceScale,
                child: SizedBox(
                  width: widget.size,
                  height: widget.size,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      // Soft transparent radial aura behind the character (no white box!)
                      Container(
                        width: widget.size * 0.78,
                        height: widget.size * 0.78,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: widget.accentColor.withValues(alpha: glow),
                              blurRadius: widget.size * 0.32,
                              spreadRadius: widget.size * 0.04,
                            ),
                          ],
                        ),
                      ),
                      // Smooth pose switcher
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        switchInCurve: Curves.easeOutBack,
                        switchOutCurve: Curves.easeIn,
                        child: Image.asset(
                          assetPath,
                          key: ValueKey(assetPath),
                          width: widget.size,
                          height: widget.size,
                          fit: BoxFit.contain,
                        ),
                      ),
                      if (widget.showSparkles)
                        Positioned(
                          top: 2,
                          right: 4,
                          child: Opacity(
                            opacity:
                                (0.4 + 0.6 * math.sin(t).abs()).clamp(0, 1),
                            child: Icon(
                              Icons.auto_awesome_rounded,
                              size: widget.size * 0.18,
                              color: const Color(0xFFFEF08A),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Expressive, animated Khan-Dayi character banner that appears with
/// speech bubbles and pose reactions across the game.
class KhanDayiMascot extends StatefulWidget {
  final String message;
  final String? title;
  final KhanDayiMood mood;
  final VoidCallback? onTap;
  final bool compact;

  const KhanDayiMascot({
    super.key,
    required this.message,
    this.title,
    this.mood = KhanDayiMood.welcome,
    this.onTap,
    this.compact = false,
  });

  @override
  State<KhanDayiMascot> createState() => _KhanDayiMascotState();
}

class _KhanDayiMascotState extends State<KhanDayiMascot> {
  Color get _accentColor {
    switch (widget.mood) {
      case KhanDayiMood.celebrate:
        return const Color(0xFFF59E0B);
      case KhanDayiMood.coins:
        return const Color(0xFFFBBF24);
      case KhanDayiMood.clue:
        return const Color(0xFF2EC4B6);
      case KhanDayiMood.unlock:
        return const Color(0xFFA855F7);
      case KhanDayiMood.welcome:
        return const Color(0xFFFBBF24);
    }
  }

  IconData get _badgeIcon {
    switch (widget.mood) {
      case KhanDayiMood.celebrate:
        return Icons.auto_awesome_rounded;
      case KhanDayiMood.coins:
        return Icons.monetization_on_rounded;
      case KhanDayiMood.clue:
        return Icons.tips_and_updates_rounded;
      case KhanDayiMood.unlock:
        return Icons.vpn_key_rounded;
      case KhanDayiMood.welcome:
        return Icons.waving_hand_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatarSize = widget.compact ? 64.0 : 86.0;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: EdgeInsets.all(widget.compact ? 10 : 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              const Color(0xFF0F2C3F).withValues(alpha: 0.94),
              const Color(0xFF0B2536).withValues(alpha: 0.94),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _accentColor.withValues(alpha: 0.7),
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color: _accentColor.withValues(alpha: 0.22),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedKhanDayiAvatar(
                  size: avatarSize,
                  accentColor: _accentColor,
                  mood: widget.mood,
                  onTap: widget.onTap,
                  showSparkles: !widget.compact,
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _accentColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF0B2536),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      _badgeIcon,
                      size: 13,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.title != null)
                    Text(
                      widget.title!,
                      style: TextStyle(
                        color: _accentColor,
                        fontWeight: FontWeight.w800,
                        fontSize: widget.compact ? 12 : 13,
                      ),
                    ),
                  Text(
                    widget.message,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: widget.compact ? 12.5 : 13.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
