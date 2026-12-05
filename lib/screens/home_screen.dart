import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../models/minigame_models.dart';
import '../services/game_storage.dart';
import '../widgets/daily_wheel_dialog.dart';
import '../widgets/game_animations.dart';
import '../widgets/khandayi_mascot.dart';
import 'chapters_screen.dart';
import 'game_screen.dart';
import 'mansion_hub_screen.dart';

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
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0F2C3F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'صندوقچه سکه خان‌دایی',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFFBBF24),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'آماده اتصال به درگاه پرداخت کافه‌بازار / مایکت در نسخه انتشار',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 18),
              _shopPackTile('کیسه کوچک سکه', '۱۵۰ سکه', '۱۹,۰۰۰ تومان'),
              _shopPackTile('صندوقچه نقره‌ای', '۵۰۰ سکه', '۴۹,۰۰۰ تومان'),
              _shopPackTile('گنجینه خان‌دایی', '۱,۵۰۰ سکه', '۹۹,۰۰۰ تومان'),
            ],
          ),
        );
      },
    );
  }

  Widget _shopPackTile(String title, String coins, String price) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.monetization_on_rounded, color: Color(0xFFFBBF24), size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(coins, style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 13)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF0F766E),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLevel = widget.storage.highestUnlockedLevel
        .clamp(1, widget.bundle.levels.length);
    final chapter = widget.bundle.chapterForLevel(currentLevel);
    final canClaim = widget.storage.canClaimDailyReward();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/bg_home.webp',
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.45),
                  Colors.black.withValues(alpha: 0.25),
                  const Color(0xFF071A26).withValues(alpha: 0.88),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              child: Column(
                children: [
                  // Top Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            key: _coinBadgeKey,
                            onTap: _showShopSheet,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B2536)
                                    .withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                    color: const Color(0xFFF59E0B), width: 1.5),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.monetization_on_rounded,
                                      color: Color(0xFFFBBF24), size: 20),
                                  const SizedBox(width: 5),
                                  AnimatedCoinCounter(
                                    value: widget.storage.coins,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            key: _keyBadgeKey,
                            onTap: _openMansion,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B2536)
                                    .withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                    color: const Color(0xFFA855F7), width: 1.5),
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
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: canClaim
                                ? const Color(0xFFF59E0B)
                                : Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: canClaim
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFFF59E0B)
                                          .withValues(alpha: 0.45),
                                      blurRadius: 12,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.casino_rounded,
                                color: canClaim
                                    ? const Color(0xFF1E293B)
                                    : Colors.white70,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                canClaim ? 'گردونه شانس' : 'تکمیل شد',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: canClaim
                                      ? const Color(0xFF1E293B)
                                      : Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Spacer(flex: 2),

                  // Animated Mascot Portrait & Title
                  AnimatedKhanDayiAvatar(
                    size: 132,
                    onTap: () => ConfettiBurstOverlay.show(context),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'خان‌دایی',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFFFFBEB),
                      shadows: [
                        Shadow(
                          color: Color(0xAA000000),
                          blurRadius: 14,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'سفر کلمات ایرانی در ۵ فصل و ۱۰۰ مرحله',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFFFDE68A),
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Spacer(flex: 2),

                  // Current Chapter Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B2536).withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(
                      'فصل ${chapter.id}: ${chapter.title}  •  مرحله $currentLevel از ۱۰۰',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Primary Play Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () => _openLevel(currentLevel),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        foregroundColor: const Color(0xFF1E293B),
                        elevation: 10,
                        shadowColor: const Color(0xFFF59E0B).withValues(alpha: 0.6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        currentLevel == 1 ? 'شروع بازی' : 'ادامه مرحله $currentLevel',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Mansion Hub Button (Nested Unlockable Games!)
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: _openMansion,
                      icon: const Icon(Icons.castle_rounded,
                          color: Color(0xFFFBBF24)),
                      label: Text(
                        'عمارت و اتاق‌های قفل‌شده (${MiniGameRegistry.all.where((g) => g.isUnlocked(widget.storage)).length}/${MiniGameRegistry.all.length} باز)',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4C1D95),
                        foregroundColor: Colors.white,
                        elevation: 6,
                        side: const BorderSide(
                            color: Color(0xFFA855F7), width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Secondary Chapters Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _openChapters,
                      icon: const Icon(Icons.map_rounded, color: Color(0xFF2EC4B6)),
                      label: const Text(
                        'نقشه فصل‌ها و مراحل',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: const Color(0xFF0B2536).withValues(alpha: 0.75),
                        side: const BorderSide(color: Color(0xFF2EC4B6), width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
