import 'dart:math';
import 'package:flutter/material.dart';
import '../services/game_storage.dart';
import '../utils/persian_digits.dart';

class _BeePuzzle {
  final String title;
  final String center;
  final List<String> outer;
  final List<String> words;

  const _BeePuzzle({
    required this.title,
    required this.center,
    required this.outer,
    required this.words,
  });

  int get maxScore => words.fold<int>(0, (sum, w) => sum + scoreFor(w));

  bool isPangram(String word) {
    final letters = {center, ...outer};
    return letters.every((ch) => word.contains(ch));
  }

  int scoreFor(String word) {
    final base = word.length == 3 ? 1 : word.length;
    return isPangram(word) ? base + 7 : base;
  }
}

/// «کندوی کلمات» (Spelling Bee) — ساخت کلمات فارسی با ۷ حرف کندو (حرف وسط اجباری)
class SpellingBeeScreen extends StatefulWidget {
  final GameStorage storage;

  const SpellingBeeScreen({super.key, required this.storage});

  @override
  State<SpellingBeeScreen> createState() => _SpellingBeeScreenState();
}

class _SpellingBeeScreenState extends State<SpellingBeeScreen> {
  static const List<_BeePuzzle> _puzzles = [
    _BeePuzzle(
      title: 'کندوی اول: مهربانی',
      center: 'ا',
      outer: ['م', 'ه', 'ر', 'ب', 'ن', 'ی'],
      words: [
        'مهربانی',
        'مهربان',
        'باران',
        'بارانی',
        'بهار',
        'بهرام',
        'بهانه',
        'بام',
        'بار',
        'بانی',
        'باهنر',
        'ناب',
        'نابینا',
        'نام',
        'نان',
        'نار',
        'نامه',
        'رام',
        'ران',
        'راه',
        'راهب',
        'مار',
        'ماه',
        'ماهی',
        'ماهر',
        'مانا',
        'مهمان',
        'مهمانی',
        'یار',
        'یاب',
        'ارباب',
        'انار',
        'انبار',
        'ایران',
        'ایمان',
        'اهرام',
        'همراه',
        'همراهی',
        'همای',
      ],
    ),
    _BeePuzzle(
      title: 'کندوی دوم: ستارگان',
      center: 'ر',
      outer: ['س', 'ت', 'ا', 'گ', 'ن', 'ی'],
      words: [
        'ستارگانی',
        'ستارگان',
        'رستگاری',
        'رستگار',
        'سار',
        'سرا',
        'سری',
        'سرنگ',
        'سیر',
        'سیرت',
        'تار',
        'تاری',
        'ترس',
        'ترسان',
        'تیر',
        'تیرگان',
        'ارگ',
        'ایران',
        'راست',
        'راستی',
        'ران',
        'رنگ',
        'رنگی',
        'رنگین',
        'ریگ',
        'گران',
        'گرانی',
        'نار',
        'نرگس',
        'نرگسی',
        'نیرنگ',
        'یار',
        'یاری',
        'یاران',
        'اسرار',
        'انار',
      ],
    ),
    _BeePuzzle(
      title: 'کندوی سوم: دوستانه',
      center: 'س',
      outer: ['د', 'و', 'ت', 'ا', 'ن', 'ه'],
      words: [
        'دوستانه',
        'دوست',
        'دوستان',
        'دست',
        'دسته',
        'دستان',
        'داس',
        'داستان',
        'دانست',
        'دانسته',
        'دانستن',
        'ساده',
        'سود',
        'سودا',
        'سوت',
        'سوهان',
        'ستاد',
        'ستون',
        'سنت',
        'سند',
        'سده',
        'است',
        'استاد',
        'استان',
        'استانه',
        'اسد',
        'اسناد',
        'توس',
        'توسن',
        'تاس',
        'ناس',
        'هست',
        'هستند',
        'هوس',
        'وسواس',
      ],
    ),
    _BeePuzzle(
      title: 'کندوی چهارم: باغستان',
      center: 'ب',
      outer: ['ا', 'غ', 'س', 'ت', 'ن', 'ی'],
      words: [
        'باغستانی',
        'باغستان',
        'باغ',
        'باغی',
        'باغبان',
        'باغبانی',
        'بست',
        'بستان',
        'بستنی',
        'بستن',
        'بتن',
        'بیست',
        'بیاب',
        'بیابان',
        'بیابانی',
        'بیت',
        'بین',
        'بینا',
        'بینایی',
        'بینی',
        'ناب',
        'نابینا',
        'نبات',
        'نباتی',
        'نسب',
        'نسبت',
        'نسبی',
        'اسب',
        'اسباب',
        'انبان',
        'تاب',
        'تابان',
        'تابستان',
        'تابستانی',
        'غیب',
        'غیبت',
        'غیبی',
        'یاب',
      ],
    ),
    _BeePuzzle(
      title: 'کندوی پنجم: زمستانی',
      center: 'م',
      outer: ['ز', 'س', 'ت', 'ا', 'ن', 'ی'],
      words: [
        'زمستانی',
        'زمستان',
        'زمان',
        'زمانی',
        'زمین',
        'زمینی',
        'مات',
        'ماتم',
        'ماست',
        'مانا',
        'متن',
        'متین',
        'مست',
        'مستی',
        'مستان',
        'میز',
        'میزان',
        'مین',
        'مینا',
        'سام',
        'سامان',
        'سمت',
        'سمن',
        'سمنان',
        'سمین',
        'سیم',
        'سیما',
        'تام',
        'تماس',
        'تمام',
        'تمامی',
        'تمیز',
        'تمیزی',
        'تیم',
        'نام',
        'نامی',
        'نماز',
        'نمازی',
        'نیم',
        'نیما',
        'نسیم',
        'ایمان',
        'امان',
        'امانت',
        'امین',
        'امن',
        'امنیت',
      ],
    ),
    _BeePuzzle(
      title: 'کندوی ششم: همسایگان',
      center: 'گ',
      outer: ['ه', 'م', 'س', 'ا', 'ی', 'ن'],
      words: [
        'همسایگان',
        'گام',
        'گاه',
        'گاهی',
        'گمان',
        'گناه',
        'گیم',
        'گیاه',
        'گیاهان',
        'گیاهی',
        'سگ',
        'سگان',
        'سنگ',
        'سنگی',
        'سنگین',
        'سنگینی',
        'مگس',
        'مگسان',
        'نگاه',
        'نگه',
        'نگین',
        'هنگ',
        'هنگام',
        'هنگامه',
        'همگان',
        'همگانی',
        'همگام',
        'یگانه',
        'یگان',
        'یگانی',
      ],
    ),
  ];

