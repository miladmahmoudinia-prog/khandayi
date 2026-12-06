import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/game_storage.dart';
import '../widgets/khandayi_mascot.dart';
import '../utils/persian_digits.dart';

/// 3x3 Interactive Art Puzzle ("تابلوی گمشده عمارت").
/// Players unlock puzzle pieces by cracking Cipher Chests or spending keys,
/// then swap tiles to restore Khan-Dayi's secret courtyard painting!
class MansionPuzzleScreen extends StatefulWidget {
  final GameStorage storage;

  const MansionPuzzleScreen({super.key, required this.storage});

  @override
  State<MansionPuzzleScreen> createState() => _MansionPuzzleScreenState();
}

class _MansionPuzzleScreenState extends State<MansionPuzzleScreen> {
  // _order[slot] = original tile index (0..8)
  late List<int> _order;
  int? _selectedSlot;
  bool _solved = false;

  @override
  void initState() {
    super.initState();
    _solved = widget.storage.isPuzzleCompleted;
    if (_solved) {
      _order = List.generate(9, (i) => i);
    } else {
      _order = [2, 0, 4, 1, 5, 3, 7, 8, 6];
    }
  }

  Future<void> _unlockPieceWithKey() async {
    if (widget.storage.puzzlePieces >= 9) return;
    if (widget.storage.keys < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('کلید کافی نداری! از کلمه‌های طلایی کلید جمع کن 🔑'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }
    HapticFeedback.mediumImpact();
    await widget.storage.addKeys(-1);
    await widget.storage.addPuzzlePieces(1);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _onTileTap(int slot) async {
    if (_solved) return;
    final unlockedPieces = widget.storage.puzzlePieces;
    if (slot >= unlockedPieces) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('این تکه هنوز قفله! با کلید یا صندوقچه رمز بازش کن 🧩'),
          backgroundColor: Color(0xFF475569),
        ),
      );
      return;
    }

    HapticFeedback.selectionClick();
    if (_selectedSlot == null) {
      setState(() => _selectedSlot = slot);
      return;
    }
    if (_selectedSlot == slot) {
      setState(() => _selectedSlot = null);
      return;
    }

    setState(() {
      final tmp = _order[_selectedSlot!];
      _order[_selectedSlot!] = _order[slot];
      _order[slot] = tmp;
      _selectedSlot = null;
    });

    if (unlockedPieces >= 9 && _isSolved()) {
      HapticFeedback.heavyImpact();
      await widget.storage.markPuzzleCompleted();
      await widget.storage.addCoins(45);
      if (!mounted) return;
      setState(() => _solved = true);
    }
  }

  bool _isSolved() {
    for (int i = 0; i < 9; i++) {
      if (_order[i] != i) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final pieces = widget.storage.puzzlePieces;
    final boardSize = math.min(MediaQuery.of(context).size.width - 36, 360.0);

    return Scaffold(
      backgroundColor: const Color(0xFF071A26),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2536),
        title: const Text(
          'تابلوی گمشده عمارت',
          style: TextStyle(fontWeight: FontWeight.w800),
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
                  border: Border.all(color: const Color(0xFFA855F7)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.vpn_key_rounded,
                        color: Color(0xFFFBBF24), size: 17),
                    const SizedBox(width: 4),
                    Text(
                      widget.storage.keys.fa,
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
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              KhanDayiMascot(
                compact: true,
                title: _solved ? 'شاهکار کامل شد! 🏆' : 'پازل عمارت (${pieces.fa} از ۹ تکه)',
                message: _solved
                    ? 'تابلوی عمارت خان‌دایی رو کامل کردی و ۴۵ سکه جایزه گرفتی!'
                    : pieces < 9
                        ? 'تکه‌های باز رو با لمس جابه‌جا کن؛ بقیه‌ی تکه‌ها رو با کلید یا صندوقچه رمز باز کن!'
                        : 'همه ۹ تکه باز شدن! حالا روی دو تکه بزن تا جاشون عوض شه و تابلو کامل شه!',
                mood: _solved ? KhanDayiMood.celebrate : KhanDayiMood.clue,
              ),
              const SizedBox(height: 18),

              // 3x3 Puzzle Board
              Center(
                child: Container(
                  width: boardSize,
                  height: boardSize,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F2C3F),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _solved
                          ? const Color(0xFF10B981)
                          : const Color(0xFFF59E0B),
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.25),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 4,
                      mainAxisSpacing: 4,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, slot) {
                      final isUnlocked = slot < pieces || _solved;
                      final tileIdx = _order[slot];
                      final isSelected = _selectedSlot == slot;
                      final isCorrectSpot = tileIdx == slot && isUnlocked;

                      return GestureDetector(
                        onTap: () => _onTileTap(slot),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFFFBBF24)
                                  : isCorrectSpot
                                      ? const Color(0xFF10B981)
                                      : Colors.white24,
                              width: isSelected ? 3 : 1.5,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: isUnlocked
                              ? _PuzzleSlice(tileIndex: tileIdx)
                              : Container(
                                  color: const Color(0xFF071A26),
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.lock_rounded,
                                          color: Colors.white38, size: 28),
                                      SizedBox(height: 4),
                                      Text(
                                        'قفل',
                                        style: TextStyle(
                                          color: Colors.white38,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
                  ),
                ),
              ),

              const Spacer(),

              if (!_solved && pieces < 9)
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _unlockPieceWithKey,
                    icon: const Icon(Icons.vpn_key_rounded),
                    label: const Text(
                      'باز کردن ۱ تکه پازل با ۱ کلید 🔑',
                      style: TextStyle(
                        fontSize: 16,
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
            ],
          ),
        ),
      ),
    );
  }
}

class _PuzzleSlice extends StatelessWidget {
  final int tileIndex;

  const _PuzzleSlice({required this.tileIndex});

  @override
  Widget build(BuildContext context) {
    final row = tileIndex ~/ 3;
    final col = tileIndex % 3;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        return ClipRect(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: -col * w,
                top: -row * h,
                width: w * 3,
                height: h * 3,
                child: Image.asset(
                  'assets/images/puzzle_mansion.webp',
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
