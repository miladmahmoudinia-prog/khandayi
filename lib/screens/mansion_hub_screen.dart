import 'package:flutter/material.dart';
import '../models/minigame_models.dart';
import '../services/game_storage.dart';
import '../widgets/coin_shop_sheet.dart';
import '../widgets/khandayi_mascot.dart';
import '../utils/persian_digits.dart';

/// Extensible hub ("عمارت خان‌دایی") displaying all locked & unlocked nested mini-games.
class MansionHubScreen extends StatefulWidget {
  final GameStorage storage;

  const MansionHubScreen({super.key, required this.storage});

  @override
  State<MansionHubScreen> createState() => _MansionHubScreenState();
}

class _MansionHubScreenState extends State<MansionHubScreen> {
  Future<void> _showTestCodeDialog() async {
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F2C3F),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFFBBF24), width: 1.5),
        ),
        title: const Text(
          'کد تست / دریافت کلید',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'کد را وارد کنید...',
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.08),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          onSubmitted: (v) => Navigator.of(ctx).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('انصراف'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFBBF24),
              foregroundColor: const Color(0xFF1E293B),
            ),
            child: const Text('تأیید'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (code == null || !mounted) return;
    final normalized = code.trim().toLowerCase();
    if (normalized == 'milad' ||
        normalized == 'khandayi' ||
        normalized == 'میلاد') {
      await widget.storage.addKeys(100);
      await widget.storage.addCoins(1000);
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('کد تست فعال شد! ۱۰۰ کلید 🔑 و ۱۰۰۰ سکه 🪙 اضافه شد.'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } else if (normalized == 'unlock' || normalized == 'باز') {
      await widget.storage.addKeys(200);
      for (final game in MiniGameRegistry.all) {
        if (!game.isUnlocked(widget.storage)) {
          await widget.storage.unlockRoom(game.id, 0);
        }
      }
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('همهٔ اتاق‌های عمارت باز شدند و ۲۰۰ کلید 🔑 اضافه شد!'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } else if (normalized.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('کد نامعتبر است.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
    }
  }

  Future<void> _openMiniGame(MiniGameDefinition game) async {
    if (!game.isUnlocked(widget.storage)) {
      if (!game.isPrerequisiteMet(widget.storage)) {
        final prereq = game.prerequisiteRoomId != null
            ? MiniGameRegistry.byId(game.prerequisiteRoomId!)
            : null;
        final prereqTitle = prereq?.title ?? 'اتاق قبلی';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'برای باز کردن «${game.title}» ابتدا باید اتاق «$prereqTitle» را باز کنی 🔒',
            ),
            backgroundColor: const Color(0xFF475569),
          ),
        );
        return;
      }

      if (widget.storage.keys >= game.requiredKeys) {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF0F2C3F),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: game.accentColor, width: 1.8),
            ),
            title: Text(
              'باز کردن «${game.title}»',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            content: Text(
              'با پرداخت ${game.requiredKeys.fa} کلید 🔑 این اتاق برای همیشه باز می‌شه و دیگه هیچ‌وقت قفل نمی‌شه. بازش کنیم؟',
              style: const TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('فعلاً نه'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: game.accentColor,
                  foregroundColor: const Color(0xFF1E293B),
                ),
                child: Text('باز کردن (${game.requiredKeys.fa} 🔑)'),
              ),
            ],
          ),
        );
        if (confirm != true) return;
        final ok = await widget.storage.unlockRoom(game.id, game.requiredKeys);
        if (!ok || !mounted) return;
        setState(() {});
      } else {
        final needed = game.requiredKeys - widget.storage.keys;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'برای باز کردن «${game.title}» هنوز ${needed.fa} کلید 🔑 دیگه لازمه!',
            ),
            backgroundColor: const Color(0xFF475569),
            action: SnackBarAction(
              label: 'خرید کلید',
              textColor: const Color(0xFFFBBF24),
              onPressed: () => CoinShopSheet.show(
                context,
                storage: widget.storage,
                initialTab: 1,
                onCoinsChanged: () {
                  if (mounted) setState(() {});
                },
              ),
            ),
          ),
        );
        return;
      }
    }

    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => game.builder(widget.storage)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final keys = widget.storage.keys;
    final unlockedCount =
        MiniGameRegistry.all.where((g) => g.isUnlocked(widget.storage)).length;

    return Scaffold(
      backgroundColor: const Color(0xFF071A26),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2536),
        title: const Text(
          'عمارت و اتاق‌های خان‌دایی',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.vpn_key_outlined, color: Color(0xFFFBBF24)),
            tooltip: 'کد تست',
            onPressed: _showTestCodeDialog,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Stats Row: Keys, Unlocked Rooms, Coins (tappable -> Coin Shop)
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => CoinShopSheet.show(
                    context,
                    storage: widget.storage,
                    initialTab: 1,
                    onCoinsChanged: () {
                      if (mounted) setState(() {});
                    },
                  ),
                  child: _statCard(
                    icon: Icons.vpn_key_rounded,
                    label: 'کلید (+ فروشگاه)',
                    value: keys.fa,
                    color: const Color(0xFFFBBF24),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _statCard(
                  icon: Icons.meeting_room_rounded,
                  label: 'اتاق‌های باز',
                  value: '${unlockedCount.fa}/${MiniGameRegistry.all.length.fa}',
                  color: const Color(0xFF2EC4B6),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => CoinShopSheet.show(
                    context,
                    storage: widget.storage,
                    onCoinsChanged: () {
                      if (mounted) setState(() {});
                    },
                  ),
                  child: _statCard(
                    icon: Icons.monetization_on_rounded,
                    label: 'سکه (+ فروشگاه)',
                    value: widget.storage.coins.fa,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          KhanDayiMascot(
            title: 'تالار بازی‌های فکری',
            message: unlockedCount == 0
                ? 'در مراحل ویژه (هر ۳ مرحله یک‌بار) و با کشف هر ۳ کلمهٔ اضافه کلید 🔑 جمع کن تا این بازی‌های جدی و سخت باز بشن!'
                : 'تا الان ${unlockedCount.fa} بازی از ${MiniGameRegistry.all.length.fa} بازیِ فکری رو باز کردی! کدوم چالش رو ادامه می‌دی؟',
            mood: unlockedCount > 0
                ? KhanDayiMood.celebrate
                : KhanDayiMood.unlock,
          ),
          const SizedBox(height: 18),

          // Dynamic Mini-Game Cards from Registry
          for (final game in MiniGameRegistry.all) _buildRoomCard(game),

          // Future Expansion Teaser Card
          Container(
            margin: const EdgeInsets.only(top: 6, bottom: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white12),
            ),
            child: const Row(
              children: [
                Icon(Icons.auto_awesome_rounded,
                    color: Colors.white38, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'اتاق‌های بیشتر به زودی...',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        'عمارت خان‌دایی مدام با بازی‌ها و معماهای جدید گسترش پیدا می‌کنه!',
                        style: TextStyle(color: Colors.white38, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F2C3F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomCard(MiniGameDefinition game) {
    final unlocked = game.isUnlocked(widget.storage);
    final prereqMet = game.isPrerequisiteMet(widget.storage);
    final keys = widget.storage.keys;
    final solved = game.solvedCount(widget.storage);
    final total = game.totalStages;
    final stageProgress = (solved / total).clamp(0.0, 1.0);
    final keyProgress = (keys / game.requiredKeys).clamp(0.0, 1.0);
    final canUnlockNow = !unlocked && prereqMet && keys >= game.requiredKeys;

    return GestureDetector(
      onTap: () => _openMiniGame(game),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: unlocked
                ? [
                    game.accentColor.withValues(alpha: 0.22),
                    const Color(0xFF0F2C3F),
                  ]
                : [
                    const Color(0xFF0F2C3F),
                    const Color(0xFF0B2536),
                  ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: unlocked
                ? game.accentColor.withValues(alpha: 0.85)
                : Colors.white12,
            width: unlocked ? 1.8 : 1.2,
          ),
          boxShadow: unlocked
              ? [
                  BoxShadow(
                    color: game.accentColor.withValues(alpha: 0.18),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: unlocked
                        ? game.accentColor.withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: unlocked ? game.accentColor : Colors.white24,
                    ),
                  ),
                  child: Icon(
                    unlocked ? game.icon : Icons.lock_rounded,
                    color: unlocked ? game.accentColor : Colors.white38,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: unlocked ? Colors.white : Colors.white60,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        game.subtitle,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: unlocked ? Colors.white70 : Colors.white38,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: unlocked
                        ? game.accentColor
                        : canUnlockNow
                            ? const Color(0xFFF59E0B)
                            : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    unlocked
                        ? 'ورود ←'
                        : !prereqMet
                            ? 'قفل 🔒'
                            : canUnlockNow
                                ? 'باز کردن 🔓'
                                : '${game.requiredKeys.fa} 🔑',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      color: (unlocked || canUnlockNow)
                          ? const Color(0xFF1E293B)
                          : Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    game.rewardLabel,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color:
                          unlocked ? const Color(0xFFFDE68A) : Colors.white38,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (unlocked)
                  Text(
                    solved >= total
                        ? 'تکمیل شد (${total.fa} از ${total.fa}) ✅'
                        : '${solved.fa} از ${total.fa} مرحله',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: game.accentColor,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                else if (!prereqMet)
                  const Text(
                    'ابتدا اتاق قبلی را باز کن',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.white54,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                else
                  Text(
                    '${keys.fa} از ${game.requiredKeys.fa} کلید',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFFFBBF24),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            if (unlocked || prereqMet) ...[
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: unlocked ? stageProgress : keyProgress,
                  minHeight: 6,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation<Color>(game.accentColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
