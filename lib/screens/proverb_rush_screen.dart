import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/game_storage.dart';
import '../widgets/khandayi_mascot.dart';
import '../utils/persian_digits.dart';

class _ProverbEntry {
  final List<String> words;
  final List<String> decoys;

  const _ProverbEntry({required this.words, required this.decoys});
}

/// Fast-paced 45-second Iranian Proverb Ordering Challenge ("ضرب‌المثل شکسته").
/// Includes decoy words and evaluates the answer only when "بررسی و ثبت" is tapped.
class ProverbRushScreen extends StatefulWidget {
  final GameStorage storage;

  const ProverbRushScreen({super.key, required this.storage});

  @override
  State<ProverbRushScreen> createState() => _ProverbRushScreenState();
}

class _ProverbRushScreenState extends State<ProverbRushScreen> {
  static const List<_ProverbEntry> _proverbs = [
    _ProverbEntry(
      words: ['از', 'تو', 'حرکت', 'از', 'خدا', 'برکت'],
      decoys: ['تلاش', 'رحمت'],
    ),
    _ProverbEntry(
      words: ['نابرده', 'رنج', 'گنج', 'میسر', 'نمی‌شود'],
      decoys: ['سختی', 'پیدا'],
    ),
    _ProverbEntry(
      words: ['جوجه', 'را', 'آخر', 'پاییز', 'می‌شمارند'],
      decoys: ['اول', 'زمستان'],
    ),
    _ProverbEntry(
      words: ['سنگ', 'بزرگ', 'علامت', 'نزدن', 'است'],
      decoys: ['کوچک', 'نشانه'],
    ),
    _ProverbEntry(
      words: ['کار', 'نیکو', 'کردن', 'از', 'پر', 'کردن', 'است'],
      decoys: ['تند', 'زیاد'],
    ),
    _ProverbEntry(
      words: ['با', 'یک', 'گل', 'بهار', 'نمی‌شود'],
      decoys: ['دو', 'تابستان'],
    ),
    _ProverbEntry(
      words: ['هر', 'که', 'بامش', 'بیش', 'برفش', 'بیشتر'],
      decoys: ['سقفش', 'کمتر'],
    ),
    _ProverbEntry(
      words: ['قطره', 'قطره', 'جمع', 'گردد', 'وانگهی', 'دریا', 'شود'],
      decoys: ['باران', 'رود'],
    ),
    _ProverbEntry(
      words: ['چراغی', 'که', 'به', 'خانه', 'رواست', 'به', 'مسجد', 'حرام', 'است'],
      decoys: ['کوچه', 'روشن'],
    ),
    _ProverbEntry(
      words: ['آب', 'که', 'از', 'سر', 'گذشت', 'چه', 'یک', 'وجب', 'چه', 'صد', 'وجب'],
      decoys: ['دست', 'هزار'],
    ),
    _ProverbEntry(
      words: ['دندان', 'اسب', 'پیشکشی', 'را', 'نمی‌شمارند'],
      decoys: ['چشم', 'فروشی'],
    ),
    _ProverbEntry(
      words: ['شنیدن', 'کی', 'بود', 'مانند', 'دیدن'],
      decoys: ['گفتن', 'خواندن'],
    ),
    _ProverbEntry(
      words: ['کوه', 'به', 'کوه', 'نمی‌رسد', 'آدم', 'به', 'آدم', 'می‌رسد'],
      decoys: ['دریا', 'دوست'],
    ),
    _ProverbEntry(
      words: ['در', 'دیزی', 'باز', 'است', 'حیای', 'گربه', 'کجا', 'رفته'],
      decoys: ['بسته', 'موش'],
    ),
    _ProverbEntry(
      words: ['مار', 'گزیده', 'از', 'ریسمان', 'سیاه', 'و', 'سفید', 'می‌ترسد'],
      decoys: ['طناب', 'سرخ'],
    ),
  ];

  Timer? _timer;
  int _secondsLeft = 45;
  int _score = 0;
  int _combo = 0;
  bool _running = false;
  bool _finished = false;

