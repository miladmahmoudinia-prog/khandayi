import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/game_models.dart';
import '../services/game_storage.dart';
import '../widgets/khandayi_mascot.dart';
import '../widgets/letter_wheel.dart';
import '../widgets/word_grid.dart';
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

  @override
  void initState() {
    super.initState();
    _loadLevel(widget.initialLevelId);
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
    setState(() {
      _wheelLetters.shuffle(math.Random());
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
      if (isKeyMilestoneLevel && word == _level.goldenWord) {
        final claimed = await widget.storage.claimGoldenWord(_levelId);
        if (mounted && claimed) {
          setState(() {
            _mascotMood = KhanDayiMood.celebrate;
            _mascotReaction =
                'آفرین! کلمه‌ی کلیدی این مرحلهٔ ویژه («$word») رو پیدا کردی: +۱ کلید 🔑 و +۱۰ سکه!';
          });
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
      setState(() {});
      _showToast(
        earnedKey
            ? '🌟 کلمه اضافه «$word» (+۵ سکه و +۱ کلید 🔑!)'
            : '🌟 کلمه اضافه «$word» (+۵ سکه)',
        const Color(0xFFD97706),
      );
      return;
    }

    HapticFeedback.vibrate();
    _showToast('این کلمه تو جدول نیست!', const Color(0xFFDC2626));
  }

  Future<void> _buyGoldenClue() async {
    if (_clueRevealed) {
      setState(() {
        _mascotMood = KhanDayiMood.clue;
        _mascotReaction = '💡 سرنخ کلمه طلایی: ${_level.goldenClue}';
      });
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
      _mascotMood = KhanDayiMood.clue;
      _mascotReaction = '💡 سرنخ کلمه طلایی: ${_level.goldenClue}';
    });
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
            ClipOval(
              child: Image.asset(
                'assets/images/khandayi_action.webp',
                width: 92,
                height: 92,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 12),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 11, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0B2536).withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: const Color(0xFFF59E0B)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.monetization_on_rounded,
                                color: Color(0xFFFBBF24), size: 19),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.storage.coins}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Animated Khan-Dayi Reaction / Clue Banner
                if (_mascotReaction != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
                    child: KhanDayiMascot(
                      compact: true,
                      title: _mascotMood == KhanDayiMood.celebrate
                          ? 'خان‌دایی ذوق کرد!'
                          : 'سرنخ خان‌دایی',
                      message: _mascotReaction!,
                      mood: _mascotMood,
                      onTap: () => setState(() => _mascotReaction = null),
                    ),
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
                      // Left Column (RTL: Right side): Golden Clue (15) + Random Letter (25)
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildActionFab(
                            icon: Icons.tips_and_updates_rounded,
                            label: _clueRevealed
                                ? 'سرنخ'
                                : '${GameStorage.clueHintCost}',
                            active: _clueRevealed,
                            onTap: _buyGoldenClue,
                          ),
                          const SizedBox(height: 10),
                          _buildActionFab(
                            icon: Icons.lightbulb_rounded,
                            label: '${GameStorage.randomHintCost}',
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
                            accentColor: const Color(0xFFF59E0B),
                            onSelectionChanged: (w) =>
                                setState(() => _previewWord = w),
                            onWordSubmitted: _onWordSubmitted,
                            onShuffle: _shuffleLetters,
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      // Right Hint (RTL: Left side): Target Cell (40 coins)
                      _buildActionFab(
                        icon: Icons.touch_app_rounded,
                        label: '${GameStorage.targetHintCost}',
                        active: _targetHintMode,
                        onTap: _toggleTargetHintMode,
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
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? const Color(0xFFF59E0B)
                  : const Color(0xFF0B2536).withValues(alpha: 0.88),
              border: Border.all(
                color: active ? Colors.white : const Color(0xFFF59E0B),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: active ? const Color(0xFF1E293B) : const Color(0xFFFBBF24),
              size: 26,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFDE68A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
