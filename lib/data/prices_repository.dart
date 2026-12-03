import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/price_entry.dart';

class PricesException implements Exception {
  PricesException(this.message);
  final String message;

  @override
  String toString() => message;
}

class PricesRepository {
  PricesRepository({required this.prefs, http.Client? client})
    : _client = client ?? http.Client();

  static const String endpoint =
      'https://goldmandu.chandanshakya.com.np/data/prices.json';
  static const String cacheKey = 'prices_cache_v1';
  static const String cacheAtKey = 'prices_cache_at_v1';

  /// Roughly two years of rates keeps the cache small; the live feed returns
  /// all 3000+ trading days.
  static const int maxCachedEntries = 730;

  final SharedPreferences prefs;
  final http.Client _client;

  Future<List<PriceEntry>> fetchLive() async {
    final response = await _client
        .get(Uri.parse(endpoint), headers: {'accept': 'application/json'})
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != 200) {
      throw PricesException(
        'GoldMandu returned HTTP ${response.statusCode}.',
      );
    }

    final entries = _parseEntries(response.body);
    await _writeCache(entries);
    return entries;
  }

  List<PriceEntry>? readCached() {
    final raw = prefs.getString(cacheKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      final entries = decoded
          .whereType<Map<String, dynamic>>()
          .map(PriceEntry.fromJson)
          .where((entry) => entry.isValid)
          .toList();
      return entries.isEmpty ? null : entries;
    } on FormatException {
      return null;
    }
  }

  DateTime? get cachedAt {
    final epochMs = prefs.getInt(cacheAtKey);
    return epochMs == null ? null : DateTime.fromMillisecondsSinceEpoch(epochMs);
  }

  List<PriceEntry> _parseEntries(String body) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      throw PricesException('GoldMandu sent malformed price data.');
    }

    if (decoded is! List) {
      throw PricesException('GoldMandu sent unexpected price data.');
    }

    final entries = decoded
        .whereType<Map<String, dynamic>>()
        .map(PriceEntry.fromJson)
        .where((entry) => entry.isValid)
        .toList();

    if (entries.isEmpty) {
      throw PricesException('GoldMandu has no usable price entries.');
    }
    return entries;
  }

  Future<void> _writeCache(List<PriceEntry> entries) async {
    final start = entries.length > maxCachedEntries
        ? entries.length - maxCachedEntries
        : 0;
    final tail = entries.sublist(start);
    await prefs.setString(
      cacheKey,
      jsonEncode(tail.map((entry) => entry.toJson()).toList()),
    );
    await prefs.setInt(cacheAtKey, DateTime.now().millisecondsSinceEpoch);
  }
}
