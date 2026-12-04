import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GameStorage {
  static const _kCoins = 'kd_coins';
  static const _kHighestUnlocked = 'kd_highest_unlocked';
  static const _kBonusCount = 'kd_bonus_count';
  static const _kLastDailyClaim = 'kd_last_daily_claim';
  static const _kLevelStatePrefix = 'kd_level_state_';

  static const int initialCoins = 120;
  static const int randomHintCost = 25;
  static const int targetHintCost = 40;
  static const int dailyRewardCoins = 40;

  final SharedPreferences _prefs;

  GameStorage(this._prefs);

  static Future<GameStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return GameStorage(prefs);
  }

  int get coins => _prefs.getInt(_kCoins) ?? initialCoins;

  Future<void> setCoins(int value) async {
    await _prefs.setInt(_kCoins, value < 0 ? 0 : value);
  }

  Future<int> addCoins(int delta) async {
    final next = (coins + delta).clamp(0, 999999);
    await setCoins(next);
    return next;
  }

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
    return next;
  }

  bool canClaimDailyReward() {
    final last = _prefs.getString(_kLastDailyClaim);
    if (last == null) return true;
    final today = _todayKey();
    return last != today;
  }

  Future<bool> claimDailyReward() async {
    if (!canClaimDailyReward()) return false;
    await _prefs.setString(_kLastDailyClaim, _todayKey());
    await addCoins(dailyRewardCoins);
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
}
