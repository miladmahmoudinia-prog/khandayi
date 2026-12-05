import 'package:flutter/material.dart';
import '../services/game_storage.dart';
import '../screens/cipher_chest_screen.dart';
import '../screens/mansion_puzzle_screen.dart';
import '../screens/proverb_rush_screen.dart';
import '../screens/word_search_screen.dart';

/// Extensible definition for any nested mini-game inside Khan-Dayi's Mansion.
/// To add a new game in the future, simply append a new MiniGameDefinition to [MiniGameRegistry.all].
class MiniGameDefinition {
  final String id;
  final String title;
  final String subtitle;
  final String rewardLabel;
  final IconData icon;
  final Color accentColor;
  final int requiredKeys;
  final Widget Function(GameStorage storage) builder;

  const MiniGameDefinition({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.rewardLabel,
    required this.icon,
    required this.accentColor,
    required this.requiredKeys,
    required this.builder,
  });

  bool isUnlocked(GameStorage storage) => storage.keys >= requiredKeys;
}

class MiniGameRegistry {
  static final List<MiniGameDefinition> all = [
    MiniGameDefinition(
      id: 'cipher_chest',
      title: 'صندوقچه رمز خان‌دایی',
      subtitle: 'کدشکنی ۴ حرفی با سرنخ رنگی (سبک Wordle فارسی)',
      rewardLabel: '+۶۰ سکه و +۱ تکه پازل 🧩',
      icon: Icons.lock_open_rounded,
      accentColor: const Color(0xFFF59E0B),
      requiredKeys: 2,
      builder: (storage) => CipherChestScreen(storage: storage),
    ),
    MiniGameDefinition(
      id: 'mansion_puzzle',
      title: 'تابلوی گمشده عمارت',
      subtitle: 'پازل تصویری ۳×۳ از حیاط جادویی خان‌دایی',
      rewardLabel: '+۱۵۰ سکه و نشان طلایی 🏆',
      icon: Icons.extension_rounded,
      accentColor: const Color(0xFF2EC4B6),
      requiredKeys: 4,
      builder: (storage) => MansionPuzzleScreen(storage: storage),
    ),
    MiniGameDefinition(
      id: 'proverb_rush',
      title: 'ضرب‌المثل شکسته ⚡',
      subtitle: 'چالش سرعتی ۴۵ ثانیه‌ای مرتب‌سازی ضرب‌المثل‌های ایرانی',
      rewardLabel: '+سکه و کلید طلایی 🔑',
      icon: Icons.bolt_rounded,
      accentColor: const Color(0xFFA855F7),
      requiredKeys: 6,
      builder: (storage) => ProverbRushScreen(storage: storage),
    ),
    MiniGameDefinition(
      id: 'word_search',
      title: 'جست‌وجوی کلمات 🔍',
      subtitle: 'پیدا کردن کلمات پنهان با کشیدن مسیر افقی، عمودی و مورب',
      rewardLabel: '+۵۰ سکه و +۱ کلید طلایی 🔑',
      icon: Icons.grid_on_rounded,
      accentColor: const Color(0xFF38BDF8),
      requiredKeys: 8,
      builder: (storage) => WordSearchScreen(storage: storage),
    ),
  ];
}
