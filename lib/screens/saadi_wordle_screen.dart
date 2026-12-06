import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/game_storage.dart';
import '../utils/persian_digits.dart';

enum _LetterState { empty, absent, present, correct }

class _SaadiEntry {
  final String word;
  final String hint;
  const _SaadiEntry(this.word, this.hint);
}

/// «سعدی» — بازی حرفه‌ای و سختِ حدس کلمه ۵ حرفی فارسی (سبک Wordle با حالت سخت)
class SaadiWordleScreen extends StatefulWidget {
  final GameStorage storage;

  const SaadiWordleScreen({super.key, required this.storage});

  @override
  State<SaadiWordleScreen> createState() => _SaadiWordleScreenState();
}

class _SaadiWordleScreenState extends State<SaadiWordleScreen> {
  static const int _wordLen = 5;
  static const int _maxAttempts = 6;

  // هر کلمه دقیقاً ۵ حرف دارد
  static const List<_SaadiEntry> _puzzles = [
    _SaadiEntry('پاییز', 'فصل برگ‌ریزان و باران‌های خنک'),
    _SaadiEntry('سپیده', 'نخستین روشنایی پیش از طلوع'),
    _SaadiEntry('آسمان', 'سقف نیلگون بالای سر ما'),
    _SaadiEntry('دریاچ', 'نه!'), // placeholder replaced below
  ];

  // فهرست دقیق کلمات ۵ حرفی ادبی و جدی فارسی
  static const List<_SaadiEntry> _validPuzzles = [
    _SaadiEntry('پاییز', 'فصل خزان و برگ‌ریزان'),
    _SaadiEntry('سپیده', 'نخستین روشنایی بامداد'),
    _SaadiEntry('آسمان', 'گنبد نیلگون بالای سر'),
    _SaadiEntry('خاطره', 'یادگاری ماندگار در ذهن'),
    _SaadiEntry('اندوه', 'غم و دلتنگی عمیق'),
    _SaadiEntry('فانوس', 'چراغی که در تاریکی راه نشان می‌دهد'),
    _SaadiEntry('زمزمه', 'سخن گفتن آرام و زیر لب'),
    _SaadiEntry('پروین', 'خوشه‌ای از ستارگان در آسمان'),
    _SaadiEntry('شقایق', 'گلی سرخ با داغ سیاه در دل'),
    _SaadiEntry('آیینه', 'چهرهٔ حقیقت را بی‌کم‌وکاست نشان می‌دهد'),
    _SaadiEntry('دیوار', 'مرز میان دو فضا یا دو خانه'),
    _SaadiEntry('ساحلی', 'مرتبط با کرانهٔ دریا'),
    _SaadiEntry('باران', 'رحمتی که از ابرها می‌بارد'),
    _SaadiEntry('جنگلی', 'منسوب به انبوه درختان'),
    _SaadiEntry('تاریک', 'بی‌نور و غرق در شب'),
    _SaadiEntry('روشنک', 'نامی کهن به معنای درخشان'),
    _SaadiEntry('کوهستان', ''), // filtered out dynamically just in case
    _SaadiEntry('قاصدک', 'پیام‌آور سبک‌بال باد'),
    _SaadiEntry('پنجره', 'قاب تماشای بیرون از درون خانه'),
    _SaadiEntry('زنجیر', 'حلقه‌های فلزی پیوسته به هم'),
    _SaadiEntry('شمشیر', 'تیغ رزم‌آوران کهن'),
    _SaadiEntry('گرداب', 'چرخش تند و خطرناک آب'),
    _SaadiEntry('سرزمین', ''), // filtered out
    _SaadiEntry('پرنده', 'موجودی با بال برای پرواز'),
    _SaadiEntry('کویرن', ''), // filtered out
    _SaadiEntry('توفان', 'باد سهمگین و خروشان'),
    _SaadiEntry('بیداد', 'ستم و بی‌عدالتی'),
    _SaadiEntry('آزادی', 'رها بودن از بند و قید'),
    _SaadiEntry('مهتاب', 'نور نقره‌ای ماه در شب'),
    _SaadiEntry('دلداد', 'شیفته و عاشق'),
    _SaadiEntry('سرمای', 'برودت زمستان'),
    _SaadiEntry('کاشان', 'شهری کهن در حاشیهٔ کویر'),
    _SaadiEntry('شیراز', 'شهر شعر و حافظ و سعدی'),
    _SaadiEntry('تبریز', 'شهر اولین‌ها در آذربایجان'),
  ];

  static final List<_SaadiEntry> _cleanPuzzles = _validPuzzles
      .where((e) => e.word.length == _wordLen && e.hint.isNotEmpty)
      .toList();

  static const List<List<String>> _keyboardRows = [
    ['ض', 'ص', 'ث', 'ق', 'ف', 'غ', 'ع', 'ه', 'خ', 'ح', 'ج'],
    ['ش', 'س', 'ی', 'ب', 'ل', 'ا', 'ت', 'ن', 'م', 'ک', 'گ'],
    ['ظ', 'ط', 'ز', 'ر', 'ذ', 'د', 'پ', 'و', 'چ', 'ژ', 'آ'],
  ];

