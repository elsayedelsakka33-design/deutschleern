import 'dart:math' as math;

/// Spaced-repetition state for one word (Leitner boxes).
class SrsItem {
  final int box;
  final DateTime due;

  SrsItem({this.box = 0, DateTime? due}) : due = due ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'box': box,
        'due': due.toIso8601String(),
      };

  factory SrsItem.fromJson(Map<String, dynamic> j) => SrsItem(
        box: j['box'] as int,
        due: DateTime.parse(j['due'] as String),
      );
}

class Srs {
  /// Days until a word comes back, per box.
  static const _intervalsDays = [0, 1, 3, 7, 14, 30];

  /// Knew it: move up one box. Did not know it: back to box 0.
  static SrsItem review(SrsItem item, bool knewIt) {
    final newBox = knewIt
        ? math.min(item.box + 1, _intervalsDays.length - 1)
        : 0;
    return SrsItem(
      box: newBox,
      due: DateTime.now().add(Duration(days: _intervalsDays[newBox])),
    );
  }

  static bool isDue(SrsItem item) => !item.due.isAfter(DateTime.now());
}
