import 'package:flutter/material.dart';
import '../services/game_storage.dart';
import 'khandayi_mascot.dart';
import '../utils/persian_digits.dart';

/// Reusable Coin & Key Shop bottom sheet accessible from every screen.
class CoinShopSheet {
  static Future<void> show(
    BuildContext context, {
    required GameStorage storage,
    VoidCallback? onCoinsChanged,
    int initialTab = 0, // 0 = Coins, 1 = Keys
  }) async {
    int selectedTab = initialTab;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F2C3F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final isKeysTab = selectedTab == 1;
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
                    const SizedBox(height: 12),
                    AnimatedKhanDayiAvatar(
                      size: 80,
                      mood: KhanDayiMood.coins,
                      accentColor: isKeysTab
                          ? const Color(0xFF2EC4B6)
                          : const Color(0xFFFBBF24),
                      showSparkles: true,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'فروشگاه سکه و کلید خان‌دایی',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFBBF24),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'موجودی شما: ${storage.coins.fa} سکه  •  ${storage.keys.fa} کلید 🔑',
                      style: const TextStyle(
                        color: Color(0xFFFDE68A),
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Tab switcher: Coins vs Keys
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF071A26),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setSheetState(() => selectedTab = 0),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 9),
                                decoration: BoxDecoration(
                                  color: !isKeysTab
                                      ? const Color(0xFFF59E0B)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Text(
                                  'بسته‌های سکه 🪙',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    color: !isKeysTab
                                        ? const Color(0xFF071A26)
                                        : Colors.white70,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setSheetState(() => selectedTab = 1),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 9),
                                decoration: BoxDecoration(
                                  color: isKeysTab
                                      ? const Color(0xFF14B8A6)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Text(
                                  'بسته‌های کلید 🔑',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    color: isKeysTab
                                        ? const Color(0xFF071A26)
                                        : Colors.white70,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'آماده اتصال به درگاه پرداخت کافه‌بازار / مایکت در نسخه انتشار',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white60, fontSize: 11.5),
                    ),
                    const SizedBox(height: 14),
                    if (!isKeysTab) ...[
                      _shopPackTile(
                        ctx,
                        title: 'کیسه کوچک سکه',
                        amount: '۱۵۰ سکه',
                        price: '۱۹,۰۰۰ تومان',
                        icon: Icons.monetization_on_rounded,
                        iconColor: const Color(0xFFFBBF24),
                        badge: null,
                      ),
                      _shopPackTile(
                        ctx,
                        title: 'صندوقچه نقره‌ای',
                        amount: '۵۰۰ سکه',
                        price: '۴۹,۰۰۰ تومان',
                        icon: Icons.monetization_on_rounded,
                        iconColor: const Color(0xFFFBBF24),
                        badge: 'محبوب',
                      ),
                      _shopPackTile(
                        ctx,
                        title: 'گنجینه خان‌دایی',
                        amount: '۱,۵۰۰ سکه',
                        price: '۹۹,۰۰۰ تومان',
                        icon: Icons.monetization_on_rounded,
                        iconColor: const Color(0xFFFBBF24),
                        badge: 'به‌صرفه',
                      ),
                    ] else ...[
                      _shopPackTile(
                        ctx,
                        title: 'دسته کلید کوچک',
                        amount: '۱۰ کلید عمارت 🔑',
                        price: '۱۹,۰۰۰ تومان',
                        icon: Icons.vpn_key_rounded,
                        iconColor: const Color(0xFF2EC4B6),
                        badge: null,
                      ),
                      _shopPackTile(
                        ctx,
                        title: 'شاه‌کلید عمارت',
                        amount: '۲۵ کلید عمارت 🔑',
                        price: '۳۹,۰۰۰ تومان',
                        icon: Icons.vpn_key_rounded,
                        iconColor: const Color(0xFF2EC4B6),
                        badge: 'محبوب',
                      ),
                      _shopPackTile(
                        ctx,
                        title: 'صندوق کلیدهای طلایی',
                        amount: '۶۰ کلید عمارت 🔑',
                        price: '۷۹,۰۰۰ تومان',
                        icon: Icons.vpn_key_rounded,
                        iconColor: const Color(0xFF2EC4B6),
                        badge: 'به‌صرفه',
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    onCoinsChanged?.call();
  }

  static Widget _shopPackTile(
    BuildContext context, {
    required String title,
    required String amount,
    required String price,
    required IconData icon,
    required Color iconColor,
    String? badge,
  }) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'خرید «$title» در نسخهٔ انتشار کافه‌بازار / مایکت فعال می‌شود.',
            ),
            backgroundColor: const Color(0xFF0F766E),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: badge != null
                ? iconColor.withValues(alpha: 0.75)
                : iconColor.withValues(alpha: 0.3),
            width: badge != null ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            badge,
                            style: const TextStyle(
                              color: Color(0xFF1E293B),
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    amount,
                    style: const TextStyle(
                      color: Color(0xFFFDE68A),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF0F766E),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                price,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable tappable Coin Pill with a green `+` button (like Amirza)
/// so players can open the Coin Shop from any screen.
class CoinShopPill extends StatelessWidget {
  final int coins;
  final VoidCallback onTap;

  const CoinShopPill({
    super.key,
    required this.coins,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF0B2536).withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.monetization_on_rounded,
              color: Color(0xFFFBBF24),
              size: 19,
            ),
            const SizedBox(width: 5),
            Text(
              coins.fa,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: Color(0xFF22C55E),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
