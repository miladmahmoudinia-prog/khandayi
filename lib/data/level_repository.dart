import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/game_models.dart';

class LevelRepository {
  static GameDataBundle? _cache;

  static Future<GameDataBundle> load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/data/levels.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final chapters = (map['chapters'] as List)
        .map((e) => Chapter.fromJson(e as Map<String, dynamic>))
        .toList();
    final levels = (map['levels'] as List)
        .map((e) => GameLevel.fromJson(e as Map<String, dynamic>))
        .toList();
    _cache = GameDataBundle(chapters: chapters, levels: levels);
    return _cache!;
  }
}
