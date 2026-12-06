import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/game_storage.dart';
import '../utils/persian_digits.dart';

class _ConnectionGroup {
  final String title;
  final List<String> words;
  final Color color;

  const _ConnectionGroup({
    required this.title,
    required this.words,
    required this.color,
  });
}

class _ConnectionPuzzle {
  final String subtitle;
  final List<_ConnectionGroup> groups;

  const _ConnectionPuzzle({
    required this.subtitle,
    required this.groups,
  });
}

/// «پیوندها» — الهام‌گرفته از NYT Connections:
/// ۱۶ کلمه فارسی با تله‌های معنایی که باید در ۴ دستهٔ ۴تایی با حداکثر ۴ خطا گروه‌بندی شوند.
class ConnectionsScreen extends StatefulWidget {
  final GameStorage storage;

  const ConnectionsScreen({super.key, required this.storage});

  @override
  State<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends State<ConnectionsScreen> {
  static const int _maxMistakes = 4;

  static const List<_ConnectionPuzzle> _puzzles = [
    _ConnectionPuzzle(
      subtitle: 'تلهٔ کلمات چندمعنایی',
      groups: [
        _ConnectionGroup(
          title: 'گربه‌سانان وحشی',
          words: ['ببر', 'پلنگ', 'یوز', 'شیر'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'لبنیات سنتی',
          words: ['ماست', 'پنیر', 'کشک', 'دوغ'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'ابزارهای لوله‌کشی',
          words: ['فلکه', 'زانو', 'واشر', 'مهره'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'کلماتی که با «آب» ترکیب می‌شوند',
          words: ['بند', 'شار', 'انبار', 'نما'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'فصل‌ها، شاعران و پنهان‌ها',
      groups: [
        _ConnectionGroup(
          title: 'ماه‌های پاییز و زمستان',
          words: ['مهر', 'آبان', 'آذر', 'دی'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'احساسات و عواطف',
          words: ['عشق', 'امید', 'حسرت', 'خشم'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'شاعران کلاسیک ایران',
          words: ['حافظ', 'سعدی', 'خیام', 'عطار'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'اشیای روی میز تحریر',
          words: ['دوات', 'کاغذ', 'خط‌کش', 'قیچی'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ رنگ، سنگ و موسیقی',
      groups: [
        _ConnectionGroup(
          title: 'سازهای سنتی ایرانی',
          words: ['تار', 'سنتور', 'کمانچه', 'نی'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'سنگ‌های قیمتی',
          words: ['فیروزه', 'عقیق', 'یاقوت', 'زمرد'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'واحدهای زمان',
          words: ['قرن', 'دهه', 'فصل', 'هفته'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «شب» می‌آیند',
          words: ['بو', 'نم', 'چراغ', 'تاب'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ خوراکی، شهر و ضرب‌المثل',
      groups: [
        _ConnectionGroup(
          title: 'ادویه‌ها و چاشنی‌ها',
          words: ['سیر', 'فلفل', 'زردچوبه', 'دارچین'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'انواع سفر و حرکت',
          words: ['کوچ', 'سفر', 'گذر', 'هجرت'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'بخش‌های یک کتاب',
          words: ['جلد', 'فصل', 'فهرست', 'مقدمه'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'مهره‌های شطرنج',
          words: ['شاه', 'وزیر', 'رخ', 'فیل'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ طبیعت و نجوم',
      groups: [
        _ConnectionGroup(
          title: 'سیاره‌های منظومه شمسی',
          words: ['عطارد', 'زهره', 'مریخ', 'زحل'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'پدیده‌های جوی',
          words: ['تگرگ', 'مه', 'رعد', 'بوران'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'درختان مثمر',
          words: ['انار', 'گردو', 'بادام', 'انجیر'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'کلماتی که با «دل» ترکیب می‌شوند',
          words: ['تنگ', 'خوش', 'سوز', 'نشین'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ آب، نور و چهره',
      groups: [
        _ConnectionGroup(
          title: 'انواع باد',
          words: ['نسیم', 'توفان', 'گردباد', 'بوران'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'منابع نور',
          words: ['خورشید', 'شمع', 'فانوس', 'مهتاب'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'اعضای چهره',
          words: ['ابرو', 'مژه', 'گونه', 'چانه'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «چشم» می‌آیند',
          words: ['انداز', 'نواز', 'پوش', 'پزشک'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ هنر، شیرینی و ورزش',
      groups: [
        _ConnectionGroup(
          title: 'شیرینی‌های سنتی',
          words: ['گز', 'سوهان', 'قطاب', 'باقلوا'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'صنایع دستی ایران',
          words: ['قالی', 'مینا', 'خاتم', 'ترمه'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'ورزش‌های رزمی',
          words: ['کشتی', 'جودو', 'کاراته', 'تکواندو'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «دست» می‌آیند',
          words: ['کش', 'بند', 'مال', 'مزد'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ دریا، خانه و نگارش',
      groups: [
        _ConnectionGroup(
          title: 'جانوران دریایی',
          words: ['نهنگ', 'کوسه', 'دلفین', 'هشت‌پا'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'بخش‌های خانه',
          words: ['حیاط', 'ایوان', 'زیرزمین', 'پشت‌بام'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'نشانه‌های نگارشی',
          words: ['ویرگول', 'نقطه', 'گیومه', 'پرانتز'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «سر» می‌آیند',
          words: ['باز', 'پوش', 'مشق', 'گذشت'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ شاهنامه، پوشاک و سفر',
      groups: [
        _ConnectionGroup(
          title: 'پادشاهان شاهنامه',
          words: ['کیومرث', 'جمشید', 'فریدون', 'کیخسرو'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'پوشاک زمستانی',
          words: ['پالتو', 'شال', 'کلاه', 'دستکش'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'وسایل نقلیه',
          words: ['قطار', 'کشتی', 'مترو', 'دوچرخه'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «پا» می‌آیند',
          words: ['برجا', 'دراز', 'بند', 'کوب'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ طبیعت، کوه و پرنده',
      groups: [
        _ConnectionGroup(
          title: 'حبوبات',
          words: ['نخود', 'لوبیا', 'عدس', 'ماش'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'کوه‌های ایران',
          words: ['دماوند', 'سبلان', 'سهند', 'دنا'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'پرندگان شکاری',
          words: ['عقاب', 'شاهین', 'قوش', 'باز'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «خوش» می‌آیند',
          words: ['بو', 'مزه', 'رفتار', 'شانس'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ علم، هنر و سفر',
      groups: [
        _ConnectionGroup(
          title: 'فلزات آشنا',
          words: ['طلا', 'نقره', 'آهن', 'مس'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'هنرهای هفتگانه',
          words: ['سینما', 'تئاتر', 'نقاشی', 'معماری'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'لوازم سفر',
          words: ['چمدان', 'گذرنامه', 'نقشه', 'قطب‌نما'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «هم» می‌آیند',
          words: ['سفر', 'کلاس', 'سایه', 'وطن'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ گل، سبزی و آشپزخانه',
      groups: [
        _ConnectionGroup(
          title: 'گل‌های بهاری',
          words: ['لاله', 'نرگس', 'بنفشه', 'سنبل'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'ظروف آشپزخانه',
          words: ['قابلمه', 'تابه', 'کاسه', 'بشقاب'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'سبزی‌های معطر',
          words: ['نعناع', 'ریحان', 'جعفری', 'ترخون'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «گل» می‌آیند',
          words: ['دان', 'برگ', 'ستان', 'فروش'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ بازی، رنگ و شغل',
      groups: [
        _ConnectionGroup(
          title: 'بازی‌های فکری',
          words: ['شطرنج', 'تخته', 'دومینو', 'منچ'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'رنگ‌های اصلی و فرعی',
          words: ['قرمز', 'آبی', 'زرد', 'سبز'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'مشاغل قدیمی',
          words: ['مسگر', 'آهنگر', 'کوزه‌گر', 'عطار'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «روز» می‌آیند',
          words: ['نامه', 'گار', 'مره', 'شمار'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ بدن، ابزار و آسمان',
      groups: [
        _ConnectionGroup(
          title: 'اندام‌های داخلی',
          words: ['قلب', 'ریه', 'کبد', 'معده'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'ابزار نجاری',
          words: ['اره', 'رنده', 'چکش', 'اسکنه'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'اجرام آسمانی',
          words: ['ستاره', 'شهاب', 'کهکشان', 'سحابی'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «آتش» می‌آیند',
          words: ['فشان', 'نشان', 'بس', 'سوزی'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ نوشیدنی و جغرافیا',
      groups: [
        _ConnectionGroup(
          title: 'نوشیدنی‌های گرم',
          words: ['چای', 'قهوه', 'دمنوش', 'شیرکاکائو'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'دریاچه‌های ایران',
          words: ['ارومیه', 'خزر', 'زریوار', 'گهر'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'جهت‌های جغرافیایی',
          words: ['شمال', 'جنوب', 'شرق', 'غرب'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «نور» می‌آیند',
          words: ['افکن', 'چشم', 'بخش', 'پاش'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ میوه، ادبیات و موسیقی',
      groups: [
        _ConnectionGroup(
          title: 'مرکبات',
          words: ['پرتقال', 'نارنگی', 'لیمو', 'گریپ‌فروت'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'آثار ادبی ایران',
          words: ['شاهنامه', 'گلستان', 'بوستان', 'مثنوی'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'عناصر موسیقی',
          words: ['آهنگ', 'ملودی', 'ریتم', 'ترانه'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «خود» می‌آیند',
          words: ['کار', 'نویس', 'رو', 'ساز'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ حشرات، مدرسه و ورزش',
      groups: [
        _ConnectionGroup(
          title: 'حشرات',
          words: ['پروانه', 'زنبور', 'مورچه', 'سنجاقک'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'لوازم مدرسه',
          words: ['دفتر', 'مداد', 'پاک‌کن', 'تراش'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'ورزش‌های آبی',
          words: ['شنا', 'شیرجه', 'قایقرانی', 'واترپلو'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «پیش» می‌آیند',
          words: ['رفت', 'نهاد', 'بینی', 'آهنگ'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ غذا، حیوان و زمان',
      groups: [
        _ConnectionGroup(
          title: 'خورش‌های ایرانی',
          words: ['فسنجان', 'قیمه', 'کرفس', 'بادمجان'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'حیوانات اهلی',
          words: ['اسب', 'گاو', 'گوسفند', 'مرغ'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'اوقات شبانه‌روز',
          words: ['سپیده', 'ظهر', 'غروب', 'نیمه‌شب'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «کار» می‌آیند',
          words: ['گاه', 'خانه', 'نامه', 'آموز'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ پارچه، مزه و مکان',
      groups: [
        _ConnectionGroup(
          title: 'انواع پارچه',
          words: ['ابریشم', 'مخمل', 'کتان', 'پشم'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'مزه‌ها',
          words: ['شیرین', 'ترش', 'شور', 'تلخ'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'مکان‌های عمومی',
          words: ['کتابخانه', 'موزه', 'بوستان', 'فرهنگسرا'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «کتاب» می‌آیند',
          words: ['فروشی', 'چه', 'دار', 'خوان'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
    _ConnectionPuzzle(
      subtitle: 'تلهٔ نهایی عمارت خان‌دایی',
      groups: [
        _ConnectionGroup(
          title: 'واحدهای اندازه‌گیری',
          words: ['متر', 'کیلوگرم', 'لیتر', 'ثانیه'],
          color: Color(0xFFEAB308),
        ),
        _ConnectionGroup(
          title: 'حواس پنج‌گانه',
          words: ['بینایی', 'شنوایی', 'چشایی', 'بویایی'],
          color: Color(0xFF22C55E),
        ),
        _ConnectionGroup(
          title: 'نمادهای نوروز',
          words: ['سبزه', 'سمنو', 'سنجد', 'سماق'],
          color: Color(0xFF38BDF8),
        ),
        _ConnectionGroup(
          title: 'پس از «آسمان» می‌آیند',
          words: ['خراش', 'پیما', 'سنگ', 'گون'],
          color: Color(0xFFA855F7),
        ),
      ],
    ),
  ];

  late int _puzzleIndex;
  final List<_ConnectionGroup> _solvedGroups = [];
  List<String> _remainingWords = [];
  final Set<String> _selected = {};
  int _mistakesLeft = _maxMistakes;
  String? _feedback;
  bool _isGameOver = false;

  _ConnectionPuzzle get _puzzle => _puzzles[_puzzleIndex % _puzzles.length];

  @override
  void initState() {
    super.initState();
    _puzzleIndex = widget.storage.connectionsSolvedCount;
    _initPuzzle();
    _restoreState();
  }

  void _initPuzzle() {
    _solvedGroups.clear();
    _selected.clear();
    _mistakesLeft = _maxMistakes;
    _feedback = null;
    _isGameOver = false;
    _remainingWords = [
      for (final g in _puzzle.groups) ...g.words,
    ]..shuffle(math.Random(_puzzleIndex + 42));
  }

  void _restoreState() {
    final saved = widget.storage.loadMiniGameState('connections');
    if (saved['puzzleIndex'] != _puzzleIndex) return;
    final solvedTitles =
        (saved['solvedTitles'] as List?)?.cast<String>().toSet() ?? const {};
    for (final g in _puzzle.groups) {
      if (solvedTitles.contains(g.title)) {
        _solvedGroups.add(g);
        _remainingWords.removeWhere((w) => g.words.contains(w));
      }
    }
    final savedMistakes = saved['mistakesLeft'];
    if (savedMistakes is int &&
        savedMistakes > 0 &&
        savedMistakes <= _maxMistakes) {
      _mistakesLeft = savedMistakes;
    }
    if (_solvedGroups.isNotEmpty || _mistakesLeft < _maxMistakes) {
      _feedback = 'ادامه بازی قبلی بازیابی شد';
    }
  }

  Future<void> _saveState() async {
    await widget.storage.saveMiniGameState('connections', {
      'puzzleIndex': _puzzleIndex,
      'solvedTitles': _solvedGroups.map((g) => g.title).toList(),
      'mistakesLeft': _mistakesLeft,
    });
  }

  void _toggleWord(String word) {
    if (_isGameOver) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (_selected.contains(word)) {
        _selected.remove(word);
      } else if (_selected.length < 4) {
        _selected.add(word);
      }
      _feedback = null;
    });
  }

  void _shuffleRemaining() {
    if (_isGameOver) return;
    HapticFeedback.lightImpact();
    setState(() {
      _remainingWords.shuffle();
    });
  }

  Future<void> _submitSelection() async {
    if (_selected.length != 4 || _isGameOver) return;

    // Check if matches any unsolved group
    _ConnectionGroup? matched;
    bool oneAway = false;

    for (final group in _puzzle.groups) {
      if (_solvedGroups.contains(group)) continue;
      final overlap = _selected.intersection(group.words.toSet()).length;
      if (overlap == 4) {
        matched = group;
        break;
      } else if (overlap == 3) {
        oneAway = true;
      }
    }

    if (matched != null) {
      HapticFeedback.mediumImpact();
      setState(() {
        _solvedGroups.add(matched!);
        _remainingWords.removeWhere((w) => matched!.words.contains(w));
        _selected.clear();
        _feedback = 'آفرین! دستهٔ «${matched.title}» کشف شد ✨';
      });

      if (_solvedGroups.length == _puzzle.groups.length) {
        HapticFeedback.heavyImpact();
        final stageIndex = _puzzleIndex % _puzzles.length;
        final earnedKey = ((stageIndex + 1) % 4 == 0);
        final rewarded = await widget.storage.claimMiniGameStageReward(
          'connections',
          stageIndex,
          coins: 12,
          keys: earnedKey ? 1 : 0,
        );
        if (widget.storage.connectionsSolvedCount < _puzzles.length) {
          await widget.storage.incrementConnectionsSolved();
        }
        await widget.storage.clearMiniGameState('connections');
        if (!mounted) return;
        setState(() {
          _isGameOver = true;
          _feedback = rewarded
              ? (earnedKey
                  ? 'فوق‌العاده! هر ۴ پیوند کشف شد (\u2066+۱۲\u2069 سکه و \u2066+۱\u2069 کلید 🔑)'
                  : 'عالی! هر ۴ پیوند کشف شد (\u2066+۱۲\u2069 سکه)')
              : 'عالی! هر ۴ پیوند کشف شد (پاداش این مرحله قبلاً دریافت شده ✅)';
        });
      } else {
        await _saveState();
      }
      return;
    }

    // Wrong guess
    HapticFeedback.vibrate();
    setState(() {
      _mistakesLeft--;
      if (_mistakesLeft <= 0) {
        _isGameOver = true;
        // Reveal remaining groups
        for (final g in _puzzle.groups) {
          if (!_solvedGroups.contains(g)) {
            _solvedGroups.add(g);
          }
        }
        _remainingWords.clear();
        _selected.clear();
        _feedback = 'فرصت خطا تمام شد! دسته‌های درست نمایش داده شدند.';
      } else {
        _feedback = oneAway
            ? 'خیلی نزدیک بودی! فقط یکی اشتباهه 👀'
            : 'این ۴ کلمه پیوند مشترکی ندارند!';
      }
    });
    if (_mistakesLeft <= 0) {
      await widget.storage.clearMiniGameState('connections');
    } else {
      await _saveState();
    }
  }

  void _nextPuzzle() {
    setState(() {
      _puzzleIndex = _puzzleIndex + 1;
      _initPuzzle();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF071A26),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0B2536),
          title: Text(
            'پیوندها • مرحله ${((_puzzleIndex % _puzzles.length) + 1).fa} از ${_puzzles.length.fa}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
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
                            'پیشرفت اتاق: ${widget.storage.connectionsSolvedCount.clamp(0, _puzzles.length).fa} از ${_puzzles.length.fa} مرحله',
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
                          value: (widget.storage.connectionsSolvedCount /
                                  _puzzles.length)
                              .clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: Colors.white12,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFF59E0B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '۴ گروه ۴تایی با ارتباط پنهان بساز (${_puzzle.subtitle})',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),

                // Mistakes indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'فرصت خطا: ',
                      style: TextStyle(color: Colors.white60, fontSize: 12.5),
                    ),
                    ...List.generate(_maxMistakes, (i) {
                      final active = i < _mistakesLeft;
                      return Container(
                        width: 12,
                        height: 12,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active
                              ? const Color(0xFFF59E0B)
                              : Colors.white12,
                        ),
                      );
                    }),
                  ],
                ),

                if (_feedback != null)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F2C3F),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFFBBF24).withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      _feedback!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),

                const SizedBox(height: 12),

                // Solved Groups Banners
                for (final group in _solvedGroups)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: group.color.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: group.color, width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Text(
                          group.title,
                          style: TextStyle(
                            color: group.color,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          group.words.join('  •  '),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Remaining 4-column grid
                if (_remainingWords.isNotEmpty)
                  Expanded(
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1.22,
                      ),
                      itemCount: _remainingWords.length,
                      itemBuilder: (context, idx) {
                        final word = _remainingWords[idx];
                        final isSelected = _selected.contains(word);
                        return GestureDetector(
                          onTap: () => _toggleWord(word),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFF0F2C3F),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFFDE68A)
                                    : Colors.white24,
                                width: isSelected ? 2 : 1.2,
                              ),
                            ),
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                word,
                                style: TextStyle(
                                  color: isSelected
                                      ? const Color(0xFF0F172A)
                                      : Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  )
                else
                  const Spacer(),

                // Action Buttons
                if (_isGameOver)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _nextPuzzle,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text(
                        'مرحلهٔ بعدی پیوندها',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF14B8A6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  )
                else
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: _shuffleRemaining,
                        icon: const Icon(Icons.shuffle_rounded, size: 18),
                        label: const Text('بُر زدن'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: _selected.isEmpty
                            ? null
                            : () => setState(() => _selected.clear()),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('لغو انتخاب'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              _selected.length == 4 ? _submitSelection : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF14B8A6),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.white12,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'ثبت دسته (${_selected.length.fa}/۴)',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
