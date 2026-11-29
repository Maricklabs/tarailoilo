import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../data/iloilo_places.dart';
import '../../../data/places_repository.dart';

class LandmarkDetailScreen extends StatefulWidget {
  const LandmarkDetailScreen({super.key, required this.landmarkId});

  final String landmarkId;

  @override
  State<LandmarkDetailScreen> createState() => _LandmarkDetailScreenState();
}

class _LandmarkDetailScreenState extends State<LandmarkDetailScreen> {
  final _repo = PlacesRepository.instance;
  late final Future<void> _load = _repo.loadCached().then((_) {
    if (_repo.bySlug(widget.landmarkId) == null) _repo.refresh();
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _load,
      builder: (context, _) => ListenableBuilder(
        listenable: _repo,
        builder: (context, _) {
          final place = _repo.bySlug(widget.landmarkId);
          return Scaffold(
            appBar: AppBar(title: Text(place?.name ?? 'Landmark')),
            body: place == null
                ? const Center(child: Text('Landmark not found.'))
                : _Body(place: place),
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.place});
  final Place place;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
      children: [
        if (place.imageUrl != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: CachedNetworkImage(
                imageUrl: place.imageUrl!,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => const ColoredBox(
                  color: Color(0xFFEEEEEE),
                  child: Center(
                    child: Icon(Icons.image_not_supported_outlined),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 14),
        Row(
          children: [
            Icon(Icons.location_on, color: place.category.color),
            const SizedBox(width: 6),
            Text(place.category.label),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          place.name,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        if (place.description.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(place.description, style: const TextStyle(height: 1.4)),
        ],
        if (place.history.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'History',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(place.history, style: const TextStyle(height: 1.4)),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () =>
                    context.go(AppRoutes.mapFocus(place.slug, route: true)),
                icon: const Icon(Icons.directions),
                label: const Text('Directions'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.go(AppRoutes.mapFocus(place.slug)),
                icon: const Icon(Icons.map_outlined),
                label: const Text('Show on map'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