  late List<String> _targetWords;
  late List<String> _poolWords;
  final List<String> _pickedWords = [];
  int _currentProverbIdx = 0;
  String? _feedbackMessage;
  Color _feedbackColor = const Color(0xFFEF4444);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startGame() {
    _timer?.cancel();
    setState(() {
      _secondsLeft = 45;
      _score = 0;
      _combo = 0;
      _running = true;
      _finished = false;
      _feedbackMessage = null;
      _currentProverbIdx = math.Random().nextInt(_proverbs.length);
      _loadProverb();
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        _finishGame();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _loadProverb() {
    final entry = _proverbs[_currentProverbIdx];
    _targetWords = List<String>.from(entry.words);
    _poolWords = [...entry.words, ...entry.decoys]..shuffle(math.Random());
    _pickedWords.clear();
  }

  void _pickWord(int poolIndex) {
    if (!_running || _finished) return;
    HapticFeedback.selectionClick();
    setState(() {
      _feedbackMessage = null;
      _pickedWords.add(_poolWords.removeAt(poolIndex));
    });
  }

  void _unpickWord(int pickedIndex) {
    if (!_running || _finished) return;
    HapticFeedback.selectionClick();
    setState(() {
      _feedbackMessage = null;
      _poolWords.add(_pickedWords.removeAt(pickedIndex));
    });
  }

  void _clearPicked() {
    if (!_running || _finished || _pickedWords.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _feedbackMessage = null;
      _poolWords.addAll(_pickedWords);
      _pickedWords.clear();
    });
  }

  void _submitAnswer() {
    if (!_running || _finished || _pickedWords.isEmpty) return;

    final isExactMatch = _pickedWords.length == _targetWords.length &&
        List.generate(_targetWords.length, (i) => _pickedWords[i] == _targetWords[i])
            .every((ok) => ok);

    if (isExactMatch) {
      HapticFeedback.mediumImpact();
      setState(() {
        _combo++;
        final gained = 20 + (_combo * 5);
        _score += gained;
        _secondsLeft = (_secondsLeft + 5).clamp(0, 60);
        _feedbackColor = const Color(0xFF10B981);
        _feedbackMessage = 'درست بود! \u2066+${gained.fa}\u2069 امتیاز و \u2066+۵\u2069 ثانیه 🎉';
        _currentProverbIdx = (_currentProverbIdx + 1) % _proverbs.length;
        _loadProverb();
      });
    } else {
      HapticFeedback.vibrate();
      setState(() {
        _combo = 0;
        _feedbackColor = const Color(0xFFEF4444);
        _feedbackMessage =
            'ترتیب اشتباهه یا کلمهٔ فریبنده انتخاب کردی! روی کلمات بالا بزن تا برگردن.';
      });
    }
  }

  Future<void> _finishGame() async {
    final earnedCoins = (_score ~/ 2).clamp(10, 120);
    final earnedKey = _score >= 60 ? 1 : 0;
    await widget.storage.addCoins(earnedCoins);
    if (earnedKey > 0) {
      await widget.storage.addKeys(earnedKey);
    }
    await widget.storage.updateProverbBestScore(_score);
    if (!mounted) return;
    setState(() {
      _secondsLeft = 0;
      _running = false;
      _finished = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF071A26),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2536),
        title: const Text(
          'ضرب‌المثل شکسته ⚡',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Top HUD
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _hudPill(
                    Icons.timer_rounded,
                    '${_secondsLeft.fa} ثانیه',
                    _secondsLeft <= 10
                        ? const Color(0xFFEF4444)
                        : const Color(0xFF2EC4B6),
                  ),
                  _hudPill(
                    Icons.bolt_rounded,
                    'امتیاز: ${_score.fa}',
                    const Color(0xFFF59E0B),
                  ),
                  _hudPill(
                    Icons.emoji_events_rounded,
                    'رکورد: ${widget.storage.proverbBestScore.fa}',
                    const Color(0xFFA855F7),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (!_running && !_finished) ...[
                const Spacer(),
                const KhanDayiMascot(
                  title: 'چالش سرعتی خان‌دایی!',
                  message:
                      'کلماتِ ضرب‌المثل‌های ایرانی به هم ریختن و چند کلمهٔ فریبنده هم بینشونه! کلمات درست رو بالا بچین و «بررسی و ثبت» رو بزن.',
                  mood: KhanDayiMood.welcome,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _startGame,
                    icon: const Icon(Icons.play_arrow_rounded, size: 28),
                    label: const Text(
                      'شروع چالش!',
                      style:
                          TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF59E0B),
                      foregroundColor: const Color(0xFF1E293B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
              ] else if (_finished) ...[
                const Spacer(),
                KhanDayiMascot(
                  title: 'وقت تموم شد! 🎉',
                  message:
                      'امتیازت شد ${_score.fa}! \u2066+${(_score ~/ 2).clamp(10, 120).fa}\u2069 سکه ${_score >= 60 ? 'و \u2066+۱\u2069 کلید طلایی 🔑 ' : ''}به دست آوردی!',
                  mood: KhanDayiMood.celebrate,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _startGame,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text(
                      'دور بعدی!',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
              ] else ...[
                // Answer Box (tappable words to move back down)
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 110),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F2C3F),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFF2EC4B6).withValues(alpha: 0.7),
                      width: 1.8,
                    ),
                  ),
                  child: _pickedWords.isEmpty
                      ? const Center(
                          child: Text(
                            'کلمات درست رو انتخاب کن تا بیان بالا (مواظب کلمات فریبنده باش!)',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white54, fontSize: 13.5),
                          ),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (int i = 0; i < _pickedWords.length; i++)
                              GestureDetector(
                                onTap: () => _unpickWord(i),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0F766E),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: const Color(0xFF2EC4B6),
                                    ),
                                  ),
                                  child: Text(
                                    _pickedWords[i],
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),

                if (_feedbackMessage != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: _feedbackColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _feedbackColor),
                    ),
                    child: Text(
                      _feedbackMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Shuffled Word Pool (includes decoys)
                Expanded(
                  child: SingleChildScrollView(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (int i = 0; i < _poolWords.length; i++)
                          GestureDetector(
                            onTap: () => _pickWord(i),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF163A50),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFFF59E0B),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Text(
                                _poolWords[i],
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFFFFBEB),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Action Row: Submit ("بررسی و ثبت") + Clear ("پاک کردن")
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _pickedWords.isEmpty ? null : _submitAnswer,
                          icon: const Icon(Icons.check_circle_rounded),
                          label: const Text(
                            'بررسی و ثبت',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2EC4B6),
                            foregroundColor: const Color(0xFF071A26),
                            disabledBackgroundColor: Colors.white12,
                            disabledForegroundColor: Colors.white38,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: _pickedWords.isEmpty ? null : _clearPicked,
                          icon: const Icon(Icons.backspace_outlined, size: 18),
                          label: const Text(
                            'پاک کردن',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white70,
                            side: const BorderSide(color: Colors.white24),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _hudPill(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0F2C3F),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}
