import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GameStorage {
  static const _kCoins = 'kd_coins';
  static const _kKeys = 'kd_keys';
  static const _kHighestUnlocked = 'kd_highest_unlocked';
  static const _kBonusCount = 'kd_bonus_count';
  static const _kExtraChestCount = 'kd_extra_chest_count';
  static const _kExtraChestTier = 'kd_extra_chest_tier';
  static const _kLastDailyClaim = 'kd_last_daily_claim';
  static const _kWheelFreeDate = 'kd_wheel_free_date';
  static const _kWheelAdDate = 'kd_wheel_ad_date';
  static const _kWheelAdCount = 'kd_wheel_ad_count';
  static const _kLevelStatePrefix = 'kd_level_state_';
  static const _kGoldenClaimed = 'kd_golden_claimed';
  static const _kCipherSolved = 'kd_cipher_solved';
  static const _kCipherState = 'kd_cipher_state';
  static const _kCipherRewardDate = 'kd_cipher_reward_date';
  static const _kCipherRewardCount = 'kd_cipher_reward_count';
  static const _kPuzzlePieces = 'kd_puzzle_pieces';
  static const _kPuzzleCompleted = 'kd_puzzle_completed';
  static const _kProverbBest = 'kd_proverb_best';
  static const _kWordSearchSolved = 'kd_word_search_solved';
  static const _kUnlockedRooms = 'kd_unlocked_rooms';
  static const _kSaadiSolved = 'kd_saadi_solved';
  static const _kConnectionsSolved = 'kd_connections_solved';
  static const _kCodewordSolved = 'kd_codeword_solved';
  static const _kSpellingBeeSolved = 'kd_spelling_bee_solved';
  static const _kChapterRewardClaimed = 'kd_chapter_reward_claimed';

  static const int initialCoins = 60;
  static const int clueHintCost = 35;
  static const int randomHintCost = 40;
  static const int targetHintCost = 45;
  static const int dailyRewardCoins = 30;
  static const int maxAdSpinsPerDay = 2;
  static const int maxCipherRewardsPerDay = 3;

  final SharedPreferences _prefs;

  GameStorage(this._prefs);

  static Future<GameStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return GameStorage(prefs);
  }

  // ---- Coins ----
  int get coins => _prefs.getInt(_kCoins) ?? initialCoins;

  Future<void> setCoins(int value) async {
    await _prefs.setInt(_kCoins, value < 0 ? 0 : value);
  }

  Future<int> addCoins(int delta) async {
    final next = (coins + delta).clamp(0, 999999);
    await setCoins(next);
    return next;
  }

  // ---- Keys (Meta-game currency for unlocking nested games) ----
  int get keys => _prefs.getInt(_kKeys) ?? 0;

  Future<int> addKeys(int delta) async {
    final next = (keys + delta).clamp(0, 9999);
    await _prefs.setInt(_kKeys, next);
    return next;
  }

  // ---- Permanent Room Unlocks ----
  Set<String> get unlockedRooms {
    final list = _prefs.getStringList(_kUnlockedRooms) ?? const [];
    return list.toSet();
  }

  bool isRoomUnlocked(String roomId) {
    final rooms = unlockedRooms;
    if (rooms.contains(roomId)) return true;
    if (roomId == 'word_search' && rooms.contains('saadi_wordle')) return true;
    if (roomId == 'spelling_bee' && rooms.contains('codeword')) return true;
    return false;
  }

  Future<bool> unlockRoom(String roomId, int cost) async {
    if (isRoomUnlocked(roomId)) return true;
    if (keys < cost) return false;
    await addKeys(-cost);
    final set = unlockedRooms..add(roomId);
    await _prefs.setStringList(_kUnlockedRooms, set.toList());
    return true;
  }

  // ---- Adult Word Games Progress ----
  int get saadiSolvedCount => _prefs.getInt(_kSaadiSolved) ?? 0;

  Future<int> incrementSaadiSolved() async {
    final next = saadiSolvedCount + 1;
    await _prefs.setInt(_kSaadiSolved, next);
    return next;
  }

  int get connectionsSolvedCount => _prefs.getInt(_kConnectionsSolved) ?? 0;

  Future<int> incrementConnectionsSolved() async {
    final next = connectionsSolvedCount + 1;
    await _prefs.setInt(_kConnectionsSolved, next);
    return next;
  }

  int get codewordSolvedCount => _prefs.getInt(_kCodewordSolved) ?? 0;

  Future<int> incrementCodewordSolved() async {
    final next = codewordSolvedCount + 1;
    await _prefs.setInt(_kCodewordSolved, next);
    return next;
  }

  int get spellingBeeSolvedCount => _prefs.getInt(_kSpellingBeeSolved) ?? 0;

  Future<int> incrementSpellingBeeSolved() async {
    final next = spellingBeeSolvedCount + 1;
    await _prefs.setInt(_kSpellingBeeSolved, next);
    return next;
  }

  // ---- Golden Word tracking (1 key per level's golden word) ----
  Set<int> get claimedGoldenLevels {
    final list = _prefs.getStringList(_kGoldenClaimed) ?? const [];
    return list.map((e) => int.tryParse(e)).whereType<int>().toSet();
  }

  bool isGoldenClaimed(int levelId) => claimedGoldenLevels.contains(levelId);

  Future<bool> claimGoldenWord(int levelId) async {
    if (isGoldenClaimed(levelId)) return false;
    final set = claimedGoldenLevels..add(levelId);
    await _prefs.setStringList(
      _kGoldenClaimed,
      set.map((e) => e.toString()).toList(),
    );
    await addKeys(1);
    await addCoins(10);
    return true;
  }

  // ---- Chapter Completion Special Rewards ----
  int chapterRewardCoins(int chapterId) {
    switch (chapterId) {
      case 1:
        return 50;
      case 2:
        return 75;
      case 3:
        return 100;
      case 4:
        return 125;
      default:
        return 150;
    }
  }

  int chapterRewardKeys(int chapterId) {
    switch (chapterId) {
      case 1:
      case 2:
        return 2;
      case 3:
      case 4:
        return 3;
      default:
        return 5;
    }
  }

  Set<int> get claimedChapters {
    final list = _prefs.getStringList(_kChapterRewardClaimed) ?? const [];
    return list.map((e) => int.tryParse(e)).whereType<int>().toSet();
  }

  bool isChapterRewardClaimed(int chapterId) =>
      claimedChapters.contains(chapterId);

  Future<bool> claimChapterReward(int chapterId) async {
    if (isChapterRewardClaimed(chapterId)) return false;
    final set = claimedChapters..add(chapterId);
    await _prefs.setStringList(
      _kChapterRewardClaimed,
      set.map((e) => e.toString()).toList(),
    );
    await addCoins(chapterRewardCoins(chapterId));
    await addKeys(chapterRewardKeys(chapterId));
    return true;
  }

  // ---- Mini-game 1: Cipher Chest (Wordle-like) ----
  int get cipherSolvedCount => _prefs.getInt(_kCipherSolved) ?? 0;

  int get cipherRewardsEarnedToday {
    final last = _prefs.getString(_kCipherRewardDate);
    if (last != _todayKey()) return 0;
    return (_prefs.getInt(_kCipherRewardCount) ?? 0)
        .clamp(0, maxCipherRewardsPerDay);
  }

  bool get canEarnCipherReward =>
      cipherRewardsEarnedToday < maxCipherRewardsPerDay;

  Future<void> recordCipherReward() async {
    final today = _todayKey();
    final nextCount = cipherRewardsEarnedToday + 1;
    await _prefs.setString(_kCipherRewardDate, today);
    await _prefs.setInt(_kCipherRewardCount, nextCount);
  }

  Future<int> incrementCipherSolved() async {
    final next = cipherSolvedCount + 1;
    await _prefs.setInt(_kCipherSolved, next);
    await clearCipherRoundState();
    return next;
  }

  Map<String, dynamic> loadCipherRoundState() {
    final raw = _prefs.getString(_kCipherState);
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<void> saveCipherRoundState({
    required int round,
    required List<String> guesses,
    required bool clueRevealed,
    required Set<int> revealedPositions,
  }) async {
    final payload = jsonEncode({
      'round': round,
      'guesses': guesses,
      'clueRevealed': clueRevealed,
      'revealedPositions': revealedPositions.toList(),
    });
    await _prefs.setString(_kCipherState, payload);
  }

  Future<void> clearCipherRoundState() async {
    await _prefs.remove(_kCipherState);
  }

  // ---- Mini-game 2: Mansion 3x3 Art Puzzle ----
  int get puzzlePieces => _prefs.getInt(_kPuzzlePieces) ?? 3;

  Future<int> addPuzzlePieces(int delta) async {
    final next = (puzzlePieces + delta).clamp(0, 9);
    await _prefs.setInt(_kPuzzlePieces, next);
    return next;
  }

  bool get isPuzzleCompleted => _prefs.getBool(_kPuzzleCompleted) ?? false;

  Future<void> markPuzzleCompleted() async {
    await _prefs.setBool(_kPuzzleCompleted, true);
  }

  // ---- Mini-game 3: Proverb Rush ----
  int get proverbBestScore => _prefs.getInt(_kProverbBest) ?? 0;

  Future<void> updateProverbBestScore(int score) async {
    if (score > proverbBestScore) {
      await _prefs.setInt(_kProverbBest, score);
    }
  }

  // ---- Mini-game 4: Word Search ----
  int get wordSearchSolvedCount => _prefs.getInt(_kWordSearchSolved) ?? 0;

  Future<int> incrementWordSearchSolved() async {
    final next = wordSearchSolvedCount + 1;
    await _prefs.setInt(_kWordSearchSolved, next);
    return next;
  }

  // ---- Core Progression ----
  int get highestUnlockedLevel => _prefs.getInt(_kHighestUnlocked) ?? 1;

  Future<void> unlockUpTo(int levelId) async {
    if (levelId > highestUnlockedLevel) {
      await _prefs.setInt(_kHighestUnlocked, levelId);
    }
  }

  int get bonusWordCount => _prefs.getInt(_kBonusCount) ?? 0;

  Future<int> incrementBonusWords() async {
    final next = bonusWordCount + 1;
    await _prefs.setInt(_kBonusCount, next);
    final chestNext = extraWordsChestCount + 1;
    await _prefs.setInt(_kExtraChestCount, chestNext);
    return next;
  }

  // ---- Extra Words Treasure Chest (10 -> 20 -> 30 -> 40... words) ----
  int get extraWordsChestCount => _prefs.getInt(_kExtraChestCount) ?? 0;

  int get extraWordsChestTier => _prefs.getInt(_kExtraChestTier) ?? 0;

  /// Target starts at 10 and increases by +10 after each claimed chest.
  int get extraWordsChestTarget => (extraWordsChestTier + 1) * 10;

  /// Reward starts at 25 coins and increases by +15 coins every tier.
  int get extraWordsChestReward => 25 + (extraWordsChestTier * 15);

  bool get canClaimExtraWordsChest =>
      extraWordsChestCount >= extraWordsChestTarget;

  Future<int> claimExtraWordsChest() async {
    if (!canClaimExtraWordsChest) return 0;
    final reward = extraWordsChestReward;
    await addCoins(reward);
    await _prefs.setInt(_kExtraChestCount, 0);
    await _prefs.setInt(_kExtraChestTier, extraWordsChestTier + 1);
    return reward;
  }

  bool canClaimDailyReward() {
    return hasAnyDailySpin;
  }

  Future<bool> claimDailyReward() async {
    if (!hasFreeDailySpin) return false;
    await consumeFreeDailySpin();
    await addCoins(dailyRewardCoins);
    return true;
  }

  // ---- Daily Spin Wheel (1 Free + up to 2 Rewarded Ad Spins / day) ----
  bool get hasFreeDailySpin {
    final last = _prefs.getString(_kWheelFreeDate);
    return last != _todayKey();
  }

  int get adSpinsUsedToday {
    final last = _prefs.getString(_kWheelAdDate);
    if (last != _todayKey()) return 0;
    return (_prefs.getInt(_kWheelAdCount) ?? 0).clamp(0, maxAdSpinsPerDay);
  }

  int get remainingAdSpinsToday =>
      (maxAdSpinsPerDay - adSpinsUsedToday).clamp(0, maxAdSpinsPerDay);

  bool get hasAnyDailySpin => hasFreeDailySpin || remainingAdSpinsToday > 0;

  Future<void> consumeFreeDailySpin() async {
    await _prefs.setString(_kWheelFreeDate, _todayKey());
    await _prefs.setString(_kLastDailyClaim, _todayKey());
  }

  Future<bool> consumeAdDailySpin() async {
    if (remainingAdSpinsToday <= 0) return false;
    final today = _todayKey();
    final nextCount = adSpinsUsedToday + 1;
    await _prefs.setString(_kWheelAdDate, today);
    await _prefs.setInt(_kWheelAdCount, nextCount);
    return true;
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  Map<String, dynamic> loadLevelProgress(int levelId) {
    final raw = _prefs.getString('$_kLevelStatePrefix$levelId');
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<void> saveLevelProgress({
    required int levelId,
    required Set<String> foundWords,
    required Set<String> foundBonusWords,
    required Set<String> revealedCells,
  }) async {
    final payload = jsonEncode({
      'foundWords': foundWords.toList(),
      'foundBonusWords': foundBonusWords.toList(),
      'revealedCells': revealedCells.toList(),
    });
    await _prefs.setString('$_kLevelStatePrefix$levelId', payload);
  }

  Future<void> clearLevelProgress(int levelId) async {
    await _prefs.remove('$_kLevelStatePrefix$levelId');
  }

  // ---- Generic Mid-Game State Persistence for Mansion Mini-Games ----
  static const _kMiniGameStatePrefix = 'kd_mg_state_';
  static const _kMiniGameClaimedPrefix = 'kd_mg_claimed_';

  Set<int> claimedMiniGameStages(String gameId) {
    final list =
        _prefs.getStringList('$_kMiniGameClaimedPrefix$gameId') ?? const [];
    return list.map((e) => int.tryParse(e)).whereType<int>().toSet();
  }

  bool isMiniGameStageClaimed(String gameId, int stageIndex) =>
      claimedMiniGameStages(gameId).contains(stageIndex);

  /// Awards coins/keys only on the first completion of [stageIndex] (0-based).
  /// Returns true if the reward was granted now, false if already claimed.
  Future<bool> claimMiniGameStageReward(
    String gameId,
    int stageIndex, {
    required int coins,
    required int keys,
  }) async {
    if (isMiniGameStageClaimed(gameId, stageIndex)) return false;
    final set = claimedMiniGameStages(gameId)..add(stageIndex);
    await _prefs.setStringList(
      '$_kMiniGameClaimedPrefix$gameId',
      set.map((e) => e.toString()).toList(),
    );
    if (coins > 0) await addCoins(coins);
    if (keys > 0) await addKeys(keys);
    return true;
  }

  int miniGameSolvedCount(String gameId) {
    switch (gameId) {
      case 'word_search':
        return wordSearchSolvedCount;
      case 'connections':
        return connectionsSolvedCount;
      case 'spelling_bee':
        return spellingBeeSolvedCount;
      default:
        return 0;
    }
  }

  Map<String, dynamic> loadMiniGameState(String gameId) {
    final raw = _prefs.getString('$_kMiniGameStatePrefix$gameId');
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<void> saveMiniGameState(
    String gameId,
    Map<String, dynamic> state,
  ) async {
    await _prefs.setString('$_kMiniGameStatePrefix$gameId', jsonEncode(state));
  }

  Future<void> clearMiniGameState(String gameId) async {
    await _prefs.remove('$_kMiniGameStatePrefix$gameId');
  }
}
