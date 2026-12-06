import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../services/game_storage.dart';
import '../widgets/coin_shop_sheet.dart';
import 'game_screen.dart';
import '../utils/persian_digits.dart';

class ChaptersScreen extends StatefulWidget {
  final GameDataBundle bundle;
  final GameStorage storage;

  const ChaptersScreen({
    super.key,
    required this.bundle,
    required this.storage,
  });

  @override
  State<ChaptersScreen> createState() => _ChaptersScreenState();
}

class _ChaptersScreenState extends State<ChaptersScreen> {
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
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final highest = widget.storage.highestUnlockedLevel;

    return Scaffold(
      backgroundColor: const Color(0xFF071A26),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2536),
        title: const Text(
          'نقشه فصل‌ها',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: CoinShopPill(
                coins: widget.storage.coins,
                onTap: () => CoinShopSheet.show(
                  context,
                  storage: widget.storage,
                  onCoinsChanged: () {
                    if (mounted) setState(() {});
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: widget.bundle.chapters.length,
        itemBuilder: (context, idx) {
          final chapter = widget.bundle.chapters[idx];
          final startLevel = (chapter.id - 1) * 20 + 1;
          final endLevel = chapter.id * 20;
          final completedInChapter =
              (highest - startLevel).clamp(0, 20);
          final unlocked = highest >= startLevel;

          return Container(
            margin: const EdgeInsets.only(bottom: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: unlocked
                    ? const Color(0xFFF59E0B).withValues(alpha: 0.5)
                    : Colors.white12,
                width: 1.5,
              ),
              color: const Color(0xFF0F2C3F),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Chapter Banner Image
                SizedBox(
                  height: 118,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        chapter.background,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.25),
                              Colors.black.withValues(alpha: 0.78),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'فصل ${chapter.id.fa}: ${chapter.title}',
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: unlocked
                                        ? const Color(0xFF0F766E)
                                        : Colors.black54,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${completedInChapter.fa} / ۲۰',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              chapter.subtitle,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFFDE68A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Level Grid (20 levels per chapter)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      for (int lvl = startLevel; lvl <= endLevel; lvl++)
                        _buildLevelChip(
                          levelId: lvl,
                          isUnlocked: lvl <= highest,
                          isCompleted: lvl < highest,
                          isCurrent: lvl == highest,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLevelChip({
    required int levelId,
    required bool isUnlocked,
    required bool isCompleted,
    required bool isCurrent,
  }) {
    return GestureDetector(
      onTap: isUnlocked ? () => _openLevel(levelId) : null,
      child: Container(
        width: 52,
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isCurrent
              ? const Color(0xFFF59E0B)
              : isCompleted
                  ? const Color(0xFF0F766E)
                  : Colors.white.withValues(alpha: 0.08),
          border: Border.all(
            color: isCurrent
                ? Colors.white
                : isCompleted
                    ? const Color(0xFF2EC4B6)
                    : Colors.white12,
          ),
        ),
        alignment: Alignment.center,
        child: isUnlocked
            ? Text(
                levelId.fa,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: isCurrent ? const Color(0xFF1E293B) : Colors.white,
                ),
              )
            : const Icon(Icons.lock_rounded, size: 16, color: Colors.white38),
      ),
    );
  }
}