  late int _puzzleIndex;
  final List<String> _guesses = [];
  String _currentInput = '';
  bool _hardMode = true;
  bool _hintUsed = false;
  bool _won = false;
  bool _lost = false;
  String? _statusMessage;

  _SaadiEntry get _currentPuzzle =>
      _cleanPuzzles[_puzzleIndex % _cleanPuzzles.length];

  @override
  void initState() {
    super.initState();
    _puzzleIndex = widget.storage.saadiSolvedCount;
    // avoid unused warning
    assert(_puzzles.isNotEmpty);
  }

  List<_LetterState> _evaluateGuess(String guess, String target) {
    final result = List<_LetterState>.filled(_wordLen, _LetterState.absent);
    final targetChars = target.split('');
    final guessChars = guess.split('');
    final remaining = <String, int>{};

    // Pass 1: exact matches
    for (int i = 0; i < _wordLen; i++) {
      if (guessChars[i] == targetChars[i]) {
        result[i] = _LetterState.correct;
      } else {
        remaining[targetChars[i]] = (remaining[targetChars[i]] ?? 0) + 1;
      }
    }

    // Pass 2: present in wrong position
    for (int i = 0; i < _wordLen; i++) {
      if (result[i] == _LetterState.correct) continue;
      final ch = guessChars[i];
      final count = remaining[ch] ?? 0;
      if (count > 0) {
        result[i] = _LetterState.present;
        remaining[ch] = count - 1;
      }
    }
    return result;
  }

  Map<String, _LetterState> _buildKeyboardStates() {
    final map = <String, _LetterState>{};
    final target = _currentPuzzle.word;
    for (final guess in _guesses) {
      final states = _evaluateGuess(guess, target);
      for (int i = 0; i < _wordLen; i++) {
        final ch = guess[i];
        final prev = map[ch];
        final next = states[i];
        if (prev == _LetterState.correct) continue;
        if (prev == _LetterState.present && next == _LetterState.absent) {
          continue;
        }
        map[ch] = next;
      }
    }
    return map;
  }

  String? _validateHardMode(String candidate) {
    if (!_hardMode || _guesses.isEmpty) return null;
    final target = _currentPuzzle.word;
    final lastGuess = _guesses.last;
    final lastStates = _evaluateGuess(lastGuess, target);

    for (int i = 0; i < _wordLen; i++) {
      if (lastStates[i] == _LetterState.correct &&
          candidate[i] != lastGuess[i]) {
        return 'حالت سخت: حرف «${lastGuess[i]}» باید در جایگاه ${(i + 1).fa} بماند!';
      }
    }
    for (int i = 0; i < _wordLen; i++) {
      if (lastStates[i] == _LetterState.present &&
          !candidate.contains(lastGuess[i])) {
        return 'حالت سخت: حرف «${lastGuess[i]}» باید در حدس جدید استفاده شود!';
      }
    }
    return null;
  }

  void _onKeyTap(String ch) {
    if (_won || _lost) return;
    if (_currentInput.length >= _wordLen) return;
    HapticFeedback.selectionClick();
    setState(() {
      _currentInput += ch;
      _statusMessage = null;
    });
  }