  late int _puzzleIndex;
  late List<String> _outerLetters;
  final Set<String> _foundWords = {};
  String _currentWord = '';
  String _feedback = '';
  bool _feedbackIsError = false;
  bool _stageRewarded = false;

  _BeePuzzle get _puzzle => _puzzles[_puzzleIndex % _puzzles.length];

  int get _score =>
      _foundWords.fold<int>(0, (sum, w) => sum + _puzzle.scoreFor(w));

  int get _targetScore => max(20, (_puzzle.maxScore * 0.45).round());

  String get _rankLabel {
    final ratio = _score / max(1, _targetScore);
    if (ratio >= 1.0) return 'استاد کندو 👑';
    if (ratio >= 0.7) return 'عالی ⭐';
    if (ratio >= 0.35) return 'خوب 🍯';
    return 'نوآموز 🐝';
  }

  @override
  void initState() {
    super.initState();
    _puzzleIndex = widget.storage.spellingBeeSolvedCount;
    _initPuzzle();
    _restoreState();
  }

  void _initPuzzle() {
    _outerLetters = List<String>.from(_puzzle.outer);
    _foundWords.clear();
    _currentWord = '';
    _feedback = 'با حروف کندو کلمه بساز (حرف طلایی وسط اجباری است)';
    _feedbackIsError = false;
    _stageRewarded = false;
  }

  void _restoreState() {
    final saved = widget.storage.loadMiniGameState('spelling_bee');
    if (saved['puzzleIndex'] != _puzzleIndex) return;
    final words = (saved['foundWords'] as List?)?.cast<String>() ?? const [];
    final validSet = _puzzle.words.toSet();
    for (final w in words) {
      if (validSet.contains(w)) {
        _foundWords.add(w);
      }
    }
    if (_foundWords.isNotEmpty) {
      _feedback = 'ادامه بازی قبلی (${_foundWords.length.fa} کلمه پیدا شده)';
    }
  }

