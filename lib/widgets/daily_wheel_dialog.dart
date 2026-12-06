import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/game_storage.dart';
import 'game_animations.dart';
import 'khandayi_mascot.dart';
import '../utils/persian_digits.dart';

class WheelReward {
  final String label;
  final int coins;
  final int keys;
  final Color color;

  const WheelReward({
    required this.label,
    this.coins = 0,
    this.keys = 0,
    required this.color,
  });

  bool get isKey => keys > 0;
}

class DailyWheelResult {
  final int totalCoinsWon;
  final int totalKeysWon;

  const DailyWheelResult({
    required this.totalCoinsWon,
    required this.totalKeysWon,
  });
}

/// Interactive physics-based 8-slice Daily Spin Wheel:
/// - 1 free spin per day
/// - Up to 2 extra spins per day via rewarded ad (ready for Tapsell / AdMob SDK)
class DailyWheelDialog extends StatefulWidget {
  final GameStorage storage;

  const DailyWheelDialog({super.key, required this.storage});

  static Future<DailyWheelResult?> show(
    BuildContext context, {
    required GameStorage storage,
  }) {
    return showDialog<DailyWheelResult>(
      context: context,
      barrierDismissible: true,
      builder: (_) => DailyWheelDialog(storage: storage),
    );
  }

  @override
  State<DailyWheelDialog> createState() => _DailyWheelDialogState();
}