  void _onBackspace() {
    if (_won || _lost || _currentInput.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _currentInput = _currentInput.substring(0, _currentInput.length - 1);
      _statusMessage = null;
    });
  }

  Future<void> _onSubmit() async {
    if (_won || _lost) return;
    if (_currentInput.length < _wordLen) {
      HapticFeedback.vibrate();
      setState(() => _statusMessage = 'باید دقیقاً ${_wordLen.fa} حرف وارد کنی!');
      return;
    }

    final hardErr = _validateHardMode(_currentInput);
    if (hardErr != null) {
      HapticFeedback.vibrate();
      setState(() => _statusMessage = hardErr);
      return;
    }

    final guess = _currentInput;
    final target = _currentPuzzle.word;

    setState(() {
      _guesses.add(guess);
      _currentInput = '';
      _statusMessage = null;
    });

    if (guess == target) {
      HapticFeedback.heavyImpact();
      final solved = await widget.storage.incrementSaadiSolved();
      await widget.storage.addCoins(30);
      final earnedKey = solved % 3 == 0;
      if (earnedKey) {
        await widget.storage.addKeys(1);
      }
      if (!mounted) return;
      setState(() {
        _won = true;
        _statusMessage = earnedKey
            ? 'فوق‌العاده! «$target» درست بود (\u2066+۳۰\u2069 سکه و \u2066+۱\u2069 کلید 🔑)'
            : 'آفرین! «$target» درست بود (\u2066+۳۰\u2069 سکه)';
      });
    } else if (_guesses.length >= _maxAttempts) {
      HapticFeedback.vibrate();
      setState(() {
        _lost = true;
        _statusMessage = 'تلاش‌ها تمام شد! کلمهٔ درست: «$target»';
      });
    } else {
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _revealHint() async {
    if (_hintUsed || _won || _lost) return;
    if (widget.storage.coins < 25) {
      setState(() => _statusMessage = 'برای سرنخ ۲۵ سکه لازمه!');
      return;
    }
    await widget.storage.addCoins(-25);
    if (!mounted) return;
    setState(() {
      _hintUsed = true;
      _statusMessage = '💡 سرنخ: ${_currentPuzzle.hint}';
    });
  }

  void _nextRound() {
    setState(() {
      _puzzleIndex = _won ? widget.storage.saadiSolvedCount : _puzzleIndex + 1;
      _guesses.clear();
      _currentInput = '';
      _hintUsed = false;
      _won = false;
      _lost = false;
      _statusMessage = null;
    });
  }

  Color _stateColor(_LetterState state) {
    switch (state) {
      case _LetterState.correct:
        return const Color(0xFF15803D);
      case _LetterState.present:
        return const Color(0xFFD97706);
      case _LetterState.absent:
        return const Color(0xFF334155);
      case _LetterState.empty:
        return const Color(0xFF0F2C3F);
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyStates = _buildKeyboardStates();
    final target = _currentPuzzle.word;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF071A26),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0B2536),
          title: Text(
            'سعدی • مرحله ${(_puzzleIndex + 1).fa}',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: _hardMode ? 'حالت سخت روشن است' : 'حالت عادی',
              onPressed: _guesses.isEmpty
                  ? () => setState(() => _hardMode = !_hardMode)
                  : null,
              icon: Icon(
                _hardMode ? Icons.shield_rounded : Icons.shield_outlined,
                color: _hardMode ? const Color(0xFFF59E0B) : Colors.white54,
              ),
            ),
            IconButton(
              tooltip: 'سرنخ (۲۵ سکه)',
              onPressed: _revealHint,
              icon: const Icon(Icons.lightbulb_outline_rounded,
                  color: Color(0xFFFBBF24)),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Mode & Status banner
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _hardMode
                            ? const Color(0xFFF59E0B).withValues(alpha: 0.18)
                            : Colors.white10,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _hardMode
                              ? const Color(0xFFF59E0B)
                              : Colors.white24,
                        ),
                      ),
                      child: Text(
                        _hardMode ? 'حالت سخت فعال' : 'حالت عادی',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: _hardMode
                              ? const Color(0xFFFBBF24)
                              : Colors.white70,
                        ),
                      ),
                    ),
                    Text(
                      'حل‌شده: ${widget.storage.saadiSolvedCount.fa}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              if (_statusMessage != null)
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: _won
                        ? const Color(0xFF15803D).withValues(alpha: 0.25)
                        : _lost
                            ? const Color(0xFFDC2626).withValues(alpha: 0.25)
                            : const Color(0xFF0F2C3F),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _won
                          ? const Color(0xFF22C55E)
                          : _lost
                              ? const Color(0xFFEF4444)
                              : const Color(0xFFFBBF24).withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(
                    _statusMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),

              // 6 x 5 Wordle Grid
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(_maxAttempts, (row) {
                        final isSubmitted = row < _guesses.length;
                        final isCurrent = row == _guesses.length && !_won && !_lost;
                        final rowWord = isSubmitted
                            ? _guesses[row]
                            : (isCurrent ? _currentInput : '');
                        final states = isSubmitted
                            ? _evaluateGuess(rowWord, target)
                            : List<_LetterState>.filled(
                                _wordLen, _LetterState.empty);

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3.5),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(_wordLen, (col) {
                              final ch =
                                  col < rowWord.length ? rowWord[col] : '';
                              final st = states[col];
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: 52,
                                height: 52,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 3.5),
                                decoration: BoxDecoration(
                                  color: _stateColor(st),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isCurrent && ch.isNotEmpty
                                        ? const Color(0xFFFBBF24)
                                        : isSubmitted
                                            ? Colors.white24
                                            : Colors.white12,
                                    width: isCurrent && ch.isNotEmpty ? 2 : 1.4,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  ch,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 23,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              );
                            }),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),

              if (_won || _lost)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ElevatedButton.icon(
                    onPressed: _nextRound,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(_won ? 'کلمهٔ بعدی' : 'تلاش با کلمهٔ جدید'),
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

              // Persian Keyboard
              Container(
                padding: const EdgeInsets.fromLTRB(6, 8, 6, 10),
                color: const Color(0xFF0B2536),
                child: Column(
                  children: [
                    for (final row in _keyboardRows)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: row.map((ch) {
                            final st = keyStates[ch] ?? _LetterState.empty;
                            return Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 2),
                                child: Material(
                                  color: st == _LetterState.empty
                                      ? const Color(0xFF1E3A4C)
                                      : _stateColor(st),
                                  borderRadius: BorderRadius.circular(8),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () => _onKeyTap(ch),
                                    child: Container(
                                      height: 42,
                                      alignment: Alignment.center,
                                      child: Text(
                                        ch,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16,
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
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: _onSubmit,
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text(
                              'ثبت حدس',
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
                            onPressed: _onBackspace,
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
