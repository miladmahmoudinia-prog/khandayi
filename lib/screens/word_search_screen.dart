import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/game_storage.dart';
import '../widgets/khandayi_mascot.dart';
import '../utils/persian_digits.dart';

class _WordSearchPack {
  final String theme;
  final List<String> words;

  const _WordSearchPack({required this.theme, required this.words});
}

class _GridCell {
  final int row;
  final int col;

  const _GridCell(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      other is _GridCell && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);
}

class _PlacedWord {
  final String word;
  final List<_GridCell> cells;

  const _PlacedWord({required this.word, required this.cells});
}

/// Phase 2 Mini-Game: Persian Word Search ("جست‌وجوی کلمات").
/// Supports smooth 8-direction drag selection (horizontal, vertical, diagonal).
class WordSearchScreen extends StatefulWidget {
  final GameStorage storage;

  const WordSearchScreen({super.key, required this.storage});

  @override
  State<WordSearchScreen> createState() => _WordSearchScreenState();
}

class _WordSearchScreenState extends State<WordSearchScreen> {
  static const int _gridSize = 12;
  static const int _hintCost = 20;
  static const int _roundRewardCoins = 10;

  static const List<String> _fillerLetters = [
    'ا', 'ب', 'پ', 'ت', 'ج', 'چ', 'ح', 'خ', 'د', 'ر', 'ز', 'س',
    'ش', 'ص', 'ع', 'ف', 'ک', 'گ', 'ل', 'م', 'ن', 'و', 'ه', 'ی',
  ];

  static const List<Color> _wordColors = [
    Color(0xFF2EC4B6),
    Color(0xFFF59E0B),
    Color(0xFFA855F7),
    Color(0xFF38BDF8),
    Color(0xFFFB7185),
    Color(0xFF4ADE80),
  ];

  static const List<_WordSearchPack> _packs = [
    _WordSearchPack(
      theme: 'شاعران ایرانی',
      words: ['فردوسی', 'سعدی', 'حافظ', 'مولوی'],
    ),
    _WordSearchPack(
      theme: 'بازیکنان فوتبال',
      words: ['رونالدو', 'مسی', 'دایی', 'نیمار'],
    ),
    _WordSearchPack(
      theme: 'شهرهای ایران',
      words: ['شیراز', 'اصفهان', 'تبریز', 'تهران'],
    ),
    _WordSearchPack(
      theme: 'میوه‌های خوشمزه',
      words: ['انار', 'گیلاس', 'هلو', 'پرتقال'],
    ),
    _WordSearchPack(
      theme: 'حیوانات وحشی',
      words: ['شیر', 'پلنگ', 'گرگ', 'عقاب'],
    ),
    _WordSearchPack(
      theme: 'غذاهای ایرانی',
      words: ['کباب', 'فسنجان', 'قرمه', 'آش'],
    ),
    _WordSearchPack(
      theme: 'سازهای موسیقی',
      words: ['سنتور', 'کمانچه', 'تار', 'ویولن'],
    ),
    _WordSearchPack(
      theme: 'ورزش‌های پرطرفدار',
      words: ['فوتبال', 'کشتی', 'والیبال', 'شنا'],
    ),
    _WordSearchPack(
      theme: 'سیارات و فضا',
      words: ['مریخ', 'زهره', 'مشتری', 'کیهان'],
    ),
    _WordSearchPack(
      theme: 'گل‌های زیبا',
      words: ['نرگس', 'لاله', 'شقایق', 'یاس'],
    ),
    _WordSearchPack(
      theme: 'رنگ‌های شاد',
      words: ['فیروزه', 'بنفش', 'نارنجی', 'طلایی'],
    ),
    _WordSearchPack(
      theme: 'گنجینه عمارت',
      words: ['الماس', 'یاقوت', 'صندوق', 'کلید'],
    ),
    _WordSearchPack(
      theme: 'دریا و اقیانوس',
      words: ['نهنگ', 'مرجان', 'کوسه', 'صدف'],
    ),
    _WordSearchPack(
      theme: 'کوه‌ها و طبیعت',
      words: ['دماوند', 'سبلان', 'جنگل', 'آبشار'],
    ),
    _WordSearchPack(
      theme: 'شیرینی‌های ایرانی',
      words: ['باقلوا', 'زولبیا', 'گز', 'سوهان'],
    ),
    _WordSearchPack(
      theme: 'پرندگان زیبا',
      words: ['طوطی', 'سیمرغ', 'قناری', 'کبوتر'],
    ),
    _WordSearchPack(
      theme: 'مشاغل و هنرها',
      words: ['نجار', 'نقاش', 'خیاط', 'پزشک'],
    ),
    _WordSearchPack(
      theme: 'وسایل سفر',
      words: ['چمدان', 'قطار', 'هواپیما', 'نقشه'],
    ),
    _WordSearchPack(
      theme: 'فصل‌ها و آب‌وهوا',
      words: ['باران', 'برف', 'توفان', 'نسیم'],
    ),
    _WordSearchPack(
      theme: 'ادبیات و داستان',
      words: ['شاهنامه', 'گلستان', 'بوستان', 'مثنوی'],
    ),
  ];

