import 'package:flutter/material.dart';
import '../services/game_storage.dart';
import '../screens/word_search_screen.dart';
import '../screens/connections_screen.dart';
import '../screens/spelling_bee_screen.dart';

/// Extensible definition for any nested game inside Khan-Dayi's Mansion.
class MiniGameDefinition {
  final String id;
  final String title;
  final String subtitle;
  final String rewardLabel;
  final IconData icon;
  final Color accentColor;
  final int requiredKeys;
  final int totalStages;
  final String? prerequisiteRoomId;
  final Widget Function(GameStorage storage) builder;

  const MiniGameDefinition({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.rewardLabel,
    required this.icon,
    required this.accentColor,
    required this.requiredKeys,
    this.totalStages = 20,
    this.prerequisiteRoomId,
    required this.builder,
  });

  bool isUnlocked(GameStorage storage) => storage.isRoomUnlocked(id);

  bool isPrerequisiteMet(GameStorage storage) {
    if (prerequisiteRoomId == null) return true;
    return storage.isRoomUnlocked(prerequisiteRoomId!);
  }

  int solvedCount(GameStorage storage) =>
      storage.miniGameSolvedCount(id).clamp(0, totalStages);
}

class MiniGameRegistry {
  static final List<MiniGameDefinition> all = [
    MiniGameDefinition(
      id: 'word_search',
      title: 'جست‌وجوی کلمات (جدول ۱۲×۱۲)',
      subtitle: 'پیدا کردن کلمات مخفی هر موضوع در جدول ۱۲×۱۲ در ۸ جهت',
      rewardLabel: '\u2066+۱۰\u2069 سکه هر مرحله • \u2066+۱\u2069 کلید هر ۴ مرحله 🔑',
      icon: Icons.grid_on_rounded,
      accentColor: const Color(0xFF14B8A6),
      requiredKeys: 15,
      totalStages: 20,
      builder: (storage) => WordSearchScreen(storage: storage),
    ),
    MiniGameDefinition(
      id: 'connections',
      title: 'پیوندها (۴×۴ تله‌دار)',
      subtitle: 'دسته‌بندی ۱۶ کلمه در ۴ گروه با تله‌های معنایی (حداکثر ۴ خطا)',
      rewardLabel: '\u2066+۱۲\u2069 سکه هر مرحله • \u2066+۱\u2069 کلید هر ۴ مرحله 🔑',
      icon: Icons.hub_rounded,
      accentColor: const Color(0xFFF59E0B),
      requiredKeys: 30,
      totalStages: 20,
      prerequisiteRoomId: 'word_search',
      builder: (storage) => ConnectionsScreen(storage: storage),
    ),
    MiniGameDefinition(
      id: 'spelling_bee',
      title: 'کندوی کلمات (Spelling Bee)',
      subtitle: 'کلمه‌سازی با ۷ حرف کندو؛ حرف طلایی وسط در همهٔ کلمات اجباری است',
      rewardLabel: '\u2066+۱۵\u2069 سکه هر مرحله • \u2066+۱\u2069 کلید هر ۴ مرحله 🔑',
      icon: Icons.hexagon_rounded,
      accentColor: const Color(0xFFFBBF24),
      requiredKeys: 50,
      totalStages: 20,
      prerequisiteRoomId: 'connections',
      builder: (storage) => SpellingBeeScreen(storage: storage),
    ),
  ];

  static MiniGameDefinition? byId(String id) {
    for (final g in all) {
      if (g.id == id) return g;
    }
    return null;
  }
}
