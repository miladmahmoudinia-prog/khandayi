import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/game_storage.dart';
import '../widgets/khandayi_mascot.dart';
import '../utils/persian_digits.dart';

class CipherChestScreen extends StatefulWidget {
  final GameStorage storage;

  const CipherChestScreen({super.key, required this.storage});

  @override
  State<CipherChestScreen> createState() => _CipherChestScreenState();
}

enum _LetterState { empty, absent, present, correct }

class _CipherChestScreenState extends State<CipherChestScreen> {
  static const List<(String word, String hint)> _secrets = [
    ('دریا', 'آبیِ بیکران با صدای موج‌ها'),
    ('بهار', 'فصل شکوفه و عید نوروز'),
    ('کتاب', 'بهترین دوستِ دانا و بی‌ادعا'),
    ('سلام', 'اولین کلمه‌ی قشنگ هر دیدار'),
    ('چراغ', 'تاریکی رو می‌شکنه و نور می‌ده'),
    ('خواب', 'سفر شبانه به دنیای رویاها'),
    ('مادر', 'مهربون‌ترین فرشته‌ی زمین'),
    ('سفره', 'دورش جمع می‌شیم برای غذا'),
    ('دفتر', 'پر از برگه‌های سفید برای نوشتن'),
    ('دوست', 'رفیقِ روزهای خوب و سخت'),
    ('شکار', 'تعقیبِ صید در دشت و کوه'),
    ('نگار', 'نقش و نگار یا یارِ زیبا'),
    ('ساعت', 'تیک‌تاک می‌کنه و زمان رو نشون می‌ده'),
    ('انار', 'میوه‌ی یاقوتی شب یلدا'),
    ('برفی', 'هوای سفیدِ وسط زمستون'),
    ('طلای', 'رنگِ گنج و خورشید'),
    ('قلمو', 'ابزارِ جادویی نقاش‌ها'),
    ('راست', 'مقابلِ چپ و مقابلِ دروغ'),
    ('نرگس', 'گلِ خوشبوی زمستونی'),
    ('حافظ', 'شاعرِ غزل‌های ناب شیراز'),
  ];

  static const List<List<String>> _keyboardRows = [
    ['ق', 'ف', 'غ', 'ع', 'ه', 'خ', 'ح', 'ج', 'چ', 'پ'],
    ['ش', 'س', 'ی', 'ب', 'ل', 'ا', 'ت', 'ن', 'م', 'ک', 'گ'],
    ['ظ', 'ط', 'ز', 'ر', 'ذ', 'د', 'و', 'ژ', 'ص', 'ث'],
  ];

  static const int _maxAttempts = 5;
  static const int _wordLen = 4;

  late String _secret;
  late String _clue;
  final List<String> _guesses = [];
  List<String> _currentChars = List<String>.filled(_wordLen, '');
  int _selectedIndex = 0;
  final Set<int> _revealedPositions = {};
  bool _won = false;
  bool _lost = false;
  bool _clueRevealed = false;
  String _mascotMsg = 'رمزِ صندوقچه ۴ حرفیه! ۵ بار فرصت داری قفلش رو بشکنی.';

  @override
  void initState() {
    super.initState();
    _initRound();
  }

