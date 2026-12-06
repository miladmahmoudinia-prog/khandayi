import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/game_models.dart';
import '../utils/persian_digits.dart';
import '../widgets/khandayi_mascot.dart';

class ChapterCompleteScreen extends StatefulWidget {
  final Chapter completedChapter;
  final Chapter? nextChapter;
  final int levelRewardCoins;
  final int chapterBonusCoins;
  final int chapterBonusKeys;
  final bool chapterRewardNewlyClaimed;
  final int nextLevelId;

  const ChapterCompleteScreen({
    super.key,
    required this.completedChapter,
    required this.nextChapter,
    required this.levelRewardCoins,
    required this.chapterBonusCoins,
    required this.chapterBonusKeys,
    required this.chapterRewardNewlyClaimed,
    required this.nextLevelId,
  });

  @override
  State<ChapterCompleteScreen> createState() => _ChapterCompleteScreenState();
}

class _ChapterCompleteScreenState extends State<ChapterCompleteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
    _confettiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFinal = widget.nextChapter == null;
    final bgAsset = widget.nextChapter?.background ?? widget.completedChapter.background;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(bgAsset, fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF071A26).withValues(alpha: 0.78),
                    const Color(0xFF0B2536).withValues(alpha: 0.88),
                    const Color(0xFF06131C).withValues(alpha: 0.96),
                  ],
                ),
              ),
            ),
            // Animated celebratory confetti & sparkles
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _confettiCtrl,
                builder: (_, __) => CustomPaint(
                  painter: _CelebrationConfettiPainter(_confettiCtrl.value),
                ),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  children: [
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFF59E0B).withValues(alpha: 0.45),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Text(
                        isFinal
                            ? '🏆 افتخار بزرگ خان‌دایی'
                            : '✨ پایان فصل ${widget.completedChapter.id.fa} ✨',
                        style: const TextStyle(
                          color: Color(0xFF1E293B),
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isFinal
                          ? 'همه ۵ فصل کامل شد!'
                          : 'فصل «${widget.completedChapter.title}» تموم شد!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFDE68A),
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isFinal
                          ? 'دمت گرم استاد! هر ۱۰۰ مرحله‌ی خان‌دایی رو با موفقیت فتح کردی.'
                          : 'عالی بودی! همه ۲۰ مرحله‌ی این فصل رو با موفقیت پشت سر گذاشتی.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Celebrating Khan-Dayi
                    const AnimatedKhanDayiAvatar(
                      size: 132,
                      mood: KhanDayiMood.celebrate,
                      accentColor: Color(0xFFFBBF24),
                      showSparkles: true,
                    ),
                    const SizedBox(height: 10),

                    // Special Chapter Reward Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [
                            const Color(0xFF133A4F).withValues(alpha: 0.92),
                            const Color(0xFF0C2333).withValues(alpha: 0.95),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.75),
                          width: 1.8,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFF59E0B).withValues(alpha: 0.18),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            '🎁 جایزه ویژه تکمیل فصل',
                            style: TextStyle(
                              color: Color(0xFFFBBF24),
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (widget.chapterRewardNewlyClaimed)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _rewardChip(
                                  icon: Icons.monetization_on_rounded,
                                  iconColor: const Color(0xFFFBBF24),
                                  label:
                                      '\u2066+${(widget.chapterBonusCoins + widget.levelRewardCoins).fa}\u2069 سکه',
                                  sublabel:
                                      '${widget.chapterBonusCoins.fa} پاداش فصل + ${widget.levelRewardCoins.fa} پاداش مرحله',
                                ),
                                const SizedBox(width: 12),
                                _rewardChip(
                                  icon: Icons.vpn_key_rounded,
                                  iconColor: const Color(0xFFC084FC),
                                  label: '\u2066+${widget.chapterBonusKeys.fa}\u2069 کلید',
                                  sublabel: 'برای عمارت خان‌دایی',
                                ),
                              ],
                            )
                          else
                            Column(
                              children: [
                                _rewardChip(
                                  icon: Icons.monetization_on_rounded,
                                  iconColor: const Color(0xFFFBBF24),
                                  label: '\u2066+${widget.levelRewardCoins.fa}\u2069 سکه',
                                  sublabel: 'جایزه تکرار مرحله',
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'جایزه ویژه این فصل قبلاً دریافت شده است',
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),

                    if (!isFinal) ...[
                      const SizedBox(height: 16),
                      // Next Chapter Preview Card
                      Container(
                        width: double.infinity,
                        height: 114,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF2EC4B6).withValues(alpha: 0.7),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.4),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              widget.nextChapter!.background,
                              fit: BoxFit.cover,
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerRight,
                                  end: Alignment.centerLeft,
                                  colors: [
                                    const Color(0xFF071A26).withValues(alpha: 0.90),
                                    const Color(0xFF071A26).withValues(alpha: 0.55),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 2.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF2EC4B6)
                                                .withValues(alpha: 0.25),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: const Color(0xFF2EC4B6),
                                            ),
                                          ),
                                          child: Text(
                                            'فصل بعدی باز شد • مرحله ${widget.nextLevelId.fa}',
                                            style: const TextStyle(
                                              color: Color(0xFF99F6E4),
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'فصل ${widget.nextChapter!.id.fa}: ${widget.nextChapter!.title}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 17,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          widget.nextChapter!.subtitle,
                                          style: const TextStyle(
                                            color: Color(0xFFFDE68A),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.auto_awesome_rounded,
                                    color: Color(0xFFFBBF24),
                                    size: 32,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 22),

                    // Primary CTA button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          HapticFeedback.mediumImpact();
                          Navigator.of(context).pop(!isFinal);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF59E0B),
                          foregroundColor: const Color(0xFF1E293B),
                          elevation: 8,
                          shadowColor:
                              const Color(0xFFF59E0B).withValues(alpha: 0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        icon: Icon(
                          isFinal
                              ? Icons.home_rounded
                              : Icons.arrow_circle_left_rounded,
                          size: 24,
                        ),
                        label: Text(
                          isFinal
                              ? 'بازگشت به خانه'
                              : 'بریم فصل ${widget.nextChapter!.id.fa} (${widget.nextChapter!.title})',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    if (!isFinal) ...[
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text(
                          'بازگشت به نقشه فصل‌ها',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rewardChip({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String sublabel,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 26),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sublabel,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CelebrationConfettiPainter extends CustomPainter {
  final double progress;
  _CelebrationConfettiPainter(this.progress);

  static const _colors = [
    Color(0xFFFBBF24),
    Color(0xFF2EC4B6),
    Color(0xFFF472B6),
    Color(0xFF38BDF8),
    Color(0xFFA855F7),
    Color(0xFFFDE68A),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 36; i++) {
      final seed = i * 37.3;
      final xBase = ((seed * 19.7) % 100) / 100.0 * size.width;
      final speed = 0.65 + (i % 5) * 0.14;
      final yNorm = ((progress * speed) + (seed % 1.0)) % 1.0;
      final y = yNorm * (size.height + 40) - 20;
      final x = xBase + math.sin(progress * math.pi * 4 + seed) * 18;
      final rot = progress * math.pi * 6 + seed;

      paint.color = _colors[i % _colors.length].withValues(alpha: 0.55);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rot);
      if (i % 3 == 0) {
        canvas.drawCircle(Offset.zero, 3.5, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 8, height: 4.5),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
