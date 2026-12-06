class Chapter {
  final int id;
  final String title;
  final String subtitle;
  final String background;
  final String accent;

  const Chapter({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.background,
    required this.accent,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'] as int,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      background: json['background'] as String,
      accent: json['accent'] as String,
    );
  }
}

class GameLevel {
  final int id;
  final int chapterId;
  final List<String> letters;
  final List<String> words;
  final List<String> bonusWords;
  final String goldenWord;
  final String goldenClue;
  final int rewardCoins;

  const GameLevel({
    required this.id,
    required this.chapterId,
    required this.letters,
    required this.words,
    required this.bonusWords,
    required this.goldenWord,
    required this.goldenClue,
    required this.rewardCoins,
  });

  factory GameLevel.fromJson(Map<String, dynamic> json) {
    final wordsList = List<String>.from(json['words'] as List);
    final fallbackGolden = wordsList.isNotEmpty ? wordsList.last : '';
    return GameLevel(
      id: json['id'] as int,
      chapterId: json['chapterId'] as int,
      letters: List<String>.from(json['letters'] as List),
      words: wordsList,
      bonusWords: List<String>.from(json['bonusWords'] as List),
      goldenWord: (json['goldenWord'] as String?) ?? fallbackGolden,
      goldenClue: (json['goldenClue'] as String?) ??
          'کلمه‌ی طلایی این مرحله رو پیدا کن تا کلید بگیری!',
      rewardCoins: (json['rewardCoins'] as int?) ?? 10,
    );
  }
}

class GameDataBundle {
  final List<Chapter> chapters;
  final List<GameLevel> levels;

  const GameDataBundle({
    required this.chapters,
    required this.levels,
  });

  Chapter chapterForLevel(int levelId) {
    final chapterId = ((levelId - 1) ~/ 20) + 1;
    return chapters.firstWhere(
      (c) => c.id == chapterId,
      orElse: () => chapters.first,
    );
  }

  GameLevel? levelById(int id) {
    for (final l in levels) {
      if (l.id == id) return l;
    }
    return null;
  }
}