  Future<void> _saveState() async {
    await widget.storage.saveMiniGameState('spelling_bee', {
      'puzzleIndex': _puzzleIndex,
      'foundWords': _foundWords.toList(),
    });
  }

  void _tapLetter(String ch) {
    if (_currentWord.length >= 10) return;
    setState(() {
      _currentWord += ch;
      _feedback = '';
    });
  }

  void _backspace() {
    if (_currentWord.isEmpty) return;
    setState(() {
      _currentWord = _currentWord.substring(0, _currentWord.length - 1);
    });
  }

  void _shuffleOuter() {
    setState(() {
      _outerLetters.shuffle();
    });
  }

  Future<void> _submitWord() async {
    final word = _currentWord.trim();
    if (word.isEmpty) return;

    if (word.length < 3) {
      setState(() {
        _feedback = 'کلمه باید حداقل ۳ حرفی باشد!';
        _feedbackIsError = true;
        _currentWord = '';
      });
      return;
    }

    if (!word.contains(_puzzle.center)) {
      setState(() {
        _feedback = 'حرف مرکزی «${_puzzle.center}» باید در کلمه باشد!';
        _feedbackIsError = true;
        _currentWord = '';
      });
      return;
    }

    if (_foundWords.contains(word)) {
      setState(() {
        _feedback = 'این کلمه را قبلاً پیدا کردی!';
        _feedbackIsError = true;
        _currentWord = '';
      });
      return;
    }

    if (!_puzzle.words.contains(word)) {
      setState(() {
        _feedback = 'در لیست کلمات این کندو نیست!';
        _feedbackIsError = true;
        _currentWord = '';
      });
      return;
    }

    final pts = _puzzle.scoreFor(word);
    final isPan = _puzzle.isPangram(word);

    setState(() {
      _foundWords.add(word);
      _currentWord = '';
      _feedbackIsError = false;
      _feedback = isPan
          ? 'کلمهٔ طلایی کندو! 👑 (+${pts.fa} امتیاز)'
          : 'آفرین! «$word» (+${pts.fa} امتیاز)';
    });

    if (!_stageRewarded && _score >= _targetScore) {
      _stageRewarded = true;
      await widget.storage.incrementSpellingBeeSolved();
      await widget.storage.clearMiniGameState('spelling_bee');
      await widget.storage.addCoins(35);
      await widget.storage.addKeys(1);
      if (!mounted) return;
      _showStageCompleteDialog();
    } else if (!_stageRewarded) {
      await _saveState();
    }
  }

  Future<void> _useHint() async {
    const cost = 15;
    if (widget.storage.coins < cost) {
      setState(() {
        _feedback = 'سکه کافی نیست! (نیاز به ${cost.fa} سکه)';
        _feedbackIsError = true;
      });
      return;
    }
    final remaining =
        _puzzle.words.where((w) => !_foundWords.contains(w)).toList();
    if (remaining.isEmpty) return;

    await widget.storage.addCoins(-cost);
    final pick = remaining[Random().nextInt(remaining.length)];
    final prefix = pick.length >= 2 ? pick.substring(0, 2) : pick;
    setState(() {
      _feedbackIsError = false;
      _feedback = 'راهنما: کلمهٔ ${pick.length.fa} حرفی با شروع «$prefix...»';
    });
  }

