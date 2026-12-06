import 'dart:ui';

import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../models/minigame_models.dart';
import '../services/game_storage.dart';
import '../widgets/coin_shop_sheet.dart';
import '../widgets/daily_wheel_dialog.dart';
import '../widgets/game_animations.dart';
import '../widgets/khandayi_mascot.dart';
import 'chapters_screen.dart';
import 'game_screen.dart';
import 'mansion_hub_screen.dart';
import '../utils/persian_digits.dart';

class HomeScreen extends StatefulWidget {
  final GameDataBundle bundle;
  final GameStorage storage;

  const HomeScreen({
    super.key,
    required this.bundle,
    required this.storage,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey _coinBadgeKey = GlobalKey();
  final GlobalKey _keyBadgeKey = GlobalKey();

  void _refresh() => setState(() {});

  Offset _centerOf(GlobalKey key, Offset fallback) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return fallback;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  Future<void> _openLevel(int levelId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameScreen(
          bundle: widget.bundle,
          storage: widget.storage,
          initialLevelId: levelId,
        ),
      ),
    );
    _refresh();
  }

  Future<void> _openChapters() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChaptersScreen(
          bundle: widget.bundle,
          storage: widget.storage,
        ),
      ),
    );
    _refresh();
  }

  Future<void> _openMansion() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MansionHubScreen(storage: widget.storage),
      ),
    );
    _refresh();
  }

  Future<void> _claimDaily() async {
    final result = await DailyWheelDialog.show(
      context,
      storage: widget.storage,
    );
    if (!mounted) return;
    _refresh();
    if (result != null &&
        (result.totalCoinsWon > 0 || result.totalKeysWon > 0)) {
      final size = MediaQuery.of(context).size;
      final center = Offset(size.width / 2, size.height * 0.45);
      if (result.totalCoinsWon > 0) {
        CoinFlyOverlay.show(
          context,
          from: center,
          to: _centerOf(_coinBadgeKey, const Offset(60, 48)),
          coinCount: 14,
        );
      }
      if (result.totalKeysWon > 0) {
        CoinFlyOverlay.show(
          context,
          from: center,
          to: _centerOf(_keyBadgeKey, const Offset(130, 48)),
          coinCount: 6,
          isKey: true,
        );
      }
    }
  }

  void _showShopSheet() {
    CoinShopSheet.show(
      context,
      storage: widget.storage,
      onCoinsChanged: _refresh,
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalLevels = widget.bundle.levels.length;
    final currentLevel =
        widget.storage.highestUnlockedLevel.clamp(1, totalLevels);
    final chapter = widget.bundle.chapterForLevel(currentLevel);
    final canClaim = widget.storage.canClaimDailyReward();
    final unlockedRooms =
        MiniGameRegistry.all.where((g) => g.isUnlocked(widget.storage)).length;
    final totalRooms = MiniGameRegistry.all.length;
    final progress = (currentLevel / totalLevels).clamp(0.0, 1.0);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/bg_home.webp',
            fit: BoxFit.cover,
          ),
          // Atmospheric vignette that keeps the courtyard bright in the center
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.25, 0.58, 1.0],
                colors: [
                  const Color(0xFF071A26).withValues(alpha: 0.62),
                  Colors.black.withValues(alpha: 0.14),
                  const Color(0xFF071A26).withValues(alpha: 0.38),
                  const Color(0xFF04111A).withValues(alpha: 0.90),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Column(
                children: [
                  // Unified Top HUD Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            key: _coinBadgeKey,
                            child: CoinShopPill(
                              coins: widget.storage.coins,
                              onTap: _showShopSheet,
                            ),
                          ),
                          const SizedBox(width: 8),
                          BouncyButton(
                            onTap: _openMansion,
                            child: Container(
                              key: _keyBadgeKey,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF091E2D)
                                    .withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: const Color(0xFFA855F7)
                                      .withValues(alpha: 0.9),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.35),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.vpn_key_rounded,
                                      color: Color(0xFFFBBF24), size: 19),
                                  const SizedBox(width: 5),
                                  AnimatedCoinCounter(
                                    value: widget.storage.keys,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      BouncyButton(
                        onTap: _claimDaily,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: canClaim
                                ? const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFFFCD34D),
                                      Color(0xFFF59E0B),
                                    ],
                                  )
                                : null,
                            color: canClaim
                                ? null
                                : const Color(0xFF091E2D)
                                    .withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: canClaim
                                  ? const Color(0xFFFEF3C7)
                                  : Colors.white.withValues(alpha: 0.25),
                              width: 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: canClaim
                                    ? const Color(0xFFF59E0B)
                                        .withValues(alpha: 0.55)
                                    : Colors.black.withValues(alpha: 0.35),
                                blurRadius: canClaim ? 14 : 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.casino_rounded,
                                color: canClaim
                                    ? const Color(0xFF2B1606)
                                    : const Color(0xFFCBD5E1),
                                size: 19,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                canClaim ? 'گردونه شانس' : 'تکمیل شد',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: canClaim
                                      ? const Color(0xFF2B1606)
                                      : const Color(0xFFE2E8F0),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Spacer(flex: 2),

                  // Mascot inside an ornate Persian medallion
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Soft warm ambient glow behind medallion
                      Container(
                        width: 168,
                        height: 168,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              const Color(0xFFFBBF24).withValues(alpha: 0.38),
                              const Color(0xFFF59E0B).withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                      // Medallion ring
                      Container(
                        width: 146,
                        height: 146,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              const Color(0xFF0E3A4E).withValues(alpha: 0.55),
                              const Color(0xFF071E2E).withValues(alpha: 0.82),
                            ],
                          ),
                          border: Border.all(
                            color: const Color(0xFFFBBF24),
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.48),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                            BoxShadow(
                              color: const Color(0xFF2EC4B6)
                                  .withValues(alpha: 0.25),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF2EC4B6)
                                  .withValues(alpha: 0.7),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      AnimatedKhanDayiAvatar(
                        size: 132,
                        onTap: () => ConfettiBurstOverlay.show(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Game Title Logo with dark stroke + golden gradient
                  const _GameLogoTitle(text: 'خان‌دایی'),
                  const SizedBox(height: 4),

                  // Ornamental subtitle
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _OrnamentLine(flip: false),
                      const SizedBox(width: 8),
                      Text(
                        'سفر کلمات ایرانی در ۵ فصل و ۱۰۰ مرحله',
                        style: TextStyle(
                          fontSize: 13,
                          color: const Color(0xFFFEF3C7),
                          fontWeight: FontWeight.w700,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.85),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _OrnamentLine(flip: true),
                    ],
                  ),

                  const Spacer(flex: 3),

                  // Compact Glassmorphic Chapter & Progress Pill
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFF071D2B).withValues(alpha: 0.76),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFFFBBF24)
                                .withValues(alpha: 0.35),
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  color: Color(0xFFFBBF24),
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'فصل ${chapter.id.fa}: ${chapter.title}  •  مرحله ${currentLevel.fa} از ۱۰۰',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),
                            SizedBox(
                              width: 220,
                              height: 5,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.14),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                    Color(0xFF2EC4B6),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3D Beveled Primary Play Button
                  _Game3DButton(
                    onTap: () => _openLevel(currentLevel),
                    height: 64,
                    topColor: const Color(0xFFFCD34D),
                    bottomColor: const Color(0xFFD97706),
                    lipColor: const Color(0xFF92400E),
                    glowColor: const Color(0xFFF59E0B),
                    borderColor: const Color(0xFFFEF3C7),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF2B1606).withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Color(0xFF2B1606),
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          currentLevel == 1
                              ? 'شروع بازی'
                              : 'ادامه مرحله ${currentLevel.fa}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF2B1606),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 2-Column Secondary Game Buttons (Mansion + Chapters)
                  Row(
                    children: [
                      Expanded(
                        child: _Game3DButton(
                          onTap: _openMansion,
                          height: 58,
                          topColor: const Color(0xFF6D28D9),
                          bottomColor: const Color(0xFF4C1D95),
                          lipColor: const Color(0xFF2E1065),
                          glowColor: const Color(0xFF7C3AED),
                          borderColor:
                              const Color(0xFFC084FC).withValues(alpha: 0.7),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.castle_rounded,
                                color: Color(0xFFFBBF24),
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'عمارت',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      height: 1.1,
                                    ),
                                  ),
                                  Text(
                                    '${unlockedRooms.fa}/${totalRooms.fa} اتاق باز',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFE9D5FF)
                                          .withValues(alpha: 0.92),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Game3DButton(
                          onTap: _openChapters,
                          height: 58,
                          topColor: const Color(0xFF0F766E),
                          bottomColor: const Color(0xFF115E59),
                          lipColor: const Color(0xFF042F2E),
                          glowColor: const Color(0xFF14B8A6),
                          borderColor:
                              const Color(0xFF5EEAD4).withValues(alpha: 0.65),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.map_rounded,
                                color: Color(0xFF5EEAD4),
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'نقشه فصل‌ها',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      height: 1.1,
                                    ),
                                  ),
                                  Text(
                                    '۵ فصل • ۱۰۰ مرحله',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFCCFBF1)
                                          .withValues(alpha: 0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameLogoTitle extends StatelessWidget {
  final String text;

  const _GameLogoTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    const baseStyle = TextStyle(
      fontSize: 48,
      fontWeight: FontWeight.w900,
      height: 1.15,
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        // Thick dark outline + drop shadow for crisp contrast
        Text(
          text,
          style: baseStyle.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 8
              ..strokeJoin = StrokeJoin.round
              ..color = const Color(0xFF231206),
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.7),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
        ),
        // Warm golden-cream gradient fill
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFBEB),
              Color(0xFFFDE68A),
              Color(0xFFF59E0B),
            ],
          ).createShader(bounds),
          child: Text(
            text,
            style: baseStyle.copyWith(color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _OrnamentLine extends StatelessWidget {
  final bool flip;

  const _OrnamentLine({required this.flip});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 2,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        gradient: LinearGradient(
          colors: flip
              ? [
                  const Color(0xFFFBBF24),
                  const Color(0xFFFBBF24).withValues(alpha: 0.0),
                ]
              : [
                  const Color(0xFFFBBF24).withValues(alpha: 0.0),
                  const Color(0xFFFBBF24),
                ],
        ),
      ),
    );
  }
}

class _Game3DButton extends StatelessWidget {
  final VoidCallback onTap;
  final double height;
  final Color topColor;
  final Color bottomColor;
  final Color lipColor;
  final Color glowColor;
  final Color borderColor;
  final Widget child;

  const _Game3DButton({
    required this.onTap,
    required this.height,
    required this.topColor,
    required this.bottomColor,
    required this.lipColor,
    required this.glowColor,
    required this.borderColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    const radius = 18.0;
    const lipHeight = 5.0;

    return BouncyButton(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: lipColor,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: glowColor.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.42),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: lipHeight),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [topColor, bottomColor],
              ),
              borderRadius: BorderRadius.circular(radius - 1),
              border: Border.all(
                color: borderColor.withValues(alpha: 0.75),
                width: 1.4,
              ),
            ),
            child: Stack(
              children: [
                // Subtle glossy top highlight
                Positioned(
                  top: 2,
                  left: 14,
                  right: 14,
                  height: (height - lipHeight) * 0.36,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.30),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                Center(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
