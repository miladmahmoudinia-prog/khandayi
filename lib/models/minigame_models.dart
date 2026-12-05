import 'package:flutter/material.dart';
import '../services/game_storage.dart';
import '../screens/saadi_wordle_screen.dart';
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
      id: 'saadi_wordle',
      title: 'سعدی (Wordle فارسی)',
      subtitle: 'حدس کلمهٔ ۵ حرفی ادبی در ۶ تلاش • همراه با حالت سخت',
      rewardLabel: '+۸۰ سکه در هر مرحله و +۱ کلید هر ۳ برد 🔑',
      icon: Icons.auto_stories_rounded,
      accentColor: const Color(0xFF14B8A6),
      requiredKeys: 10,
      builder: (storage) => SaadiWordleScreen(storage: storage),
    ),
    MiniGameDefinition(
      id: 'connections',
      title: 'پیوندها (۴×۴ تله‌دار)',
      subtitle: 'دسته‌بندی ۱۶ کلمه در ۴ گروه با تله‌های معنایی (حداکثر ۴ خطا)',
      rewardLabel: '+۱۰۰ سکه در هر مرحله و +۱ کلید هر ۲ برد 🔑',
      icon: Icons.hub_rounded,
      accentColor: const Color(0xFFF59E0B),
      requiredKeys: 20,
      builder: (storage) => ConnectionsScreen(storage: storage),
    ),
    MiniGameDefinition(
      id: 'codeword',
      title: 'جدول رمزی (Codeword)',
      subtitle: 'رمزگشایی جدول متقاطع بدون سرنخ متنی؛ هر عدد یک حرف یکتا',
      rewardLabel: '+۱۲۰ سکه و +۱ کلید در هر جدول 🔑',
      icon: Icons.grid_4x4_rounded,
      accentColor: const Color(0xFFA855F7),
      requiredKeys: 35,
      builder: (storage) => CodewordScreen(storage: storage),
    ),
  ];
}
