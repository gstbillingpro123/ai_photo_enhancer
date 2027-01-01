import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class RemoteVideoItem {
  final String title;
  final String badge;
  final String subtitle;
  final String veoPrompt;
  final String videoUrl;
  final String posterUrl;

  const RemoteVideoItem({
    required this.title,
    required this.badge,
    required this.subtitle,
    required this.veoPrompt,
    required this.videoUrl,
    required this.posterUrl,
  });

  factory RemoteVideoItem.fromJson(Map<String, dynamic> j) {
    return RemoteVideoItem(
      title: (j['title'] ?? 'AI Motion') as String,
      badge: (j['badge'] ?? 'NEW') as String,
      subtitle: (j['subtitle'] ?? 'Bring your portrait to life in 4K.') as String,
      veoPrompt: (j['veoPrompt'] ?? 'Cinematic 4k realistic portrait video.') as String,
      videoUrl: (j['videoUrl'] ?? '') as String,
      posterUrl: (j['posterUrl'] ?? '') as String,
    );
  }
}

class RemoteCatalogService {
  static const String _catalogUrl =
      'https://githubusercontent.com';
  static const String _cacheKey = 'cached_remote_catalog_v1';

  static String? heroImageUrl;
  static List<RemoteVideoItem> liveVideos = [];

  static Future<void> syncCatalog() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey);
    if (cached != null && cached.isNotEmpty) {
      _parseAndApply(cached);
    }

    try {
      final res = await http
          .get(Uri.parse('$_catalogUrl?t=${DateTime.now().millisecondsSinceEpoch}'))
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200 && res.body.isNotEmpty) {
        await prefs.setString(_cacheKey, res.body);
        _parseAndApply(res.body);
      }
    } catch (e) {
      debugPrint('Remote catalog offline fallback: $e');
    }
  }

  static void _parseAndApply(String rawJson) {
    try {
      final data = jsonDecode(rawJson) as Map<String, dynamic>;
      final h = data['hero_image'] as String?;
      if (h != null && h.isNotEmpty) {
        heroImageUrl = h;
      }
      final list = data['videos'] as List<dynamic>?;
      if (list != null && list.isNotEmpty) {
        liveVideos = list
            .map((e) => RemoteVideoItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
  }
}
