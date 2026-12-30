import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

export 'design.dart';
export 'services.dart';

typedef Json = Map<String, dynamic>;

String durationLabel(int seconds) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${seconds >= 3600 ? '${seconds ~/ 3600}:' : ''}${two(seconds ~/ 60 % 60)}:${two(seconds % 60)}';
}

String dateKey(DateTime day) => day.toIso8601String().substring(0, 10);
DateTime localDay(DateTime d, [int delta = 0]) =>
    DateTime(d.year, d.month, d.day + delta);
int streak(Iterable<String> wins, DateTime now) {
  final days = wins.toSet();
  var today = localDay(now);
  if (!days.contains(dateKey(today))) today = localDay(today, -1);
  int result = 0;
  while (days.contains(dateKey(today))) {
    result++;
    today = localDay(today, -1);
  }
  return result;
}

class Results {
  final List<Json> games;
  Results([Iterable<dynamic> rows = const []])
    : games = rows.cast<Json>().toList();
  bool done(String day) => games.any((r) => r['day'] == day);
  Iterable<String> get days => games.map((r) => r['day']).whereType<String>();
  int? best(int level) {
    int? best;
    for (final r in games) {
      if (r['level'] == level && (best == null || r['time'] < best)) {
        best = r['time'];
      }
    }
    return best;
  }
}

class Preferences {
  final Json data;
  Preferences([Json? saved])
    : data = {
        'dark': false,
        'check': true,
        'sound': false,
        'haptic': true,
        'focus': true,
        'en': false,
        ...?saved,
      };
  bool operator [](String key) => data[key] == true;
  void feedback({bool error = false}) {
    if (this['haptic']) {
      if (error) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    }
    if (this['sound']) SystemSound.play(SystemSoundType.click);
  }
}

// Serialize writes, replacing the file only after a full flush on the same volume.
class LocalSave {
  LocalSave(this.file);
  final File file;
  static Future<LocalSave> open(String name) async => LocalSave(
    File('${(await getApplicationSupportDirectory()).path}/$name.json'),
  );
  Future<void> _tail = Future.value();
  Future<void> get flushed => _tail;
  Future<Json?> read() async {
    if (!await file.exists()) return null;
    return jsonDecode(await file.readAsString()) as Json;
  }

  Future<void> write(Json snapshot) {
    final content = jsonEncode(snapshot);
    final operation = _tail.then((_) async {
      final temp = File('${file.path}.tmp');
      await temp.writeAsString(content, flush: true);
      await temp.rename(file.path);
    });
    _tail = operation.catchError((Object e) {
      debugPrint('Save failed: ${e.runtimeType}');
    });
    return operation;
  }
}
