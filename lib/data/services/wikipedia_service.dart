import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../models/wiki_data.dart';

/// Service untuk mengambil data dari Wikipedia REST API.
/// Mendukung cache in-memory agar tidak fetch ulang kata yang sama.
class WikipediaService {
  final Map<String, WikiData> _cache = {};

  /// Ambil summary + gambar dari Wikipedia.
  /// Coba ID Wikipedia dulu, fallback ke EN jika tidak ditemukan.
  Future<WikiData> fetchSummary(String word) async {
    // Cek cache dulu
    final cacheKey = word.toLowerCase().trim();
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }

    // Coba Wikipedia Indonesia
    WikiData? result = await _tryFetch(
      '${AppConstants.wikiIdBaseUrl}/${Uri.encodeComponent(word)}',
    );

    // Fallback ke Wikipedia English
    if (result == null || !result.hasDescription) {
      result = await _tryFetch(
        '${AppConstants.wikiEnBaseUrl}/${Uri.encodeComponent(word)}',
      );
    }

    // Fallback jika semua gagal
    result ??= WikiData(
      title: word,
      description: null,
      imageUrl: null,
    );

    _cache[cacheKey] = result;
    return result;
  }

  Future<WikiData?> _tryFetch(String url) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent': 'DuaTopengApp/1.0 (party-game-app)',
          'Accept': 'application/json',
        },
      ).timeout(AppConstants.httpTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        final title = data['title'] as String? ?? '';
        final extract = data['extract'] as String?;
        final description = data['description'] as String?;

        // Ambil thumbnail
        String? imageUrl;
        if (data['thumbnail'] != null) {
          imageUrl = data['thumbnail']['source'] as String?;
        } else if (data['originalimage'] != null) {
          imageUrl = data['originalimage']['source'] as String?;
        }

        // Gunakan extract jika ada, atau description
        final descText = extract ?? description;

        return WikiData(
          title: title,
          description: descText,
          imageUrl: imageUrl,
        );
      }
    } catch (_) {
      // Timeout atau error jaringan → return null
    }
    return null;
  }

  /// Bersihkan cache.
  void clearCache() => _cache.clear();
}
