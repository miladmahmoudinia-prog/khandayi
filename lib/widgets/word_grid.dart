import 'package:flutter/material.dart';

class WordGrid extends StatelessWidget {
  final List<String> words;
  final String goldenWord;
  final Set<String> foundWords;
  final Set<String> revealedCells; // format: "wordIndex:charIndex"
  final bool targetHintMode;
  final void Function(int wordIndex, int charIndex) onCellTap;

  const WordGrid({
    super.key,
    required this.words,
    required this.goldenWord,
    required this.foundWords,
    required this.revealedCells,
    required this.targetHintMode,
    required this.onCellTap,
  });

  @override
  Widget build(BuildContext context) {
    final compact = words.length > 6;
    final tileSize = compact ? 34.0 : 42.0;
    final fontSize = compact ? 18.0 : 22.0;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 14,
          runSpacing: compact ? 8 : 11,
          children: [
            for (int wIdx = 0; wIdx < words.length; wIdx++)
              _buildWordRow(
                wordIndex: wIdx,
                word: words[wIdx],
                isFound: foundWords.contains(words[wIdx]),
                tileSize: tileSize,
                fontSize: fontSize,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWordRow({
    required int wordIndex,
    required String word,
    required bool isFound,
    required double tileSize,
    required double fontSize,
  }) {
    final chars = word.split('');
    final isGolden = word == goldenWord;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: isGolden ? const EdgeInsets.symmetric(horizontal: 5, vertical: 3) : null,
        decoration: isGolden
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFFBBF24).withValues(alpha: isFound ? 0.9 : 0.55),
                  width: 1.5,
                ),
                color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
              )
            : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isGolden)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.vpn_key_rounded,
                  size: 16,
                  color: isFound ? const Color(0xFFFBBF24) : const Color(0xFFFDE68A),
                ),
              ),
            for (int cIdx = 0; cIdx < chars.length; cIdx++)
              _buildTile(
                wordIndex: wordIndex,
                charIndex: cIdx,
                char: chars[cIdx],
                isFound: isFound,
                isGolden: isGolden,
                isHintRevealed: revealedCells.contains('$wordIndex:$cIdx'),
                tileSize: tileSize,
                fontSize: fontSize,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile({
    required int wordIndex,
    required int charIndex,
    required String char,
    required bool isFound,
    required bool isGolden,
    required bool isHintRevealed,
    required double tileSize,
    required double fontSize,
  }) {
    final visible = isFound || isHintRevealed;
    final canTarget = targetHintMode && !visible;

    return GestureDetector(
      onTap: canTarget ? () => onCellTap(wordIndex, charIndex) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        width: tileSize,
        height: tileSize,
        margin: const EdgeInsets.symmetric(horizontal: 2.5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: isFound
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isGolden
                      ? const [Color(0xFFFBBF24), Color(0xFFD97706)]
                      : const [Color(0xFF14B8A6), Color(0xFF0F766E)],
                )
              : isHintRevealed
                  ? const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                    )
                  : null,
          color: visible
              ? null
              : canTarget
                  ? const Color(0xFFF59E0B).withValues(alpha: 0.35)
                  : const Color(0xFF0B2536).withValues(alpha: 0.72),
          border: Border.all(
            color: canTarget
                ? const Color(0xFFFBBF24)
                : visible
                    ? Colors.white.withValues(alpha: 0.7)
                    : Colors.white.withValues(alpha: 0.25),
            width: canTarget ? 2.2 : 1.4,
          ),
          boxShadow: visible
              ? [
                  BoxShadow(
                    color: (isFound
                            ? const Color(0xFF14B8A6)
                            : const Color(0xFFF59E0B))
                        .withValues(alpha: 0.45),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          visible ? char : (canTarget ? '؟' : ''),
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}
