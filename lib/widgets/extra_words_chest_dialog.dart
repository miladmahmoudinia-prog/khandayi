import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/game_storage.dart';
import 'khandayi_mascot.dart';
import '../utils/persian_digits.dart';

/// Dialog for the Extra Words Treasure Chest ("صندوق کلمات اضافی"),
/// inspired by Amirza's sugar bowl: collects valid extra words,
/// awards escalating coin rewards at 10, 20, 30, 40... words.
class ExtraWordsChestDialog extends StatefulWidget {
  final GameStorage storage;
  final Set<String> currentLevelBonusWords;

  const ExtraWordsChestDialog({
    super.key,
    required this.storage,
    required this.currentLevelBonusWords,
  });

  /// Returns the number of coins claimed (0 if closed without claiming).
  static Future<int> show(
    BuildContext context, {
    required GameStorage storage,
    required Set<String> currentLevelBonusWords,
  }) async {
    final claimed = await showDialog<int>(
      context: context,
      builder: (_) => ExtraWordsChestDialog(
        storage: storage,
        currentLevelBonusWords: currentLevelBonusWords,
      ),
    );
    return claimed ?? 0;
  }

  @override
  State<ExtraWordsChestDialog> createState() => _ExtraWordsChestDialogState();
}

class _ExtraWordsChestDialogState extends State<ExtraWordsChestDialog> {
  bool _claimedJustNow = false;
  int _lastClaimedCoins = 0;

  Future<void> _claim() async {
    if (!widget.storage.canClaimExtraWordsChest) return;
    HapticFeedback.heavyImpact();
    final coins = await widget.storage.claimExtraWordsChest();
    if (!mounted) return;
    setState(() {
      _claimedJustNow = true;
      _lastClaimedCoins = coins;
    });
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.storage.extraWordsChestCount;
    final target = widget.storage.extraWordsChestTarget;
    final reward = widget.storage.extraWordsChestReward;
    final canClaim = widget.storage.canClaimExtraWordsChest;
    final progress = (count / target).clamp(0.0, 1.0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 66),
            padding: const EdgeInsets.fromLTRB(20, 74, 20, 20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF133A52), Color(0xFF0B2536)],
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: canClaim
                    ? const Color(0xFF22C55E)
                    : const Color(0xFFF59E0B),
                width: 2.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.55),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'صندوق کلمات اضافی',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFFBBF24),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _claimedJustNow
                      ? 'آفرین! \u2066+${_lastClaimedCoins.fa}\u2069 سکه گرفتی! صندوق بعدی با ${target.fa} کلمه پر می‌شه.'
                      : 'کلمات درستِ خارج از جدول توی این صندوق جمع می‌شن. هر بار که پر بشه جایزهٔ سکه‌ات بیشتر می‌شه!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),

                // Count badge (like "تعداد: 10 / 10")
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Text(
                    'تعداد: ${count.fa} / ${target.fa}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Progress bar with chest + coin icons
                Row(
                  children: [
                    const Icon(
                      Icons.inventory_2_rounded,
                      color: Color(0xFFFBBF24),
                      size: 26,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 16,
                          backgroundColor: Colors.white12,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            canClaim
                                ? const Color(0xFF22C55E)
                                : const Color(0xFFF59E0B),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFF59E0B)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.monetization_on_rounded,
                            color: Color(0xFFFBBF24),
                            size: 16,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '\u2066+${reward.fa}\u2069',
                            style: const TextStyle(
                              color: Color(0xFFFDE68A),
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (widget.currentLevelBonusWords.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'کلمات اضافی این مرحله:',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: widget.currentLevelBonusWords
                        .map(
                          (w) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F766E)
                                  .withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFF2EC4B6)
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                            child: Text(
                              w,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],

                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: canClaim
                        ? _claim
                        : () => Navigator.of(context).pop(_lastClaimedCoins),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canClaim
                          ? const Color(0xFF22C55E)
                          : const Color(0xFF334155),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      canClaim
                          ? 'دریافت جایزه (\u2066+${reward.fa}\u2069 سکه) 🎉'
                          : 'ادامه بازی',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Transparent Khan-Dayi mascot perched on top of the chest card
          Positioned(
            top: 0,
            child: AnimatedKhanDayiAvatar(
              size: 132,
              mood: canClaim || _claimedJustNow
                  ? KhanDayiMood.celebrate
                  : KhanDayiMood.coins,
              accentColor: const Color(0xFFFBBF24),
              showSparkles: true,
            ),
          ),

          // Close button
          Positioned(
            top: 56,
            left: 8,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(_lastClaimedCoins),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFDC2626),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
