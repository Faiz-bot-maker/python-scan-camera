import 'dart:convert';
import 'package:scan_camera/models/album.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AlbumRepository {
  AlbumRepository._();
  static final instance = AlbumRepository._();

  static const _prefsKey = 'albums_storage';
  final List<Album> _albums = [];
  SharedPreferences? _prefs;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_prefsKey);

    if (raw != null && raw.trim().isNotEmpty) {
      try {
        final data = jsonDecode(raw) as List<dynamic>;
        _albums
          ..clear()
          ..addAll(
            data.map(
              (dynamic item) =>
                  Album.fromMap(Map<String, dynamic>.from(item as Map)),
            ),
          );
      } catch (_) {
        _albums.clear();
        await _prefs!.remove(_prefsKey);
      }
    }

    _initialized = true;
  }

  Future<void> add(Album album) async {
    await _ensureInitialized();
    _albums.add(album);
    await _saveToDisk();
  }

  List<Album> all() => List.unmodifiable(_albums);

  Future<void> clear() async {
    await _ensureInitialized();
    _albums.clear();
    await _prefs!.remove(_prefsKey);
  }

  Future<void> remove(Album album) async {
    await _ensureInitialized();
    _albums.removeWhere((a) => a.createdAt == album.createdAt);
    await _saveToDisk();
  }

  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await init();
    }
  }

  Future<void> _saveToDisk() async {
    final payload = _albums.map((album) => album.toMap()).toList();
    await _prefs!.setString(_prefsKey, jsonEncode(payload));
  }
}
