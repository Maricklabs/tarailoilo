import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'contentful_config.dart';
import 'iloilo_places.dart';

class PlacesRepository extends ChangeNotifier {
  PlacesRepository._();
  static final PlacesRepository instance = PlacesRepository._();

  static const _cacheKey = 'places_cache_v1';
  static const _syncedKey = 'places_synced_at_v1';

  List<Place> _places = const [];
  List<Place> get places => _places;

  bool syncing = false;
  String? lastError;
  DateTime? lastSynced;

  bool _cacheLoaded = false;
  StreamSubscription<List<ConnectivityResult>>? _conn;
  Timer? _timer;

  Place? bySlug(String slug) {
    for (final p in _places) {
      if (p.slug == slug) return p;
    }
    return null;
  }

  /// Reads the saved copy from the device.
  Future<void> loadCached() async {
    if (_cacheLoaded) return;
    _cacheLoaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw != null) {
        _places = (jsonDecode(raw) as List)
            .map((e) => Place.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      final ts = prefs.getString(_syncedKey);
      if (ts != null) lastSynced = DateTime.tryParse(ts);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> refresh() async {
    if (syncing || !ContentfulConfig.isConfigured) return;
    syncing = true;
    lastError = null;
    notifyListeners();

    try {
      final url = Uri.https(
        'cdn.contentful.com',
        '/spaces/${ContentfulConfig.spaceId}/environments/${ContentfulConfig.environment}/entries',
        {
          'access_token': ContentfulConfig.accessToken,
          'content_type': ContentfulConfig.placeContentType,
          'include': '1',
          'limit': '1000',
        },
      );
      final res = await http.get(url).timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) {
        throw Exception('Contentful returned ${res.statusCode}');
      }
      final json = jsonDecode(res.body) as Map<String, dynamic>;

      final assets = <String, String>{};
      final includes = json['includes'] as Map<String, dynamic>?;
      for (final a in (includes?['Asset'] as List? ?? const [])) {
        final id = (a['sys'] as Map?)?['id'];
        final u = ((a['fields'] as Map?)?['file'] as Map?)?['url'];
        if (id is String && u is String) assets[id] = 'https:$u?w=900';
      }

      final seen = <String>{};
      final fresh = <Place>[];
      for (final item in (json['items'] as List? ?? const [])) {
        final p = Place.fromContentful(item as Map<String, dynamic>, assets);
        if (p != null && seen.add(p.slug)) fresh.add(p);
      }

      _places = fresh;
      lastSynced = DateTime.now();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _cacheKey,
        jsonEncode(fresh.map((p) => p.toJson()).toList()),
      );
      await prefs.setString(_syncedKey, lastSynced!.toIso8601String());

      unawaited(_prefetchImages(fresh));
    } catch (e) {
      lastError = e.toString();
      debugPrint('Places refresh failed: $e');
    } finally {
      syncing = false;
      notifyListeners();
    }
  }

  /// Saves each place's image on the device so detail sheets work offline.
  Future<void> _prefetchImages(List<Place> list) async {
    if (kIsWeb) return;
    final cache = DefaultCacheManager();
    for (final p in list) {
      final u = p.imageUrl;
      if (u == null) continue;
      try {
        await cache.getSingleFile(u);
      } catch (_) {}
    }
  }

  void startAutoRefresh() {
    _conn ??= Connectivity().onConnectivityChanged.listen((r) {
      if (!r.contains(ConnectivityResult.none)) refresh();
    });
    _timer ??= Timer.periodic(const Duration(minutes: 10), (_) => refresh());
  }

  void stopAutoRefresh() {
    _conn?.cancel();
    _conn = null;
    _timer?.cancel();
    _timer = null;
  }
}
