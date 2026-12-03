import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/watchlist_model.dart';

class WatchlistRepositoryImpl {
  final SharedPreferences _preferences;

  static const String _storageKey = 'trading_watchlists';

  WatchlistRepositoryImpl(this._preferences);

  Future<List<WatchlistModel>> getWatchlists() async {
    final jsonString = _preferences.getString(_storageKey);

    if (jsonString == null) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(jsonString);

      return decoded
          .map(
            (item) => WatchlistModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveWatchlists(List<WatchlistModel> watchlists) async {
    final encoded = jsonEncode(
      watchlists.map((item) => item.toJson()).toList(),
    );

    final success = await _preferences.setString(_storageKey, encoded);

    if (!success) {
      throw Exception('Unable to save watchlists');
    }
  }
}