class _DailyWheelDialogState extends State<DailyWheelDialog>
    with TickerProviderStateMixin {
  static const List<WheelReward> _rewards = [
    WheelReward(label: '۲۵ سکه', coins: 25, color: Color(0xFF0F766E)),
    WheelReward(label: '۵۰ سکه', coins: 50, color: Color(0xFFD97706)),
    WheelReward(label: '۱ کلید 🔑', keys: 1, color: Color(0xFF7C3AED)),
    WheelReward(label: '۳۰ سکه', coins: 30, color: Color(0xFF1D4ED8)),
    WheelReward(label: '۱۰۰ سکه 🌟', coins: 100, color: Color(0xFFBE123C)),
    WheelReward(label: '۲۰ سکه', coins: 20, color: Color(0xFF047857)),
    WheelReward(label: '۷۵ سکه', coins: 75, color: Color(0xFFB45309)),
    WheelReward(label: '۴۰ سکه', coins: 40, color: Color(0xFF0369A1)),
  ];

  late final AnimationController _spinCtrl;
  late final AnimationController _lightsCtrl;
  late final AnimationController _pointerCtrl;

  double _currentAngle = 0;
  double _startAngle = 0;
  double _targetAngle = 0;
  int _lastSegmentIndex = -1;
  bool _isSpinning = false;
  bool _isLoadingAd = false;
  WheelReward? _lastWon;
  int _sessionCoinsWon = 0;
  int _sessionKeysWon = 0;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..addListener(_onSpinTick);

    _lightsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();

    _pointerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
    );
  }

  @override
  void dispose() {
    _spinCtrl.dispose();
    _lightsCtrl.dispose();
    _pointerCtrl.dispose();
    super.dispose();
  }

  void _onSpinTick() {
    final curved = Curves.easeOutQuart.transform(_spinCtrl.value);
    final angle = _startAngle + (_targetAngle - _startAngle) * curved;
    setState(() => _currentAngle = angle);

    final slice = (2 * math.pi) / _rewards.length;
    final seg = (angle / slice).floor();
    if (seg != _lastSegmentIndex) {
      _lastSegmentIndex = seg;
      HapticFeedback.selectionClick();
      _pointerCtrl.forward(from: 0).then((_) {
        if (mounted) _pointerCtrl.reverse();
      });
    }
  }

  Future<void> _spin({required bool isAdSpin}) async {
    if (_isSpinning || _isLoadingAd) return;

    if (isAdSpin) {
      if (widget.storage.remainingAdSpinsToday <= 0) return;
      final watched = await _showRewardedAdFlow();
      if (!watched || !mounted) return;
      final consumed = await widget.storage.consumeAdDailySpin();
      if (!consumed) return;
    } else {
      if (!widget.storage.hasFreeDailySpin) return;
      await widget.storage.consumeFreeDailySpin();
    }

    final rng = math.Random();
    final chosenIndex = rng.nextInt(_rewards.length);
    final slice = (2 * math.pi) / _rewards.length;
    final extraTurns = (5 + rng.nextInt(3)) * 2 * math.pi;

    // Pointer is at the top (-pi/2). Align chosenIndex center under pointer.
    final desiredMod = (2 * math.pi - (chosenIndex + 0.5) * slice) % (2 * math.pi);
    final currentMod = _currentAngle % (2 * math.pi);
    final delta = (desiredMod - currentMod + 2 * math.pi) % (2 * math.pi);

    setState(() {
      _isSpinning = true;
      _lastWon = null;
      _startAngle = _currentAngle;
      _targetAngle = _currentAngle + extraTurns + delta;
    });

    await _spinCtrl.forward(from: 0);
    if (!mounted) return;

    final reward = _rewards[chosenIndex];
    if (reward.coins > 0) {
      await widget.storage.addCoins(reward.coins);
      _sessionCoinsWon += reward.coins;
    }
    if (reward.keys > 0) {
      await widget.storage.addKeys(reward.keys);
      _sessionKeysWon += reward.keys;
    }

    HapticFeedback.heavyImpact();
    ConfettiBurstOverlay.show(context);

    setState(() {
      _isSpinning = false;
      _lastWon = reward;
    });
  }

  /// Placeholder hook ready for direct Tapsell / AdMob Rewarded Ad SDK wiring.
  Future<bool> _showRewardedAdFlow() async {
    setState(() => _isLoadingAd = true);
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const _RewardedAdPreviewDialog(),
    );
    if (mounted) setState(() => _isLoadingAd = false);
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final hasFree = widget.storage.hasFreeDailySpin;
    final adLeft = widget.storage.remainingAdSpinsToday;

    return PopScope(
      canPop: !_isSpinning,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF133850), Color(0xFF091E2D)],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: const Color(0xFFFBBF24).withValues(alpha: 0.8),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.28),
                blurRadius: 28,
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  children: [
                    AnimatedKhanDayiAvatar(
                      size: 48,
                      mood: _lastWon != null
                          ? KhanDayiMood.celebrate
                          : KhanDayiMood.welcome,
                      showSparkles: _lastWon != null,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'گردونه شانس روزانه',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFFBBF24),
                            ),
                          ),
                          Text(
                            '۱ چرخش رایگان + تا ۲ چرخش با تبلیغ',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _isSpinning
                          ? null
                          : () => Navigator.of(context).pop(
                                DailyWheelResult(
                                  totalCoinsWon: _sessionCoinsWon,
                                  totalKeysWon: _sessionKeysWon,
                                ),
                              ),
                      icon: const Icon(Icons.close_rounded, color: Colors.white70),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Wheel + Pointer
                SizedBox(
                  width: 268,
                  height: 268,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedBuilder(
                        animation: _lightsCtrl,
                        builder: (context, _) {
                          return CustomPaint(
                            size: const Size(268, 268),
                            painter: _WheelPainter(
                              rewards: _rewards,
                              angle: _currentAngle,
                              lightPhase: _lightsCtrl.value,
                            ),
                          );
                        },
                      ),
                      // Center Hub
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            colors: [Color(0xFFFEF08A), Color(0xFFD97706)],
                          ),
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black45,
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.star_rounded,
                          color: Color(0xFF1E293B),
                          size: 28,
                        ),
                      ),
                      // Top Spring Pointer
                      Positioned(
                        top: -10,
                        child: AnimatedBuilder(
                          animation: _pointerCtrl,
                          builder: (context, child) {
                            return Transform.rotate(
                              alignment: Alignment.topCenter,
                              angle: -_pointerCtrl.value * 0.32,
                              child: child,
                            );
                          },
                          child: const Icon(
                            Icons.arrow_drop_down_rounded,
                            size: 46,
                            color: Color(0xFFFEF08A),
                            shadows: [
                              Shadow(color: Colors.black87, blurRadius: 8),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Win Banner
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: _lastWon != null
                      ? Container(
                          key: ValueKey(_lastWon!.label),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B)
                                .withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFFBBF24)),
                          ),
                          child: Text(
                            '🎉 تبریک! ${_lastWon!.label} برنده شدی!',
                            style: const TextStyle(
                              color: Color(0xFFFEF08A),
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        )
                      : const SizedBox(height: 8),
                ),

                const SizedBox(height: 12),

                // Primary Action Button
                if (hasFree)
                  BouncyButton(
                    onTap: _isSpinning ? null : () => _spin(isAdSpin: false),
                    child: Container(
                      width: double.infinity,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFF59E0B)
                                .withValues(alpha: 0.45),
                            blurRadius: 14,
                          ),
                        ],
                      ),
                      child: Text(
                        _isSpinning ? 'در حال چرخش...' : 'چرخاندن رایگان 🎁',
                        style: const TextStyle(
                          color: Color(0xFF1E293B),
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  )
                else if (adLeft > 0)
                  BouncyButton(
                    onTap: _isSpinning ? null : () => _spin(isAdSpin: true),
                    child: Container(
                      width: double.infinity,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF10B981), Color(0xFF0F766E)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.play_circle_fill_rounded,
                              color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            _isSpinning
                                ? 'در حال چرخش...'
                                : 'چرخش اضافه با تبلیغ (${adLeft.fa} از ${GameStorage.maxAdSpinsPerDay.fa})',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'همه چرخش‌های امروزت تمام شد! فردا دوباره سر بزن 🌙',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  final List<WheelReward> rewards;
  final double angle;
  final double lightPhase;

  _WheelPainter({
    required this.rewards,
    required this.angle,
    required this.lightPhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;
    final wheelRadius = outerRadius - 14;

    // Outer wooden/gold rim
    final rimPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFF59E0B), Color(0xFF92400E)],
      ).createShader(Rect.fromCircle(center: center, radius: outerRadius));
    canvas.drawCircle(center, outerRadius, rimPaint);

    // Blinking rim lights
    const lightCount = 16;
    for (int i = 0; i < lightCount; i++) {
      final a = (i / lightCount) * 2 * math.pi;
      final isOn = ((i + (lightPhase * 2).floor()) % 2) == 0;
      final lx = center.dx + math.cos(a) * (outerRadius - 7);
      final ly = center.dy + math.sin(a) * (outerRadius - 7);
      canvas.drawCircle(
        Offset(lx, ly),
        3.6,
        Paint()
          ..color = isOn ? const Color(0xFFFEF08A) : const Color(0xFF78350F),
      );
    }

    // Rotating slices
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle - math.pi / 2);

    final sliceAngle = (2 * math.pi) / rewards.length;
    final rect = Rect.fromCircle(center: Offset.zero, radius: wheelRadius);

    for (int i = 0; i < rewards.length; i++) {
      final start = i * sliceAngle;
      final slicePaint = Paint()..color = rewards[i].color;
      canvas.drawArc(rect, start, sliceAngle, true, slicePaint);

      final borderPaint = Paint()
        ..color = const Color(0xFFFEF08A).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      canvas.drawArc(rect, start, sliceAngle, true, borderPaint);

      // Slice text
      canvas.save();
      canvas.rotate(start + sliceAngle / 2);
      final tp = TextPainter(
        text: TextSpan(
          text: rewards[i].label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            fontFamily: 'Vazirmatn',
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      tp.paint(canvas, Offset(wheelRadius * 0.42, -tp.height / 2));
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) =>
      oldDelegate.angle != angle || oldDelegate.lightPhase != lightPhase;
}

class _RewardedAdPreviewDialog extends StatefulWidget {
  const _RewardedAdPreviewDialog();

  @override
  State<_RewardedAdPreviewDialog> createState() =>
      _RewardedAdPreviewDialogState();
}

class _RewardedAdPreviewDialogState extends State<_RewardedAdPreviewDialog> {
  int _secondsLeft = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        if (mounted) Navigator.of(context).pop(true);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF0F2C3F),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'نمایش تبلیغ جایزه‌دار',
        style: TextStyle(color: Color(0xFFFBBF24), fontWeight: FontWeight.w800),
      ),
      content: Text(
        'در حال دریافت پاداش چرخش اضافه... (${_secondsLeft.fa} ثانیه)\n'
        '(آماده اتصال مستقیم به SDK تپسل / AdMob در نسخه انتشار)',
        style: const TextStyle(color: Colors.white70, height: 1.5),
      ),
    );
  }
}
