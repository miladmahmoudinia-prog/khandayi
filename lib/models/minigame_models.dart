import 'package:flutter/material.dart';
import '../services/game_storage.dart';
import '../screens/word_search_screen.dart';
import '../screens/connections_screen.dart';
import '../screens/codeword_screen.dart';

/// Extensible definition for any nested game inside Khan-Dayi's Mansion.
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

  bool isUnlocked(GameStorage storage) => storage.isRoomUnlocked(id);
}

class MiniGameRegistry {
  static final List<MiniGameDefinition> all = [
    MiniGameDefinition(
      id: 'word_search',
      title: 'جست‌وجوی کلمات (جدول ۱۲×۱۲)',
      subtitle: 'پیدا کردن کلمات مخفی هر موضوع در جدول ۱۲×۱۲ در ۸ جهت',
      rewardLabel: '\u2066+۶۰\u2069 سکه و \u2066+۱\u2069 کلید در هر مرحله 🔑',
      icon: Icons.grid_on_rounded,
      accentColor: const Color(0xFF14B8A6),
      requiredKeys: 10,
      builder: (storage) => WordSearchScreen(storage: storage),
    ),
    MiniGameDefinition(
      id: 'connections',
      title: 'پیوندها (۴×۴ تله‌دار)',
      subtitle: 'دسته‌بندی ۱۶ کلمه در ۴ گروه با تله‌های معنایی (حداکثر ۴ خطا)',
      rewardLabel: '\u2066+۱۰۰\u2069 سکه در هر مرحله و \u2066+۱\u2069 کلید هر ۲ برد 🔑',
      icon: Icons.hub_rounded,
      accentColor: const Color(0xFFF59E0B),
      requiredKeys: 20,
      builder: (storage) => ConnectionsScreen(storage: storage),
    ),
    MiniGameDefinition(
      id: 'codeword',
      title: 'جدول رمزی (Codeword)',
      subtitle: 'رمزگشایی جدول متقاطع بدون سرنخ متنی؛ هر عدد یک حرف یکتا',
      rewardLabel: '\u2066+۱۲۰\u2069 سکه و \u2066+۱\u2069 کلید در هر جدول 🔑',
      icon: Icons.grid_4x4_rounded,
      accentColor: const Color(0xFFA855F7),
      requiredKeys: 35,
      builder: (storage) => CodewordScreen(storage: storage),
    ),
  ];
}
