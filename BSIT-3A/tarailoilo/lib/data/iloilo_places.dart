import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

enum PlaceCategory { restaurant, museum, church, mall, other }

extension PlaceCategoryX on PlaceCategory {
  String get label => switch (this) {
    PlaceCategory.restaurant => 'Restaurants',
    PlaceCategory.museum => 'Museums',
    PlaceCategory.church => 'Churches',
    PlaceCategory.mall => 'Malls',
    PlaceCategory.other => 'Others',
  };

  Color get color => switch (this) {
    PlaceCategory.restaurant => const Color(0xFF9A4A12),
    PlaceCategory.museum => const Color(0xFFFFD500),
    PlaceCategory.church => const Color(0xFFE53935),
    PlaceCategory.mall => const Color(0xFF6EE02E),
    PlaceCategory.other => const Color(0xFF9E9E9E),
  };
}

PlaceCategory placeCategoryFromString(String? raw) {
  final v = (raw ?? '').toLowerCase().trim();
  if (v.startsWith('rest') || v.contains('food') || v.contains('cafe')) {
    return PlaceCategory.restaurant;
  }
  if (v.startsWith('museum')) return PlaceCategory.museum;
  if (v.startsWith('church')) return PlaceCategory.church;
  if (v.startsWith('mall')) return PlaceCategory.mall;
  return PlaceCategory.other;
}

class Place {
  const Place({
    required this.slug,
    required this.name,
    required this.category,
    required this.position,
    this.description = '',
    this.history = '',
    this.imageUrl,
  });

  final String slug;
  final String name;
  final PlaceCategory category;
  final LatLng position;
  final String description;
  final String history;
  final String? imageUrl;

  //So the past code still works
  String get id => slug;

  Map<String, dynamic> toJson() => {
    'slug': slug,
    'name': name,
    'category': category.name,
    'lat': position.latitude,
    'lng': position.longitude,
    'description': description,
    'history': history,
    'imageUrl': imageUrl,
  };
  factory Place.fromJson(Map<String, dynamic> j) => Place(
    slug: j['slug'] as String,
    name: j['name'] as String,
    category: PlaceCategory.values.firstWhere(
      (c) => c.name == j['category'],
      orElse: () => PlaceCategory.other,
    ),
    position: LatLng(
      (j['lat'] as num).toDouble(),
      (j['lng'] as num).toDouble(),
    ),
    description: (j['description'] as String?) ?? '',
    history: (j['history'] as String?) ?? '',
    imageUrl: j['imageUrl'] as String?,
  );

  static Place? fromContentful(
    Map<String, dynamic> item,
    Map<String, String> assetUrls,
  ) {
    final f = item['fields'];
    if (f is! Map<String, dynamic>) return null;

    final loc = f['location'];
    if (loc is! Map) return null;
    final lat = (loc['lat'] as num?)?.toDouble();
    final lng = (loc['lon'] as num?)?.toDouble();
    final name = f['name'] as String?;
    if (lat == null || lng == null || name == null || name.trim().isEmpty)
      return null;

    final sysId = (item['sys'] as Map?)?['id'] as String?;
    final slug = (f['slug'] as String?)?.trim();

    String? imageUrl;
    final img = f['image'];
    if (img is Map) {
      imageUrl = assetUrls[(img['sys'] as Map?)?['id']];
    }

    return Place(
      slug: (slug == null || slug.isEmpty) ? (sysId ?? name) : slug,
      name: name.trim(),
      category: placeCategoryFromString(f['category'] as String?),
      position: LatLng(lat, lng),
      description: _plain(f['description']).trim(),
      history: _plain(f['history']).trim(),
      imageUrl: imageUrl,
    );
  }
}

String _plain(dynamic v) {
  if (v is String) return v;
  if (v is! Map) return '';
  final type = v['nodeType'];
  if (type == 'text') return (v['value'] as String?) ?? '';
  final kids = ((v['content'] as List?) ?? const []).map(_plain);
  return switch (type) {
    'document' => kids.where((s) => s.trim().isNotEmpty).join('\n\n'),
    'unordered-list' || 'ordered-list' => kids.map((s) => '• $s').join('\n'),
    _ => kids.join(),
  };
}
