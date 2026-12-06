import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/game_storage.dart';
import '../utils/persian_digits.dart';

class _CodewordPuzzle {
  final String title;
  // '#' means black/blocked cell; Persian letter means solution char
  final List<String> rows;
  final Set<String> starterLetters;

  const _CodewordPuzzle({
    required this.title,
    required this.rows,
    required this.starterLetters,
  });
}

/// «جدول رمزی» (Codeword) — ترکیب جدول متقاطع و رمزگشایی عددی (بدون سرنخ متنی)
class CodewordScreen extends StatefulWidget {
  final GameStorage storage;

  const CodewordScreen({super.key, required this.storage});

  @override
  State<CodewordScreen> createState() => _CodewordScreenState();
}

class _CodewordScreenState extends State<CodewordScreen> {
  // هر سطر و ستون کلمات واقعی فارسی می‌سازد (در حالت RTL از راست به چپ خوانده می‌شود)
  static const List<_CodewordPuzzle> _puzzles = [
    _CodewordPuzzle(
      title: 'رمز اول: طبیعت و زندگی',
      rows: [
        'باران',
        'ا#و#ا',
        'درد#م',
        'ا####',
        'مادر#',
      ],
      starterLetters: {'ا', 'ر', 'م'},
    ),
    _CodewordPuzzle(
      title: 'رمز دوم: آسمان و هنر',
      rows: [
        'ستاره',
        'ر#ب#ن',
        'مار#ر',
        'ا#ی#ی',
      ],
      starterLetters: {'ر', 'ا', 'س'},
    ),
    _CodewordPuzzle(
      title: 'رمز سوم: شهر و زمان',
      rows: [
        'شیراز',
        'ه#و#م',
        'راز#ا',
        '####ن',
      ],
      starterLetters: {'ر', 'ا', 'ز'},
    ),
  ];

  static const List<List<String>> _keyboardRows = [
    ['ض', 'ص', 'ث', 'ق', 'ف', 'غ', 'ع', 'ه', 'خ', 'ح', 'ج'],
    ['ش', 'س', 'ی', 'ب', 'ل', 'ا', 'ت', 'ن', 'م', 'ک', 'گ'],
    ['ظ', 'ط', 'ز', 'ر', 'ذ', 'د', 'پ', 'و', 'چ', 'ژ', 'آ'],
  ];

  late int _puzzleIndex;
  late Map<String, int> _letterToNum;
  late Map<int, String> _numToSolution;
  final Map<int, String> _userMapping = {};
  final Set<int> _lockedNums = {};
  final Set<int> _wrongNums = {};
  int? _selectedNum;
  String? _statusMsg;
  bool _solved = false;

  _CodewordPuzzle get _puzzle => _puzzles[_puzzleIndex % _puzzles.length];

  @override
  void initState() {
    super.initState();
    _puzzleIndex = widget.storage.codewordSolvedCount;
    _initPuzzle();
  }

  void _initPuzzle() {
    _letterToNum = {};
    _numToSolution = {};
    _userMapping.clear();
    _lockedNums.clear();
    _wrongNums.clear();
    _selectedNum = null;
    _statusMsg = null;
    _solved = false;

    int nextNum = 1;
    for (final row in _puzzle.rows) {
      for (final ch in row.split('')) {
        if (ch == '#') continue;
        if (!_letterToNum.containsKey(ch)) {
          _letterToNum[ch] = nextNum;
          _numToSolution[nextNum] = ch;
          nextNum++;
        }
      }
    }

    for (final starter in _puzzle.starterLetters) {
      final num = _letterToNum[starter];
      if (num != null) {
        _userMapping[num] = starter;
        _lockedNums.add(num);
      }
    }
  }

