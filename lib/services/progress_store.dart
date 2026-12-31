import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'srs.dart';

/// Saves spaced-repetition progress on the phone.
class ProgressStore {
  static const _key = 'srs_items';

  static Future<Map<String, SrsItem>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return {};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map(
      (k, v) => MapEntry(k, SrsItem.fromJson(v as Map<String, dynamic>)),
    );
  }

  static Future<void> saveAll(Map<String, SrsItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = items.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString(_key, jsonEncode(encoded));
  }
}
