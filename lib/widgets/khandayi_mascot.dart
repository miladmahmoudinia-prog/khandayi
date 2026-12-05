import 'package:flutter/material.dart';

enum KhanDayiMood { welcome, celebrate, clue, unlock }

/// Expressive, animated Khan-Dayi character banner that appears with
/// speech bubbles and bounce reactions across the game.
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

class _KhanDayiMascotState extends State<KhanDayiMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: -3.0, end: 3.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Color get _accentColor {
    switch (widget.mood) {
      case KhanDayiMood.celebrate:
        return const Color(0xFFF59E0B);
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
    final avatarSize = widget.compact ? 56.0 : 76.0;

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
            AnimatedBuilder(
              animation: _floatAnim,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, _floatAnim.value),
                child: child,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: avatarSize,
                    height: avatarSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: _accentColor, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: _accentColor.withValues(alpha: 0.4),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/khandayi_action.webp',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -2,
                    left: -2,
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
            ),
            const SizedBox(width: 12),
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