  late int _roundIndex;
  late List<List<String>> _grid;
  late List<_PlacedWord> _placedWords;
  final Map<String, List<_GridCell>> _foundWordCells = {};
  final Map<String, Color> _foundWordColors = {};

  _GridCell? _dragStart;
  List<_GridCell> _dragPath = const [];
  final Set<_GridCell> _hintedCells = {};
  bool _roundCompleted = false;

  @override
  void initState() {
    super.initState();
    _roundIndex = widget.storage.wordSearchSolvedCount;
    _setupRound();
    _restoreState();
  }

  void _restoreState() {
    final saved = widget.storage.loadMiniGameState('word_search');
    if (saved['roundIndex'] != _roundIndex) return;
    final foundWords =
        (saved['foundWords'] as List?)?.cast<String>() ?? const [];
    for (final word in foundWords) {
      final match = _placedWords.where((p) => p.word == word);
      if (match.isNotEmpty && !_foundWordCells.containsKey(word)) {
        final placed = match.first;
        final color = _wordColors[_foundWordCells.length % _wordColors.length];
        _foundWordCells[word] = List<_GridCell>.from(placed.cells);
        _foundWordColors[word] = color;
      }
    }
  }

  Future<void> _saveState() async {
    await widget.storage.saveMiniGameState('word_search', {
      'roundIndex': _roundIndex,
      'foundWords': _foundWordCells.keys.toList(),
    });
  }

  _WordSearchPack get _currentPack => _packs[_roundIndex % _packs.length];