  void _selectNumber(int num) {
    if (_solved || _lockedNums.contains(num)) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selectedNum = num;
      _statusMsg = null;
    });
  }

  void _assignLetter(String letter) {
    if (_solved || _selectedNum == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      // Remove if already assigned to another unlocked number
      final existingKey = _userMapping.entries
          .where((e) => e.value == letter && !_lockedNums.contains(e.key))
          .map((e) => e.key)
          .firstOrNull;
      if (existingKey != null) {
        _userMapping.remove(existingKey);
      }
      _userMapping[_selectedNum!] = letter;
      _wrongNums.remove(_selectedNum);
      _statusMsg = null;
    });
  }

  void _clearSelected() {
    if (_solved || _selectedNum == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _userMapping.remove(_selectedNum);
      _wrongNums.remove(_selectedNum);
    });
  }

  Future<void> _checkSolution() async {
    if (_solved) return;
    int wrong = 0;
    int empty = 0;
    final newWrong = <int>{};
    final newCorrect = <int>{};
    for (final entry in _numToSolution.entries) {
      final guess = _userMapping[entry.key];
      if (guess == null) {
        empty++;
      } else if (guess != entry.value) {
        wrong++;
        newWrong.add(entry.key);
      } else {
        newCorrect.add(entry.key);
      }
    }

    if (empty == 0 && wrong == 0) {
      HapticFeedback.heavyImpact();
      await widget.storage.incrementCodewordSolved();
      await widget.storage.addCoins(40);
      await widget.storage.addKeys(1);
      if (!mounted) return;
      setState(() {
        _wrongNums.clear();
        _lockedNums.addAll(newCorrect);
        _solved = true;
        _selectedNum = null;
        _statusMsg = 'فوق‌العاده! کل جدول رمزگشایی شد (\u2066+۴۰\u2069 سکه و \u2066+۱\u2069 کلید 🔑)';
      });
    } else {
      HapticFeedback.vibrate();
      setState(() {
        _wrongNums
          ..clear()
          ..addAll(newWrong);
        _lockedNums.addAll(newCorrect);
        if (_selectedNum != null && _lockedNums.contains(_selectedNum)) {
          _selectedNum = null;
        }
        _statusMsg = wrong > 0
            ? 'خانه‌های قرمز (${wrong.fa} عدد) اشتباهند! ${empty.fa} عدد هم خالی مانده.'
            : 'تا الان همه درست و سبز شدند؛ فقط ${empty.fa} عدد باقی مونده!';
      });
    }
  }

  Future<void> _revealOneHint() async {
    if (_solved) return;
    if (widget.storage.coins < 30) {
      setState(() => _statusMsg = 'برای رمزگشایی یک عدد ۳۰ سکه لازمه!');
      return;
    }
    final targetNum = _selectedNum ??
        _numToSolution.keys
            .where((n) => _userMapping[n] != _numToSolution[n])
            .firstOrNull;
    if (targetNum == null) return;

    await widget.storage.addCoins(-30);
    if (!mounted) return;
    setState(() {
      _userMapping[targetNum] = _numToSolution[targetNum]!;
      _lockedNums.add(targetNum);
      _selectedNum = null;
      _statusMsg = '💡 عدد ${targetNum.fa} برابر با حرف «${_numToSolution[targetNum]}» است!';
    });
  }

  void _nextPuzzle() {
    setState(() {
      _puzzleIndex = widget.storage.codewordSolvedCount;
      _initPuzzle();
    });
  }

  @override
  Widget build(BuildContext context) {
    final usedLetters = _userMapping.values.toSet();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF071A26),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0B2536),
          title: Text(
            'جدول رمزی • مرحله ${(_puzzleIndex + 1).fa}',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: 'رمزگشایی ۱ عدد (۳۰ سکه)',
              onPressed: _revealOneHint,
              icon: const Icon(Icons.lightbulb_outline_rounded,
                  color: Color(0xFFFBBF24)),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Text(
                  '${_puzzle.title} — هر عدد نمایندهٔ یک حرف یکتاست',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              if (_statusMsg != null)
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: _solved
                        ? const Color(0xFF15803D).withValues(alpha: 0.25)
                        : const Color(0xFF0F2C3F),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _solved
                          ? const Color(0xFF22C55E)
                          : const Color(0xFFFBBF24).withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(
                    _statusMsg!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),

              // Codeword Grid
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final row in _puzzle.rows)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: row.split('').map((ch) {
                              if (ch == '#') {
                                return Container(
                                  width: 54,
                                  height: 54,
                                  margin: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF041018),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                );
                              }
                              final num = _letterToNum[ch]!;
                              final isSelected = _selectedNum == num;
                              final isLocked = _lockedNums.contains(num);
                              final isWrong = _wrongNums.contains(num);
                              final assigned = _userMapping[num] ?? '';

                              return GestureDetector(
                                onTap: () => _selectNumber(num),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  width: 54,
                                  height: 54,
                                  margin: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFFF59E0B)
                                            .withValues(alpha: 0.35)
                                        : isWrong
                                            ? const Color(0xFFDC2626)
                                                .withValues(alpha: 0.38)
                                            : isLocked
                                                ? const Color(0xFF0F766E)
                                                    .withValues(alpha: 0.45)
                                                : const Color(0xFF0F2C3F),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFFFBBF24)
                                          : isWrong
                                              ? const Color(0xFFF87171)
                                              : isLocked
                                                  ? const Color(0xFF14B8A6)
                                                  : Colors.white24,
                                      width: (isSelected || isWrong) ? 2.2 : 1.3,
                                    ),
                                  ),
                                  child: Stack(
                                    children: [
                                      Positioned(
                                        top: 3,
                                        right: 5,
                                        child: Text(
                                          '$num'.fa,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: isSelected
                                                ? const Color(0xFFFDE68A)
                                                : Colors.white54,
                                          ),
                                        ),
                                      ),
                                      Center(
                                        child: Text(
                                          assigned,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              if (_solved)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ElevatedButton.icon(
                    onPressed: _nextPuzzle,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('جدول رمزی بعدی'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF14B8A6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

              // Keyboard + Check button
              Container(
                padding: const EdgeInsets.fromLTRB(6, 8, 6, 10),
                color: const Color(0xFF0B2536),
                child: Column(
                  children: [
                    for (final row in _keyboardRows)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.5),
                        child: Row(
                          children: row.map((ch) {
                            final used = usedLetters.contains(ch);
                            return Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                child: Material(
                                  color: used
                                      ? const Color(0xFF334155)
                                      : const Color(0xFF1E3A4C),
                                  borderRadius: BorderRadius.circular(8),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () => _assignLetter(ch),
                                    child: Container(
                                      height: 38,
                                      alignment: Alignment.center,
                                      child: Text(
                                        ch,
                                        style: TextStyle(
                                          color: used
                                              ? Colors.white38
                                              : Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: _checkSolution,
                            icon: const Icon(Icons.verified_rounded, size: 18),
                            label: const Text(
                              'بررسی جدول',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF14B8A6),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _clearSelected,
                            icon: const Icon(Icons.backspace_outlined, size: 18),
                            label: const Text('پاک'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF334155),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
