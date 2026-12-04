import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/cart_domain.dart';

class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'cart.lines.v1';

  @override
  Future<Map<String, int>> load() async {
    final raw = _prefs.getString(_key);
    if (raw == null) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  @override
  Future<void> save(Map<String, int> lines) => _prefs.setString(_key, jsonEncode(lines));
}
