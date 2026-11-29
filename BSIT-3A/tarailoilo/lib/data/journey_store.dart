import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'iloilo_places.dart';

class JourneyPlace {
  const JourneyPlace({
    required this.slug,
    required this.name,
    required this.category,
    required this.at,
    required this.position,
  });

  final String slug;
  final String name;
  final PlaceCategory category;
  final DateTime at;
  final LatLng position;

  Map<String, dynamic> toJson() => {
    'slug': slug,
    'name': name,
    'cat': category.name,
    'at': at.toIso8601String(),
    'lat': position.latitude,
    'lng': position.longitude,
  };

  factory JourneyPlace.fromJson(Map<String, dynamic> j) => JourneyPlace(
    slug: j['slug'] as String,
    name: j['name'] as String,
    category: PlaceCategory.values.firstWhere(
      (c) => c.name == j['cat'],
      orElse: () => PlaceCategory.other,
    ),
    at: DateTime.parse(j['at'] as String),
    position: LatLng(
      (j['lat'] as num).toDouble(),
      (j['lng'] as num).toDouble(),
    ),
  );
}

class Journey {
  Journey({
    required this.id,
    required this.startedAt,
    this.endedAt,
    DateTime? touched,
    List<LatLng>? points,
    List<JourneyPlace>? places,
  }) : touched = touched ?? startedAt,
       points = points ?? <LatLng>[],
       places = places ?? <JourneyPlace>[];

  static const _distance = Distance();

  final String id;
  final DateTime startedAt;
  DateTime? endedAt;

  DateTime touched;
  final List<LatLng> points;
  final List<JourneyPlace> places;

  /// Hides empty journeys (opened the map but never moved).
  bool get isMeaningful => points.length >= 2 || places.isNotEmpty;

  double get distanceMeters {
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      total += _distance.as(LengthUnit.Meter, points[i - 1], points[i]);
    }
    return total;
  }

  Duration get duration => (endedAt ?? touched).difference(startedAt);

  static double _r(double v) => double.parse(v.toStringAsFixed(5));

  Map<String, dynamic> toJson({int maxPoints = 4000}) {
    // Very long trips are thinned out so the saved data stays small.
    final step = points.length > maxPoints
        ? (points.length / maxPoints).ceil()
        : 1;
    final flat = <double>[];
    for (var i = 0; i < points.length; i += step) {
      flat
        ..add(_r(points[i].latitude))
        ..add(_r(points[i].longitude));
    }
    if (points.isNotEmpty && (points.length - 1) % step != 0) {
      flat
        ..add(_r(points.last.latitude))
        ..add(_r(points.last.longitude));
    }
    return {
      'id': id,
      'start': startedAt.toIso8601String(),
      'end': endedAt?.toIso8601String(),
      'touched': touched.toIso8601String(),
      'pts': flat,
      'places': [for (final p in places) p.toJson()],
    };
  }

  factory Journey.fromJson(Map<String, dynamic> j) {
    final start = DateTime.parse(j['start'] as String);
    final touched = DateTime.tryParse((j['touched'] as String?) ?? '') ?? start;
    final flat = (j['pts'] as List? ?? const [])
        .map((e) => (e as num).toDouble())
        .toList();
    return Journey(
      id: j['id'] as String,
      startedAt: start,
      endedAt: DateTime.tryParse((j['end'] as String?) ?? '') ?? touched,
      touched: touched,
      points: [
        for (var i = 0; i + 1 < flat.length; i += 2)
          LatLng(flat[i], flat[i + 1]),
      ],
      places: [
        for (final p in (j['places'] as List? ?? const []))
          JourneyPlace.fromJson(p as Map<String, dynamic>),
      ],
    );
  }
}

class JourneyStore extends ChangeNotifier {
  JourneyStore._();
  static final JourneyStore instance = JourneyStore._();

  static const _key = 'journeys_v1';
  static const _maxJourneys = 30;

  final List<Journey> _items = []; // oldest first
  bool _loaded = false;

  /// Newest first, without empty journeys.
  List<Journey> get journeys => [
    for (final j in _items.reversed)
      if (j.isMeaningful) j,
  ];

  Journey? byId(String id) {
    for (final j in _items) {
      if (j.id == id) return j;
    }
    return null;
  }

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        final saved = (jsonDecode(raw) as List)
            .map((e) => Journey.fromJson(e as Map<String, dynamic>))
            .toList();
        final have = _items.map((j) => j.id).toSet();
        _items.insertAll(0, saved.where((j) => !have.contains(j.id)));
      }
    } catch (_) {
      // unreadable saved data: start fresh
    }
    notifyListeners();
  }

  void upsert(Journey j, {bool persist = false}) {
    j.touched = DateTime.now();
    final i = _items.indexWhere((x) => x.id == j.id);
    if (i == -1) {
      _items.add(j);
    } else {
      _items[i] = j;
    }
    notifyListeners();
    if (persist) _persist();
  }

  Future<void> remove(String id) async {
    _items.removeWhere((j) => j.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keep = _items.where((j) => j.isMeaningful).toList();
      final trimmed = keep.length > _maxJourneys
          ? keep.sublist(keep.length - _maxJourneys)
          : keep;
      await prefs.setString(
        _key,
        jsonEncode([for (final j in trimmed) j.toJson()]),
      );
    } catch (_) {}
  }
}