  void _showStageCompleteDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F2C3F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'استاد کندو شدی! 🍯👑',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFFBBF24),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          'به امتیاز هدف (${_targetScore.fa}) رسیدی!\n\n'
          'پاداش: +۳۵ سکه و +۱ کلید 🔑\n'
          'می‌توانی کلمات باقی‌مانده را هم پیدا کنی یا به کندوی بعدی بروی.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, height: 1.5),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'ادامه همین کندو',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: const Color(0xFF071A26),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _puzzleIndex = widget.storage.spellingBeeSolvedCount;
                _initPuzzle();
              });
            },
            child: const Text(
              'کندوی بعدی',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hexButton({
    required String letter,
    required bool isCenter,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipPath(
        clipper: _HexagonClipper(),
        child: Container(
          width: 72,
          height: 66,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isCenter
                  ? const [Color(0xFFFBBF24), Color(0xFFD97706)]
                  : const [Color(0xFF14455E), Color(0xFF0D2E40)],
            ),
          ),
          child: Text(
            letter,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: isCenter ? const Color(0xFF071A26) : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHoneycomb() {
    const double radius = 68;
    return SizedBox(
      width: 220,
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (int i = 0; i < 6; i++)
            Transform.translate(
              offset: Offset(
                radius * cos((i * 60 - 90) * pi / 180),
                radius * sin((i * 60 - 90) * pi / 180),
              ),
              child: _hexButton(
                letter: _outerLetters[i],
                isCenter: false,
                onTap: () => _tapLetter(_outerLetters[i]),
              ),
            ),
          _hexButton(
            letter: _puzzle.center,
            isCenter: true,
            onTap: () => _tapLetter(_puzzle.center),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_score / max(1, _targetScore)).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFF071A26),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2536),
        title: Text(
          'کندوی کلمات • مرحله ${(_puzzleIndex + 1).fa}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.lightbulb_outline_rounded,
                color: Color(0xFFFBBF24)),
            tooltip: 'راهنما (۱۵ سکه)',
            onPressed: _useHint,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Column(
            children: [
              // Rank & Progress bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F2C3F),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFFBBF24).withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _rankLabel,
                          style: const TextStyle(
                            color: Color(0xFFFBBF24),
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'امتیاز: ${_score.fa} / ${_targetScore.fa}  •  ${_foundWords.length.fa} از ${_puzzle.words.length.fa} کلمه',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFFBBF24),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Found words chips
              SizedBox(
                height: 36,
                child: _foundWords.isEmpty
                    ? Center(
                        child: Text(
                          _puzzle.title,
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : ListView(
                        scrollDirection: Axis.horizontal,
                        children: _foundWords.toList().reversed.map((w) {
                          final isPan = _puzzle.isPangram(w);
                          return Container(
                            margin: const EdgeInsets.only(left: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isPan
                                  ? const Color(0xFFF59E0B)
                                      .withValues(alpha: 0.25)
                                  : Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isPan
                                    ? const Color(0xFFFBBF24)
                                    : Colors.white24,
                              ),
                            ),
                            child: Text(
                              isPan ? '👑 $w' : w,
                              style: TextStyle(
                                color: isPan
                                    ? const Color(0xFFFDE68A)
                                    : Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              ),
              const Spacer(),
              // Feedback message
              if (_feedback.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: _feedbackIsError
                        ? const Color(0xFFEF4444).withValues(alpha: 0.18)
                        : const Color(0xFF10B981).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _feedback,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _feedbackIsError
                          ? const Color(0xFFFCA5A5)
                          : const Color(0xFF6EE7B7),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              // Current typed word preview
              Container(
                height: 48,
                alignment: Alignment.center,
                child: Text(
                  _currentWord.isEmpty ? 'حروف را لمس کن...' : _currentWord,
                  style: TextStyle(
                    fontSize: _currentWord.isEmpty ? 16 : 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: _currentWord.isEmpty ? 0 : 2,
                    color: _currentWord.isEmpty
                        ? Colors.white30
                        : const Color(0xFFFDE68A),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Honeycomb
              _buildHoneycomb(),
              const Spacer(),
              // Controls: Backspace, Shuffle, Submit
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white24),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _backspace,
                      icon: const Icon(Icons.backspace_outlined, size: 18),
                      label: const Text('پاک'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF14455E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(14),
                    ),
                    onPressed: _shuffleOuter,
                    tooltip: 'به‌هم‌زدن حروف',
                    icon: const Icon(Icons.shuffle_rounded),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        foregroundColor: const Color(0xFF071A26),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _submitWord,
                      icon: const Icon(Icons.check_circle_rounded, size: 20),
                      label: const Text(
                        'ثبت کلمه',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HexagonClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(w * 0.25, 0)
      ..lineTo(w * 0.75, 0)
      ..lineTo(w, h * 0.5)
      ..lineTo(w * 0.75, h)
      ..lineTo(w * 0.25, h)
      ..lineTo(0, h * 0.5)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
