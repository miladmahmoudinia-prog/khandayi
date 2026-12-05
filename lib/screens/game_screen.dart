import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/game_models.dart';
import '../services/game_storage.dart';
import '../widgets/coin_shop_sheet.dart';
import '../widgets/extra_words_chest_dialog.dart';
import '../widgets/khandayi_mascot.dart';
import '../widgets/letter_wheel.dart';
import '../widgets/word_grid.dart';
import 'chapter_complete_screen.dart';
import 'mansion_hub_screen.dart';

class GameScreen extends StatefulWidget {
  final GameDataBundle bundle;
  final GameStorage storage;
  final int initialLevelId;

  const GameScreen({
    super.key,
    required this.bundle,
    required this.storage,
    required this.initialLevelId,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late int _levelId;
  late GameLevel _level;
  late Chapter _chapter;
  late List<String> _wheelLetters;

  final Set<String> _foundWords = {};
  final Set<String> _foundBonusWords = {};
  final Set<String> _revealedCells = {};

  String _previewWord = '';
  String? _statusToast;
  Color _statusToastColor = const Color(0xFF0F766E);
  bool _targetHintMode = false;
  bool _clueRevealed = false;
  String? _mascotReaction;
  KhanDayiMood _mascotMood = KhanDayiMood.clue;
  Timer? _mascotReactionTimer;

  @override
  void initState() {
    super.initState();
    _loadLevel(widget.initialLevelId);
  }

  @override
  void dispose() {
    _mascotReactionTimer?.cancel();
    super.dispose();
  }

  void _showMascotReaction(
    String message,
    KhanDayiMood mood, {
    Duration duration = const Duration(seconds: 10),
  }) {
    _mascotReactionTimer?.cancel();
    setState(() {
      _mascotMood = mood;
      _mascotReaction = message;
    });
    _mascotReactionTimer = Timer(duration, () {
      if (mounted) {
        setState(() => _mascotReaction = null);
      }
    });
  }

  void _dismissMascotReaction() {
    _mascotReactionTimer?.cancel();
    setState(() => _mascotReaction = null);
  }

  void _loadLevel(int id) {
    _levelId = id.clamp(1, widget.bundle.levels.length);
    _level = widget.bundle.levelById(_levelId) ?? widget.bundle.levels.first;
    _chapter = widget.bundle.chapterForLevel(_levelId);
    _wheelLetters = List<String>.from(_level.letters);
    _foundWords.clear();
    _foundBonusWords.clear();
    _revealedCells.clear();
    _previewWord = '';
    _targetHintMode = false;
    _clueRevealed = false;
    _mascotReactionTimer?.cancel();
    _mascotReaction = null;

    final saved = widget.storage.loadLevelProgress(_levelId);
    if (saved['foundWords'] is List) {
      _foundWords.addAll(List<String>.from(saved['foundWords'] as List));
    }
    if (saved['foundBonusWords'] is List) {
      _foundBonusWords
          .addAll(List<String>.from(saved['foundBonusWords'] as List));
    }
    if (saved['revealedCells'] is List) {
      _revealedCells
          .addAll(List<String>.from(saved['revealedCells'] as List));
    }
  }

  Future<void> _persistProgress() async {
    await widget.storage.saveLevelProgress(
      levelId: _levelId,
      foundWords: _foundWords,
      foundBonusWords: _foundBonusWords,
      revealedCells: _revealedCells,
    );
  }

  void _showToast(String msg, Color color) {
    setState(() {
      _statusToast = msg;
      _statusToastColor = color;
    });
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted && _statusToast == msg) {
        setState(() => _statusToast = null);
      }
    });
  }

  void _shuffleLetters() {
    if (_wheelLetters.length <= 1) return;
    final rng = math.Random();
    final previous = _wheelLetters.join();
    setState(() {
      for (int attempt = 0; attempt < 6; attempt++) {
        _wheelLetters.shuffle(rng);
        if (_wheelLetters.join() != previous) break;
      }
    });
  }

  Future<void> _onWordSubmitted(String word) async {
    if (_level.words.contains(word)) {
      if (_foundWords.contains(word)) {
        HapticFeedback.selectionClick();
        _showToast('این کلمه رو قبلاً پیدا کردی!', const Color(0xFF475569));
        return;
      }
      HapticFeedback.mediumImpact();
      setState(() {
        _foundWords.add(word);
        _targetHintMode = false;
      });
      await _persistProgress();

      // Keys are only awarded on milestone levels (every 3rd level), not every level
      final isKeyMilestoneLevel = _levelId % 3 == 0;
      if (word == _level.goldenWord && _mascotMood == KhanDayiMood.clue) {
        _dismissMascotReaction();
      }
      if (isKeyMilestoneLevel && word == _level.goldenWord) {
        final claimed = await widget.storage.claimGoldenWord(_levelId);
        if (mounted && claimed) {
          _showMascotReaction(
            'آفرین! کلمه‌ی کلیدی این مرحلهٔ ویژه («$word») رو پیدا کردی: +۱ کلید 🔑 و +۱۰ سکه!',
            KhanDayiMood.celebrate,
          );
        }
      }

      if (_foundWords.length == _level.words.length) {
        await _handleLevelCompleted();
      } else if (!(isKeyMilestoneLevel && word == _level.goldenWord)) {
        _showToast('آفرین! «$word» درسته ✨', const Color(0xFF0F766E));
      }
      return;
    }

    if (_level.bonusWords.contains(word)) {
      if (_foundBonusWords.contains(word)) {
        _showToast('کلمه اضافه تکراریه!', const Color(0xFF475569));
        return;
      }
      HapticFeedback.lightImpact();
      setState(() {
        _foundBonusWords.add(word);
      });
      final totalBonus = await widget.storage.incrementBonusWords();
      await widget.storage.addCoins(5);
      final earnedKey = totalBonus % 3 == 0;
      if (earnedKey) {
        await widget.storage.addKeys(1);
      }
      await _persistProgress();
      final chestFull = widget.storage.canClaimExtraWordsChest;
      setState(() {});
      _showToast(
        chestFull
            ? '🎁 صندوق کلمات اضافی پر شد! بزن روش جایزه‌تو بگیر!'
            : earnedKey
                ? '🌟 کلمه اضافه «$word» (+۵ سکه و +۱ کلید 🔑!)'
                : '🌟 کلمه اضافه «$word» به صندوق رفت (+۵ سکه)',
        chestFull ? const Color(0xFF16A34A) : const Color(0xFFD97706),
      );
      return;
    }

    HapticFeedback.vibrate();
    _showToast('این کلمه تو جدول نیست!', const Color(0xFFDC2626));
  }

  Future<void> _buyGoldenClue() async {
    if (_foundWords.contains(_level.goldenWord)) {
      HapticFeedback.selectionClick();
      _showToast(
        'جواب سرنخ («${_level.goldenWord}») رو قبلاً پیدا کردی! ✅',
        const Color(0xFF0F766E),
      );
      return;
    }
    if (_clueRevealed) {
      _showMascotReaction(
        '💡 سرنخ کلمه طلایی: ${_level.goldenClue}',
        KhanDayiMood.clue,
      );
      return;
    }
    if (widget.storage.coins < GameStorage.clueHintCost) {
      _showToast(
        'سکه کافی نداری! (${GameStorage.clueHintCost} سکه لازمه)',
        const Color(0xFFDC2626),
      );
      return;
    }
    await widget.storage.addCoins(-GameStorage.clueHintCost);
    if (!mounted) return;
    setState(() {
      _clueRevealed = true;
    });
    _showMascotReaction(
      '💡 سرنخ کلمه طلایی: ${_level.goldenClue}',
      KhanDayiMood.clue,
    );
  }

  Future<void> _useRandomHint() async {
    if (widget.storage.coins < GameStorage.randomHintCost) {
      _showToast(
        'سکه کافی نداری! (${GameStorage.randomHintCost} سکه لازمه)',
        const Color(0xFFDC2626),
      );
      return;
    }

    final candidates = <String>[];
    for (int w = 0; w < _level.words.length; w++) {
      final word = _level.words[w];
      if (_foundWords.contains(word)) continue;
      for (int c = 0; c < word.length; c++) {
        final key = '$w:$c';
        if (!_revealedCells.contains(key)) {
          candidates.add(key);
        }
      }
    }

    if (candidates.isEmpty) return;

    final chosen = candidates[math.Random().nextInt(candidates.length)];
    await widget.storage.addCoins(-GameStorage.randomHintCost);
    setState(() {
      _revealedCells.add(chosen);
    });
    _checkAutoSolvedWords();
    await _persistProgress();
  }

  void _toggleTargetHintMode() {
    if (!_targetHintMode && widget.storage.coins < GameStorage.targetHintCost) {
      _showToast(
        'سکه کافی نداری! (${GameStorage.targetHintCost} سکه لازمه)',
        const Color(0xFFDC2626),
      );
      return;
    }
    setState(() {
      _targetHintMode = !_targetHintMode;
    });
    if (_targetHintMode) {
      _showToast('روی هر خونه‌ای که می‌خوای بزنی تا باز شه!', const Color(0xFFD97706));
    }
  }

  Future<void> _onCellTap(int wordIndex, int charIndex) async {
    if (!_targetHintMode) return;
    final key = '$wordIndex:$charIndex';
    if (_revealedCells.contains(key)) return;

    await widget.storage.addCoins(-GameStorage.targetHintCost);
    setState(() {
      _revealedCells.add(key);
      _targetHintMode = false;
    });
    _checkAutoSolvedWords();
    await _persistProgress();
  }

  void _checkAutoSolvedWords() {
    bool completed = false;
    for (int w = 0; w < _level.words.length; w++) {
      final word = _level.words[w];
      if (_foundWords.contains(word)) continue;
      final allRevealed = List.generate(word.length, (c) => '$w:$c')
          .every(_revealedCells.contains);
      if (allRevealed) {
        _foundWords.add(word);
        completed = true;
      }
    }
    if (completed && _foundWords.length == _level.words.length) {
      _handleLevelCompleted();
    }
  }

  Future<void> _handleLevelCompleted() async {
    await widget.storage.addCoins(_level.rewardCoins);
    final nextLevel = _levelId + 1;
    if (nextLevel <= widget.bundle.levels.length) {
      await widget.storage.unlockUpTo(nextLevel);
    }
    await widget.storage.clearLevelProgress(_levelId);

    if (!mounted) return;
    setState(() {});

    final isFinal = _levelId >= widget.bundle.levels.length;
    final isChapterEnd = _levelId % 20 == 0 || isFinal;

    if (isChapterEnd) {
      final chapterRewardClaimed =
          await widget.storage.claimChapterReward(_chapter.id);
      if (!mounted) return;
      final nextChapter =
          isFinal ? null : widget.bundle.chapterForLevel(_levelId + 1);
      final goNextChapter = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => ChapterCompleteScreen(
            completedChapter: _chapter,
            nextChapter: nextChapter,
            levelRewardCoins: _level.rewardCoins,
            chapterBonusCoins: widget.storage.chapterRewardCoins(_chapter.id),
            chapterBonusKeys: widget.storage.chapterRewardKeys(_chapter.id),
            chapterRewardNewlyClaimed: chapterRewardClaimed,
            nextLevelId: _levelId + 1,
          ),
        ),
      );
      if (!mounted) return;
      if (goNextChapter == true && !isFinal) {
        setState(() => _loadLevel(_levelId + 1));
      } else {
        Navigator.of(context).pop();
      }
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F2C3F),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFFF59E0B), width: 2),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AnimatedKhanDayiAvatar(
              size: 132,
              mood: KhanDayiMood.celebrate,
              accentColor: Color(0xFFFBBF24),
              showSparkles: true,
            ),
            const SizedBox(height: 8),
            Text(
              isFinal ? 'تبریک استاد بزرگ! 🏆' : 'مرحله $_levelId حل شد! 🎉',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFFFBBF24),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isFinal
                  ? 'همه ۱۰۰ مرحله خان‌دایی رو با موفقیت پشت سر گذاشتی!'
                  : 'دمت گرم! خان‌دایی کیف کرد.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '+${_level.rewardCoins} سکه جایزه',
                style: const TextStyle(
                  color: Color(0xFFFDE68A),
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  if (isFinal) {
                    Navigator.of(context).pop();
                  } else {
                    setState(() => _loadLevel(_levelId + 1));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B),
                  foregroundColor: const Color(0xFF1E293B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  isFinal ? 'بازگشت به خانه' : 'مرحله بعدی ←',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            _chapter.background,
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.55),
                  Colors.black.withValues(alpha: 0.35),
                  const Color(0xFF071A26).withValues(alpha: 0.85),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Top HUD
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.45),
                        ),
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'مرحله $_levelId',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              _chapter.title,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFFDE68A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  MansionHubScreen(storage: widget.storage),
                            ),
                          );
                          if (mounted) setState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B2536)
                                .withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: const Color(0xFFA855F7)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.vpn_key_rounded,
                                  color: Color(0xFFFBBF24), size: 18),
                              const SizedBox(width: 4),
                              Text(
                                '${widget.storage.keys}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      CoinShopPill(
                        coins: widget.storage.coins,
                        onTap: () => CoinShopSheet.show(
                          context,
                          storage: widget.storage,
                          onCoinsChanged: () {
                            if (mounted) setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Animated Khan-Dayi Reaction / Clue Banner (auto-hides after 10s)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SizeTransition(
                      sizeFactor: anim,
                      axisAlignment: -1.0,
                      child: child,
                    ),
                  ),
                  child: _mascotReaction != null
                      ? Padding(
                          key: ValueKey(_mascotReaction),
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
                          child: KhanDayiMascot(
                            compact: true,
                            title: _mascotMood == KhanDayiMood.celebrate
                                ? 'خان‌دایی ذوق کرد!'
                                : 'سرنخ خان‌دایی',
                            message: _mascotReaction!,
                            mood: _mascotMood,
                            onTap: _dismissMascotReaction,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),

                // Word Grid
                Expanded(
                  flex: 5,
                  child: WordGrid(
                    words: _level.words,
                    goldenWord: _level.goldenWord,
                    foundWords: _foundWords,
                    revealedCells: _revealedCells,
                    targetHintMode: _targetHintMode,
                    onCellTap: _onCellTap,
                  ),
                ),

                // Live Preview / Toast Banner
                SizedBox(
                  height: 46,
                  child: Center(
                    child: _previewWord.isNotEmpty
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 22, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF59E0B),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFF59E0B)
                                      .withValues(alpha: 0.5),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: Text(
                              _previewWord,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          )
                        : _statusToast != null
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _statusToastColor.withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  _statusToast!,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                  ),
                ),

                // Bottom Controls + Wheel
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 4, 10, 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Right side (RTL): Golden Clue (15) + Random Letter (25)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Builder(
                            builder: (_) {
                              final goldenFound =
                                  _foundWords.contains(_level.goldenWord);
                              return _buildActionFab(
                                icon: goldenFound
                                    ? Icons.check_circle_rounded
                                    : Icons.tips_and_updates_rounded,
                                title: 'سرنخ',
                                costLabel: goldenFound
                                    ? 'پیدا شد'
                                    : (_clueRevealed
                                        ? 'باز شد'
                                        : '${GameStorage.clueHintCost}'),
                                active: goldenFound || _clueRevealed,
                                activeColor: goldenFound
                                    ? const Color(0xFF16A34A)
                                    : const Color(0xFFF59E0B),
                                onTap: _buyGoldenClue,
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          _buildActionFab(
                            icon: Icons.lightbulb_rounded,
                            title: 'یک حرف',
                            costLabel: '${GameStorage.randomHintCost}',
                            active: false,
                            onTap: _useRandomHint,
                          ),
                        ],
                      ),

                      const SizedBox(width: 6),

                      // Center Letter Wheel (scales down gracefully on narrow screens)
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: LetterWheel(
                            letters: _wheelLetters,
                            chapterId: _chapter.id,
                            accentColor: const Color(0xFFF59E0B),
                            onSelectionChanged: (w) =>
                                setState(() => _previewWord = w),
                            onWordSubmitted: _onWordSubmitted,
                            onShuffle: _shuffleLetters,
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      // Left side (RTL): Extra Words Chest + Target Cell (40)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildActionFab(
                            icon: Icons.inventory_2_rounded,
                            title: 'اضافی',
                            costLabel:
                                '${widget.storage.extraWordsChestCount}/${widget.storage.extraWordsChestTarget}',
                            active: widget.storage.canClaimExtraWordsChest,
                            activeColor: const Color(0xFF22C55E),
                            onTap: () async {
                              final claimed = await ExtraWordsChestDialog.show(
                                context,
                                storage: widget.storage,
                                currentLevelBonusWords: _foundBonusWords,
                              );
                              if (!mounted) return;
                              setState(() {});
                              if (claimed > 0) {
                                _showToast(
                                  '🎉 +$claimed سکه از صندوق کلمات اضافی گرفتی!',
                                  const Color(0xFF16A34A),
                                );
                              }
                            },
                          ),
                          const SizedBox(height: 10),
                          _buildActionFab(
                            icon: Icons.touch_app_rounded,
                            title: 'انتخاب خانه',
                            costLabel: '${GameStorage.targetHintCost}',
                            active: _targetHintMode,
                            onTap: _toggleTargetHintMode,
                          ),
                        ],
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

  Widget _buildActionFab({
    required IconData icon,
    required String title,
    required String costLabel,
    required bool active,
    Color activeColor = const Color(0xFFF59E0B),
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active
                    ? activeColor
                    : const Color(0xFF0B2536).withValues(alpha: 0.9),
                border: Border.all(
                  color: active ? Colors.white : const Color(0xFFF59E0B),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (active ? activeColor : Colors.black)
                        .withValues(alpha: 0.4),
                    blurRadius: active ? 12 : 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: active ? Colors.white : const Color(0xFFFBBF24),
                size: 24,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
              decoration: BoxDecoration(
                color: active
                    ? activeColor.withValues(alpha: 0.9)
                    : Colors.black.withValues(alpha: 0.68),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                costLabel,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : const Color(0xFFFDE68A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