  void _setupRound() {
    final pack = _currentPack;
    final rng = math.Random(_roundIndex * 9973 + 137);

    // 8 directions: horizontal, vertical, and diagonal.
    const directions = [
      (0, -1), // RTL horizontal (natural Persian)
      (1, 0),  // top to bottom
      (1, -1), // diagonal down-left
      (1, 1),  // diagonal down-right
      (0, 1),  // LTR horizontal
      (-1, 0), // bottom to top
      (-1, -1), // diagonal up-left
      (-1, 1), // diagonal up-right
    ];

    List<List<String>> board =
        List.generate(_gridSize, (_) => List.filled(_gridSize, ''));
    List<_PlacedWord> placed = [];

    // Sort longest words first for higher placement success.
    final sortedWords = [...pack.words]
      ..sort((a, b) => b.length.compareTo(a.length));

    for (final word in sortedWords) {
      final chars = word.split('');
      bool success = false;

      for (int attempt = 0; attempt < 180; attempt++) {
        final dir = directions[rng.nextInt(directions.length)];
        final dr = dir.$1;
        final dc = dir.$2;

        final startRow = rng.nextInt(_gridSize);
        final startCol = rng.nextInt(_gridSize);
        final endRow = startRow + dr * (chars.length - 1);
        final endCol = startCol + dc * (chars.length - 1);

        if (endRow < 0 ||
            endRow >= _gridSize ||
            endCol < 0 ||
            endCol >= _gridSize) {
          continue;
        }

        bool fits = true;
        final cells = <_GridCell>[];
        for (int i = 0; i < chars.length; i++) {
          final r = startRow + dr * i;
          final c = startCol + dc * i;
          final existing = board[r][c];
          if (existing.isNotEmpty && existing != chars[i]) {
            fits = false;
            break;
          }
          cells.add(_GridCell(r, c));
        }

        if (fits) {
          for (int i = 0; i < chars.length; i++) {
            board[cells[i].row][cells[i].col] = chars[i];
          }
          placed.add(_PlacedWord(word: word, cells: cells));
          success = true;
          break;
        }
      }

      if (!success) {
        // Fallback linear scan to guarantee placement.
        outer:
        for (int r = 0; r < _gridSize; r++) {
          for (int c = 0; c < _gridSize; c++) {
            for (final dir in directions) {
              final dr = dir.$1;
              final dc = dir.$2;
              final endR = r + dr * (chars.length - 1);
              final endC = c + dc * (chars.length - 1);
              if (endR < 0 ||
                  endR >= _gridSize ||
                  endC < 0 ||
                  endC >= _gridSize) {
                continue;
              }
              bool fits = true;
              final cells = <_GridCell>[];
              for (int i = 0; i < chars.length; i++) {
                final nr = r + dr * i;
                final nc = c + dc * i;
                if (board[nr][nc].isNotEmpty && board[nr][nc] != chars[i]) {
                  fits = false;
                  break;
                }
                cells.add(_GridCell(nr, nc));
              }
              if (fits) {
                for (int i = 0; i < chars.length; i++) {
                  board[cells[i].row][cells[i].col] = chars[i];
                }
                placed.add(_PlacedWord(word: word, cells: cells));
                break outer;
              }
            }
          }
        }
      }
    }

    // Fill remaining empty cells with Persian letters.
    for (int r = 0; r < _gridSize; r++) {
      for (int c = 0; c < _gridSize; c++) {
        if (board[r][c].isEmpty) {
          board[r][c] = _fillerLetters[rng.nextInt(_fillerLetters.length)];
        }
      }
    }

    _grid = board;
    _placedWords = placed;
    _foundWordCells.clear();
    _foundWordColors.clear();
    _dragStart = null;
    _dragPath = const [];
    _hintedCells.clear();
    _roundCompleted = false;
  }

  _GridCell? _cellFromLocalOffset(Offset localPos, double boardSize) {
    if (localPos.dx < 0 ||
        localPos.dy < 0 ||
        localPos.dx >= boardSize ||
        localPos.dy >= boardSize) {
      return null;
    }
    final cellSize = boardSize / _gridSize;
    final col = (localPos.dx / cellSize).floor().clamp(0, _gridSize - 1);
    final row = (localPos.dy / cellSize).floor().clamp(0, _gridSize - 1);
    return _GridCell(row, col);
  }

  List<_GridCell> _computeLinePath(
    _GridCell start,
    Offset localPos,
    double boardSize,
  ) {
    final cellSize = boardSize / _gridSize;
    final startCenter = Offset(
      (start.col + 0.5) * cellSize,
      (start.row + 0.5) * cellSize,
    );
    final dx = localPos.dx - startCenter.dx;
    final dy = localPos.dy - startCenter.dy;
    final dist = math.sqrt(dx * dx + dy * dy);

    if (dist < cellSize * 0.35) {
      return [start];
    }

    // Quantize angle to the nearest 45-degree sector (8 directions).
    final angle = math.atan2(dy, dx);
    final sector = (angle / (math.pi / 4)).round();
    final snappedAngle = sector * (math.pi / 4);
    final dc = math.cos(snappedAngle).round();
    final dr = math.sin(snappedAngle).round();

    if (dr == 0 && dc == 0) return [start];

    final stepPixels =
        (dr != 0 && dc != 0) ? cellSize * math.sqrt2 : cellSize;
    final steps = (dist / stepPixels).round();

    final path = <_GridCell>[start];
    for (int i = 1; i <= steps; i++) {
      final nr = start.row + dr * i;
      final nc = start.col + dc * i;
      if (nr < 0 || nr >= _gridSize || nc < 0 || nc >= _gridSize) break;
      path.add(_GridCell(nr, nc));
    }
    return path;
  }

