import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/remote/supabase_service.dart';
import 'providers.dart';

/// The landmarks the signed-in user has added to Favorites (newest first).
///
/// * One shared list for the whole app, so the heart on Home, on the Landmarks page and the
///   Favorites section of the Account page always agree, and it survives navigation.
/// * Saved on the device per account (key includes the user id), so it also survives a restart
///   and each account keeps its own list.
/// * Guests cannot add favorites: the UI shows the "Log in to unlock" prompt instead, and
///   [toggle] ignores guests as a second safety net.
///
/// TODO(backend): also upsert/delete a row in a Supabase `favorites` table so the list follows
/// the user to other devices. Only [toggle] and [build] need to change.
class FavoritesController extends Notifier<List<String>> {
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  String get _key => 'favorites_v1:${SupabaseService.currentUser?.id ?? 'device'}';

  @override
  List<String> build() {
    // Reload whenever someone signs in or out, so accounts never see each other's favorites.
    ref.watch(sessionProvider.select((s) => s.isSignedIn));
    return _prefs.getStringList(_key) ?? const [];
  }

  bool isFavorite(String id) => state.contains(id);

  /// Adds the landmark, or removes it when it is already a favorite.
  Future<void> toggle(String id) async {
    if (ref.read(sessionProvider).isGuest) return;
    final next = state.contains(id)
        ? [
            for (final x in state)
              if (x != id) x,
          ]
        : [id, ...state];
    state = next; // update the UI first, then save
    await _prefs.setStringList(_key, next);
  }
}

final favoritesProvider = NotifierProvider<FavoritesController, List<String>>(
  FavoritesController.new,
);