  void _initRound({bool forceFresh = false}) {
    final roundNum = widget.storage.cipherSolvedCount;
    final idx = roundNum % _secrets.length;
    final entry = _secrets[idx];
    _secret = entry.$1;
    _clue = entry.$2;
    _guesses.clear();
    _currentChars = List<String>.filled(_wordLen, '');
    _selectedIndex = 0;
    _revealedPositions.clear();
    _won = false;
    _lost = false;
    _clueRevealed = false;

    if (!forceFresh) {
      final saved = widget.storage.loadCipherRoundState();
      if (saved['round'] == roundNum) {
        final savedGuesses = (saved['guesses'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList();
        _guesses.addAll(savedGuesses);
        _clueRevealed = saved['clueRevealed'] == true;
        final savedPos = (saved['revealedPositions'] as List<dynamic>? ?? [])
            .map((e) => e is int ? e : int.tryParse(e.toString()))
            .whereType<int>();
        _revealedPositions.addAll(savedPos);
        for (final pos in _revealedPositions) {
          if (pos >= 0 && pos < _wordLen) {
            _currentChars[pos] = _secret[pos];
          }
        }
        final nextEmpty = _currentChars.indexOf('');
        _selectedIndex = nextEmpty == -1 ? 0 : nextEmpty;

        if (_guesses.length >= _maxAttempts &&
            (_guesses.isEmpty || _guesses.last != _secret)) {
          _lost = true;
          _mascotMsg =
              'اوه! فرصت‌هات تموم شد و قفل باز نشد! یه بار دیگه با دقت بیشتر امتحان کن.';
          return;
        }
        if (_guesses.isNotEmpty) {
          final left = _maxAttempts - _guesses.length;
          _mascotMsg =
              'ادامه‌ی صندوقچه شماره ${(roundNum + 1).fa}! هنوز ${left.fa} فرصت دیگه داری.';
          return;
        }
      }
    }

    _mascotMsg =
        'صندوقچه شماره ${(roundNum + 1).fa}: رمز ۴ حرفی رو حدس بزن! سبز = جای درست، زرد = حرف درست جای غلط.';
  }

  Future<void> _persistRound() async {
    await widget.storage.saveCipherRoundState(
      round: widget.storage.cipherSolvedCount,
      guesses: _guesses,
      clueRevealed: _clueRevealed,
      revealedPositions: _revealedPositions,
    );
  }

  void _selectCell(int index) {
    if (_won || _lost) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedIndex == index && _currentChars[index].isNotEmpty) {
        _currentChars[index] = '';
      } else {
        _selectedIndex = index;
      }
    });
  }

  void _onKeyTap(String ch) {
    if (_won || _lost) return;
    HapticFeedback.selectionClick();
    setState(() {
      _currentChars[_selectedIndex] = ch;
      // Advance to the next empty slot, or next slot if none empty
      int next = _selectedIndex;
      for (int offset = 1; offset <= _wordLen; offset++) {
        final idx = (_selectedIndex + offset) % _wordLen;
        if (_currentChars[idx].isEmpty) {
          next = idx;
          break;
        }
      }
      if (next == _selectedIndex && _selectedIndex < _wordLen - 1) {
        next = _selectedIndex + 1;
      }
      _selectedIndex = next;
    });
  }

  void _onBackspace() {
    if (_won || _lost) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (_currentChars[_selectedIndex].isNotEmpty) {
        _currentChars[_selectedIndex] = '';
      } else {
        for (int i = _selectedIndex - 1; i >= 0; i--) {
          if (_currentChars[i].isNotEmpty) {
            _currentChars[i] = '';
            _selectedIndex = i;
            return;
          }
        }
        for (int i = _wordLen - 1; i >= 0; i--) {
          if (_currentChars[i].isNotEmpty) {
            _currentChars[i] = '';
            _selectedIndex = i;
            return;
          }
        }
      }
    });
  }

  Future<void> _onSubmit() async {
    if (_won || _lost) return;
    if (_currentChars.any((c) => c.isEmpty)) {
      setState(() {
        _mascotMsg = 'باید هر ۴ حرف رو کامل کنی رفیق!';
      });
      return;
    }

    final guess = _currentChars.join();
    setState(() {
      _guesses.add(guess);
      _currentChars = List<String>.filled(_wordLen, '');
      for (final pos in _revealedPositions) {
        _currentChars[pos] = _secret[pos];
      }
      _selectedIndex = _currentChars.indexOf('');
      if (_selectedIndex == -1) _selectedIndex = 0;
    });

    if (guess == _secret) {
      HapticFeedback.heavyImpact();
      await widget.storage.incrementCipherSolved();
      final canEarn = widget.storage.canEarnCipherReward;
      if (canEarn) {
        await widget.storage.recordCipherReward();
        await widget.storage.addCoins(25);
        await widget.storage.addPuzzlePieces(1);
      }
      if (!mounted) return;
      setState(() {
        _won = true;
        _mascotMsg = canEarn
            ? 'ایول! قفل صندوقچه باز شد! 🎉 \u2066+۲۵\u2069 سکه و \u2066+۱\u2069 تکه پازل عمارت گرفتی!'
            : 'ایول! قفل باز شد! 🎉 (سقف جایزه روزانه صندوقچه پر شده؛ فردا دوباره سکه و پازل می‌گیری!)';
      });
    } else if (_guesses.length >= _maxAttempts) {
      HapticFeedback.vibrate();
      await _persistRound();
      if (!mounted) return;
      setState(() {
        _lost = true;
        _mascotMsg =
            'اوه! فرصت‌هات تموم شد و قفل باز نشد! یه بار دیگه با دقت بیشتر امتحان کن.';
      });
    } else {
      HapticFeedback.mediumImpact();
      await _persistRound();
      if (!mounted) return;
      final left = _maxAttempts - _guesses.length;
      setState(() {
        _mascotMsg = 'نزدیک شدی! هنوز ${left.fa} فرصت دیگه داری.';
      });
    }
  }

  Future<void> _buyClue() async {
    if (_won || _lost) return;
    if (!_clueRevealed) {
      if (widget.storage.coins < 20) {
        setState(() => _mascotMsg = 'برای سرنخ صندوقچه ۲۰ سکه لازمه!');
        return;
      }
      await widget.storage.addCoins(-20);
      if (!mounted) return;
      setState(() {
        _clueRevealed = true;
        _mascotMsg = '💡 سرنخ خان‌دایی باز شد! بالای جدول همیشه می‌مونه.';
      });
      await _persistRound();
      return;
    }

    // Second-tier hint: reveal one unrevealed letter for 30 coins
    final unrevealed = <int>[];
    for (int i = 0; i < _wordLen; i++) {
      if (!_revealedPositions.contains(i)) unrevealed.add(i);
    }
    if (unrevealed.isEmpty) {
      setState(() => _mascotMsg = 'همه‌ی حروف رمز کشف شدن!');
      return;
    }
    if (widget.storage.coins < 30) {
      setState(() => _mascotMsg = 'برای کشف یک حرف ۳۰ سکه لازمه!');
      return;
    }
    await widget.storage.addCoins(-30);
    if (!mounted) return;
    final pos = unrevealed.first;
    HapticFeedback.mediumImpact();
    setState(() {
      _revealedPositions.add(pos);
      _currentChars[pos] = _secret[pos];
      final nextEmpty = _currentChars.indexOf('');
      if (nextEmpty != -1) _selectedIndex = nextEmpty;
      _mascotMsg =
          '🔍 حرف شماره ${(pos + 1).fa} رمز «${_secret[pos]}» هست! برات تو جدول گذاشتمش.';
    });
    await _persistRound();
  }

  List<_LetterState> _evaluate(String guess) {
    final res = List<_LetterState>.filled(_wordLen, _LetterState.absent);
    final secretChars = _secret.split('');
    final guessChars = guess.split('');
    final used = List<bool>.filled(_wordLen, false);

    for (int i = 0; i < _wordLen; i++) {
      if (guessChars[i] == secretChars[i]) {
        res[i] = _LetterState.correct;
        used[i] = true;
      }
    }
    for (int i = 0; i < _wordLen; i++) {
      if (res[i] == _LetterState.correct) continue;
      for (int j = 0; j < _wordLen; j++) {
        if (!used[j] && guessChars[i] == secretChars[j]) {
          res[i] = _LetterState.present;
          used[j] = true;
          break;
        }
      }
    }
    return res;
  }

  _LetterState _keyState(String ch) {
    _LetterState best = _LetterState.empty;
    for (final g in _guesses) {
      final eval = _evaluate(g);
      for (int i = 0; i < g.length; i++) {
        if (g[i] != ch) continue;
        if (eval[i] == _LetterState.correct) return _LetterState.correct;
        if (eval[i] == _LetterState.present) {
          best = _LetterState.present;
        } else if (best == _LetterState.empty) {
          best = _LetterState.absent;
        }
      }
    }
    return best;
  }

  Color _stateColor(_LetterState s) {
    switch (s) {
      case _LetterState.correct:
        return const Color(0xFF10B981);
      case _LetterState.present:
        return const Color(0xFFF59E0B);
      case _LetterState.absent:
        return const Color(0xFF334155);
      case _LetterState.empty:
        return const Color(0xFF0F2C3F);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF071A26),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2536),
        title: const Text(
          'صندوقچه رمز خان‌دایی',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF59E0B)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on_rounded,
                        color: Color(0xFFFBBF24), size: 18),
                    const SizedBox(width: 4),
                    Text(
                      widget.storage.coins.fa,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Column(
            children: [
              KhanDayiMascot(
                compact: true,
                title: _won ? 'آفرین کدشکن!' : 'خان‌دایی',
                message: _mascotMsg,
                mood: _won
                    ? KhanDayiMood.celebrate
                    : _clueRevealed
                        ? KhanDayiMood.clue
                        : KhanDayiMood.unlock,
              ),
              if (_clueRevealed) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F2C3F),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF2EC4B6).withValues(alpha: 0.7),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_rounded,
                          color: Color(0xFFFBBF24), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'سرنخ: $_clue',
                          style: const TextStyle(
                            color: Color(0xFFE2E8F0),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),

              // 5x4 Guess Grid
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int row = 0; row < _maxAttempts; row++)
                        _buildGuessRow(row),
                    ],
                  ),
                ),
              ),

              if (_won || _lost)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await widget.storage.clearCipherRoundState();
                        if (!mounted) return;
                        setState(() => _initRound(forceFresh: true));
                      },
                      icon: const Icon(Icons.lock_open_rounded),
                      label: Text(
                        _won ? 'صندوقچه بعدی ←' : 'تلاش دوباره',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        foregroundColor: const Color(0xFF1E293B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                )
              else ...[
                // Action Row: Clue + Submit + Backspace
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _revealedPositions.length >= _wordLen
                          ? null
                          : _buyClue,
                      icon: Icon(
                        _clueRevealed
                            ? Icons.auto_fix_high_rounded
                            : Icons.lightbulb_rounded,
                        size: 18,
                        color: const Color(0xFFFBBF24),
                      ),
                      label: Text(
                        !_clueRevealed
                            ? 'سرنخ (۲۰)'
                            : _revealedPositions.length >= _wordLen
                                ? 'کامل شد'
                                : 'کشف حرف (۳۰)',
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFF59E0B)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _onSubmit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'بررسی رمز',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _onBackspace,
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFF1E293B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.backspace_rounded,
                          color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Persian Keyboard
                for (final row in _keyboardRows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final ch in row)
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 2),
                              child: GestureDetector(
                                onTap: () => _onKeyTap(ch),
                                child: Container(
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _keyState(ch) == _LetterState.empty
                                        ? const Color(0xFF163A50)
                                        : _stateColor(_keyState(ch)),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.white12,
                                    ),
                                  ),
                                  child: Text(
                                    ch,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuessRow(int row) {
    final isSubmitted = row < _guesses.length;
    final isCurrent = row == _guesses.length && !_won && !_lost;
    final eval = isSubmitted
        ? _evaluate(_guesses[row])
        : List<_LetterState>.filled(_wordLen, _LetterState.empty);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < _wordLen; i++)
              GestureDetector(
                onTap: isCurrent ? () => _selectCell(i) : null,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 220 + i * 60),
                  width: math.min(58, MediaQuery.of(context).size.width * 0.14),
                  height: 54,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSubmitted
                        ? _stateColor(eval[i])
                        : isCurrent && _revealedPositions.contains(i)
                            ? const Color(0xFF10B981).withValues(alpha: 0.28)
                            : const Color(0xFF0F2C3F),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isCurrent && i == _selectedIndex
                          ? const Color(0xFFFBBF24)
                          : isCurrent && _revealedPositions.contains(i)
                              ? const Color(0xFF10B981)
                              : Colors.white24,
                      width: isCurrent && i == _selectedIndex ? 2.2 : 1.4,
                    ),
                  ),
                  child: Text(
                    isSubmitted
                        ? _guesses[row][i]
                        : isCurrent
                            ? _currentChars[i]
                            : '',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