  String get _currentDragWord =>
      _dragPath.map((c) => _grid[c.row][c.col]).join();

  void _onPointerDown(Offset localPosition, double boardSize) {
    if (_roundCompleted) return;
    final cell = _cellFromLocalOffset(localPosition, boardSize);
    if (cell == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _dragStart = cell;
      _dragPath = [cell];
    });
  }

  void _onPointerMove(Offset localPosition, double boardSize) {
    if (_roundCompleted || _dragStart == null) return;
    final nextPath =
        _computeLinePath(_dragStart!, localPosition, boardSize);
    if (nextPath.length != _dragPath.length ||
        (nextPath.isNotEmpty &&
            _dragPath.isNotEmpty &&
            nextPath.last != _dragPath.last)) {
      HapticFeedback.selectionClick();
      setState(() {
        _dragPath = nextPath;
      });
    }
  }

  Future<void> _onPanEnd() async {
    if (_roundCompleted || _dragPath.isEmpty) {
      setState(() {
        _dragStart = null;
        _dragPath = const [];
      });
      return;
    }

    final forward = _currentDragWord;
    final backward = forward.split('').reversed.join();

    String? matchedWord;
    for (final placed in _placedWords) {
      if (_foundWordCells.containsKey(placed.word)) continue;
      if (placed.word == forward || placed.word == backward) {
        matchedWord = placed.word;
        break;
      }
    }

    if (matchedWord != null) {
      HapticFeedback.mediumImpact();
      final color = _wordColors[_foundWordCells.length % _wordColors.length];
      setState(() {
        _foundWordCells[matchedWord!] = List<_GridCell>.from(_dragPath);
        _foundWordColors[matchedWord] = color;
        _hintedCells.clear();
        _dragStart = null;
        _dragPath = const [];
      });

      if (_foundWordCells.length == _placedWords.length) {
        await _handleRoundWin();
      } else {
        await _saveState();
      }
    } else {
      setState(() {
        _dragStart = null;
        _dragPath = const [];
      });
    }
  }

  Future<void> _handleRoundWin() async {
    HapticFeedback.heavyImpact();
    setState(() => _roundCompleted = true);
    final stageIndex = _roundIndex % _packs.length;
    final earnedKey = ((stageIndex + 1) % 4 == 0);
    final rewarded = await widget.storage.claimMiniGameStageReward(
      'word_search',
      stageIndex,
      coins: _roundRewardCoins,
      keys: earnedKey ? 1 : 0,
    );
    if (widget.storage.wordSearchSolvedCount < _packs.length) {
      await widget.storage.incrementWordSearchSolved();
    }
    await widget.storage.clearMiniGameState('word_search');

    if (!mounted) return;
    final rewardText = rewarded
        ? (earnedKey
            ? '\n\n\u2066+${_roundRewardCoins.fa}\u2069 سکه 🪙\n\u2066+۱\u2069 کلید طلایی 🔑'
            : '\n\n\u2066+${_roundRewardCoins.fa}\u2069 سکه 🪙')
        : '\n\nپاداش این مرحله قبلاً دریافت شده است ✅';

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F2C3F),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFF2EC4B6), width: 1.5),
        ),
        title: const Text(
          'آفرین! جدول کامل شد 🎉',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'همه‌ی کلمه‌های موضوع «${_currentPack.theme}» رو پیدا کردی!$rewardText',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, height: 1.6),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2EC4B6),
              foregroundColor: const Color(0xFF071A26),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _roundIndex++;
                _setupRound();
              });
            },
            icon: const Icon(Icons.arrow_back_rounded),
            label: const Text(
              'مرحله بعدی',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _useHint() async {
    if (_roundCompleted) return;
    final remaining = _placedWords
        .where((w) => !_foundWordCells.containsKey(w.word))
        .toList();
    if (remaining.isEmpty) return;

    _GridCell? nextHintCell;
    for (final word in remaining) {
      for (final cell in word.cells) {
        if (!_hintedCells.contains(cell)) {
          nextHintCell = cell;
          break;
        }
      }
      if (nextHintCell != null) break;
    }

    if (nextHintCell == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('همهٔ حروف کلمه‌های باقی‌مانده علامت‌گذاری شده‌اند!'),
          backgroundColor: Color(0xFF0F766E),
        ),
      );
      return;
    }

    if (widget.storage.coins < _hintCost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('سکه کافی نداری! برای راهنما ۲۰ سکه لازمه 🪙'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    HapticFeedback.lightImpact();
    await widget.storage.addCoins(-_hintCost);
    if (!mounted) return;
    setState(() {
      _hintedCells.add(nextHintCell!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final boardSize =
        math.min(MediaQuery.of(context).size.width - 32, 370.0);
    final foundCount = _foundWordCells.length;
    final totalCount = _placedWords.length;

    return Scaffold(
      backgroundColor: const Color(0xFF071A26),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2536),
        title: Text(
          'جست‌وجوی کلمات • مرحله ${((_roundIndex % _packs.length) + 1).fa} از ${_packs.length.fa}',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F2C3F),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.6),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: Color(0xFFF59E0B),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.storage.coins.fa,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: _dragStart != null
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            children: [
              // Overall stage progress bar (X of 20)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'پیشرفت اتاق: ${widget.storage.wordSearchSolvedCount.clamp(0, _packs.length).fa} از ${_packs.length.fa} مرحله',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Text(
                          'هر ۴ مرحله: +۱ کلید 🔑',
                          style: TextStyle(
                            color: Color(0xFFFBBF24),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (widget.storage.wordSearchSolvedCount /
                                _packs.length)
                            .clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF14B8A6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              KhanDayiMascot(
                compact: true,
                mood: _roundCompleted
                    ? KhanDayiMood.celebrate
                    : KhanDayiMood.clue,
                title: 'موضوع: ${_currentPack.theme} (مرحله ${(_roundIndex + 1).fa})',
                message:
                    'اسم‌های پنهان مربوط به «${_currentPack.theme}» رو توی جدول پیدا کن و بکش! (${foundCount.fa} از ${totalCount.fa})',
              ),
              const SizedBox(height: 12),

              // Hidden Word Slots (fill in as you discover them in the grid!)
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _placedWords.map((placed) {
                  final found = _foundWordCells.containsKey(placed.word);
                  final accent =
                      _foundWordColors[placed.word] ?? const Color(0xFF2EC4B6);
                  final chars = placed.word.split('');
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: found
                          ? accent.withValues(alpha: 0.16)
                          : const Color(0xFF0F2C3F),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: found ? accent : Colors.white12,
                        width: found ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: chars.map((ch) {
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 24,
                          height: 26,
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: found
                                ? accent.withValues(alpha: 0.28)
                                : const Color(0xFF071A26),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: found
                                  ? accent
                                  : Colors.white.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Text(
                            found ? ch : '',
                            style: TextStyle(
                              color: found ? Colors.white : Colors.transparent,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              // Live selection preview + Hint button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _dragPath.isNotEmpty
                          ? const Color(0xFF2EC4B6).withValues(alpha: 0.22)
                          : const Color(0xFF0F2C3F),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _dragPath.isNotEmpty
                            ? const Color(0xFF2EC4B6)
                            : Colors.white12,
                      ),
                    ),
                    child: Text(
                      _dragPath.isNotEmpty
                          ? _currentDragWord
                          : 'روی جدول بکش...',
                      style: TextStyle(
                        color: _dragPath.isNotEmpty
                            ? Colors.white
                            : Colors.white54,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _useHint,
                    style: TextButton.styleFrom(
                      backgroundColor:
                          const Color(0xFFF59E0B).withValues(alpha: 0.16),
                      foregroundColor: const Color(0xFFFBBF24),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.lightbulb_rounded, size: 18),
                    label: const Text(
                      'راهنما (۲۰ 🪙)',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Interactive 7x7 Word Search Grid
              Center(
                child: Container(
                  width: boardSize,
                  height: boardSize,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F2C3F),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF2EC4B6).withValues(alpha: 0.45),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Listener(
                        behavior: HitTestBehavior.opaque,
                        onPointerDown: (e) =>
                            _onPointerDown(e.localPosition, boardSize),
                        onPointerMove: (e) =>
                            _onPointerMove(e.localPosition, boardSize),
                        onPointerUp: (_) => _onPanEnd(),
                        onPointerCancel: (_) => _onPanEnd(),
                        child: Stack(
                          children: [
                            // Highlight capsules for found words & active drag
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _WordSearchPathPainter(
                                  gridSize: _gridSize,
                                  foundPaths: _foundWordCells,
                                  foundColors: _foundWordColors,
                                  activePath: _dragPath,
                                ),
                              ),
                            ),
                            // Letter tiles
                            Column(
                              children: List.generate(_gridSize, (r) {
                                return Expanded(
                                  child: Row(
                                    children: List.generate(_gridSize, (c) {
                                      final cell = _GridCell(r, c);
                                      final isSelected =
                                          _dragPath.contains(cell);
                                      final isHinted =
                                          _hintedCells.contains(cell);
                                      return Expanded(
                                        child: Container(
                                          margin: const EdgeInsets.all(2),
                                          decoration: isHinted
                                              ? BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color:
                                                        const Color(0xFFFBBF24),
                                                    width: 2.2,
                                                  ),
                                                  color: const Color(0xFFF59E0B)
                                                      .withValues(alpha: 0.25),
                                                )
                                              : null,
                                          alignment: Alignment.center,
                                          child: Text(
                                            _grid[r][c],
                                            style: TextStyle(
                                              color: isSelected
                                                  ? const Color(0xFF071A26)
                                                  : Colors.white,
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WordSearchPathPainter extends CustomPainter {
  final int gridSize;
  final Map<String, List<_GridCell>> foundPaths;
  final Map<String, Color> foundColors;
  final List<_GridCell> activePath;

  _WordSearchPathPainter({
    required this.gridSize,
    required this.foundPaths,
    required this.foundColors,
    required this.activePath,
  });

  Offset _cellCenter(_GridCell cell, double cellSize) => Offset(
        (cell.col + 0.5) * cellSize,
        (cell.row + 0.5) * cellSize,
      );

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / gridSize;
    final strokeWidth = cellSize * 0.68;

    // Draw found word capsules.
    for (final entry in foundPaths.entries) {
      final path = entry.value;
      if (path.isEmpty) continue;
      final color = foundColors[entry.key] ?? const Color(0xFF2EC4B6);
      final paint = Paint()
        ..color = color.withValues(alpha: 0.35)
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final start = _cellCenter(path.first, cellSize);
      final end = _cellCenter(path.last, cellSize);
      if (path.length == 1) {
        canvas.drawCircle(start, strokeWidth / 2, paint..style = PaintingStyle.fill);
      } else {
        canvas.drawLine(start, end, paint);
      }
    }

    // Draw active drag capsule.
    if (activePath.isNotEmpty) {
      final paint = Paint()
        ..color = const Color(0xFF2EC4B6).withValues(alpha: 0.82)
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final start = _cellCenter(activePath.first, cellSize);
      final end = _cellCenter(activePath.last, cellSize);
      if (activePath.length == 1) {
        canvas.drawCircle(start, strokeWidth / 2, paint..style = PaintingStyle.fill);
      } else {
        canvas.drawLine(start, end, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WordSearchPathPainter oldDelegate) => true;
}
