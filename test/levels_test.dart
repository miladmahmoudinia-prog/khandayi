import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:khandayi/models/game_models.dart';

void main() {
  test('levels.json contains 5 chapters and 100 valid Persian levels', () {
    final file = File('assets/data/levels.json');
    expect(file.existsSync(), isTrue);

    final map = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final chapters = (map['chapters'] as List)
        .map((e) => Chapter.fromJson(e as Map<String, dynamic>))
        .toList();
    final levels = (map['levels'] as List)
        .map((e) => GameLevel.fromJson(e as Map<String, dynamic>))
        .toList();

    expect(chapters.length, 5);
    expect(levels.length, 100);

    for (final lvl in levels) {
      expect(lvl.letters.length, greaterThanOrEqualTo(3));
      expect(lvl.words.isNotEmpty, isTrue);
    }
  });
}
