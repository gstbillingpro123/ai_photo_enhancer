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

  Map<String, dynamic> toJson() => {
        'title': title,
        'badge': badge,
        'subtitle': subtitle,
        'veoPrompt': veoPrompt,
        'videoUrl': videoUrl,
        'posterUrl': posterUrl,
      };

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
  static const String _owner = 'gstbillingpro123';
  static const String _repo = 'ai_photo_enhancer';
  static const String _cacheVideosKey = 'auto_synced_videos_v3';
  static const String _cacheImagesKey = 'auto_synced_images_v3';
  static const String _cacheConfigKey = 'auto_synced_config_v3';

  static List<RemoteVideoItem> liveVideos = [];
  static List<String> liveImageUrls = [];

  // Remote configurable settings (Change anytime in GitHub app_config.json without rebuild!)
  static bool requireAdForFreeUsers = true;
  static int adDurationSeconds = 5;
  static int remoteDailyFreeLimit = 5;
  static String remoteWeeklyPrice = '₹99';
  static String remoteYearlyPrice = '₹999';
  static String remotePromoText = 'Upgrade to Pro • Remove Watermark & Ads Forever';

  static Future<void> syncCatalog() async {
    final prefs = await SharedPreferences.getInstance();

    final cachedCfg = prefs.getString(_cacheConfigKey);
    if (cachedCfg != null && cachedCfg.isNotEmpty) {
      _applyConfig(cachedCfg);
    }

    final cachedV = prefs.getString(_cacheVideosKey);
    if (cachedV != null && cachedV.isNotEmpty) {
      try {
        final decoded = jsonDecode(cachedV) as List<dynamic>;
        liveVideos = decoded
            .map((e) => RemoteVideoItem.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    final cachedI = prefs.getString(_cacheImagesKey);
    if (cachedI != null && cachedI.isNotEmpty) {
      try {
        liveImageUrls = List<String>.from(jsonDecode(cachedI) as List<dynamic>);
      } catch (_) {}
    }

    try {
      const apiBase = 'https://github.com';
      const rawBase = 'https://githubusercontent.com';
      final ts = DateTime.now().millisecondsSinceEpoch;

      final vidUri = Uri.parse('$apiBase/repos/$_owner/$_repo/contents/assets/videos');
      final imgUri = Uri.parse('$apiBase/repos/$_owner/$_repo/contents/assets/images');
      final cfgUri = Uri.parse('$rawBase/$_owner/$_repo/main/app_config.json?t=$ts');

      final responses = await Future.wait([
        http.get(vidUri, headers: {'Accept': 'application/vnd.github.v3+json'}).timeout(const Duration(seconds: 7)),
        http.get(imgUri, headers: {'Accept': 'application/vnd.github.v3+json'}).timeout(const Duration(seconds: 7)),
        http.get(cfgUri).timeout(const Duration(seconds: 7)),
      ]);

      if (responses[2].statusCode == 200 && responses[2].body.isNotEmpty) {
        await prefs.setString(_cacheConfigKey, responses[2].body);
        _applyConfig(responses[2].body);
      }

      final Map<String, String> imageByBaseName = {};
      final List<String> allImages = [];

      if (responses[1].statusCode == 200) {
        final imgList = jsonDecode(responses[1].body) as List<dynamic>;
        for (final item in imgList) {
          final name = (item['name'] ?? '') as String;
          final dlUrl = (item['download_url'] ?? '') as String;
          if (dlUrl.isNotEmpty &&
              (name.toLowerCase().endsWith('.jpg') ||
                  name.toLowerCase().endsWith('.jpeg') ||
                  name.toLowerCase().endsWith('.png') ||
                  name.toLowerCase().endsWith('.webp'))) {
            allImages.add(dlUrl);
            final base = name.split('.').first.toLowerCase();
            imageByBaseName[base] = dlUrl;
          }
        }
        if (allImages.isNotEmpty) {
          liveImageUrls = allImages;
          await prefs.setString(_cacheImagesKey, jsonEncode(allImages));
        }
      }

      if (responses[0].statusCode == 200) {
        final vidList = jsonDecode(responses[0].body) as List<dynamic>;
        final List<RemoteVideoItem> parsedVideos = [];
        int idx = 0;

        for (final item in vidList) {
          final name = (item['name'] ?? '') as String;
          final dlUrl = (item['download_url'] ?? '') as String;
          if (dlUrl.isNotEmpty && name.toLowerCase().endsWith('.mp4')) {
            idx++;
            final rawBase = name.substring(0, name.length - 4);
            final cleanTitle = _formatPrettyTitle(rawBase, idx);
            final matchedPoster = imageByBaseName[rawBase.toLowerCase()] ??
                imageByBaseName['p$idx'] ??
                (allImages.isNotEmpty ? allImages[(idx - 1) % allImages.length] : '');

            parsedVideos.add(
              RemoteVideoItem(
                title: '$cleanTitle ✨',
                badge: idx <= 3 ? 'HOT' : 'NEW',
                subtitle: 'Upload your portrait to generate $cleanTitle in 4K AI motion.',
                veoPrompt:
                    'Cinematic 4k realistic video of the person smiling warmly with $cleanTitle motion style, smooth camera movement, natural hair and facial expression, studio lighting.',
                videoUrl: dlUrl,
                posterUrl: matchedPoster,
              ),
            );
          }
        }

        if (parsedVideos.isNotEmpty) {
          liveVideos = parsedVideos;
          await prefs.setString(
            _cacheVideosKey,
            jsonEncode(parsedVideos.map((e) => e.toJson()).toList()),
          );
        }
      }
    } catch (e) {
      debugPrint('Remote config sync offline fallback: $e');
    }
  }

  static void _applyConfig(String rawJson) {
    try {
      final map = jsonDecode(rawJson) as Map<String, dynamic>;
      requireAdForFreeUsers = (map['require_ad_for_free_users'] ?? true) as bool;
      adDurationSeconds = (map['ad_duration_seconds'] ?? 5) as int;
      remoteDailyFreeLimit = (map['daily_free_limit'] ?? 5) as int;
      remoteWeeklyPrice = (map['weekly_price_display'] ?? '₹99') as String;
      remoteYearlyPrice = (map['yearly_price_display'] ?? '₹999') as String;
      remotePromoText = (map['promo_banner_text'] ?? remotePromoText) as String;
    } catch (_) {}
  }

  static String _formatPrettyTitle(String raw, int index) {
    final lower = raw.toLowerCase();
    if (lower == 'v1') return 'Rose Moment 🌷';
    if (lower == 'v2') return 'Spark Kiss';
    if (lower == 'v3') return 'Say Hi 👋';
    if (lower == 'v4') return 'Vivaah Royal 👰';
    if (lower == 'v5') return 'Wild Ski 🏂';
    if (lower == 'v6') return 'Fairy Glow 🧚';
    if (lower == 'v7') return 'VIP Walk 😎';
    if (lower == 'v8') return 'Sakura Breeze 🌸';

    final spaced = raw.replaceAll('_', ' ').replaceAll('-', ' ').trim();
    if (spaced.isEmpty) return 'AI Motion #$index';
    return spaced
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }
}
