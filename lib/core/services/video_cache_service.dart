import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class VideoCacheService {
  static final VideoCacheService _instance = VideoCacheService._internal();
  factory VideoCacheService() => _instance;
  VideoCacheService._internal();

  final Dio _dio = Dio();

  // In-memory map: url -> local file path
  final Map<String, String> _memoryCache = {};

  // Generate a safe filename from URL
  String _getCacheKey(String url) {
    final bytes = utf8.encode(url);
    final digest = md5.convert(bytes);
    return '$digest.mp4';
  }

  Future<Directory> _getCacheDir() async {
    final appDir = await getTemporaryDirectory();
    final cacheDir = Directory('${appDir.path}/video_cache');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return cacheDir;
  }

  // Returns local file path (cached or freshly downloaded)
  Future<String> getCachedVideoPath(String url) async {
    // 1. Check memory cache
    if (_memoryCache.containsKey(url)) {
      return _memoryCache[url]!;
    }

    final cacheDir = await _getCacheDir();
    final cacheKey = _getCacheKey(url);
    final filePath = '${cacheDir.path}/$cacheKey';
    final file = File(filePath);

    // 2. Check disk cache
    if (await file.exists()) {
      _memoryCache[url] = filePath;
      return filePath;
    }

    // 3. Download and cache
    await _dio.download(url, filePath);
    _memoryCache[url] = filePath;
    return filePath;
  }

  // Preload multiple videos in background
  Future<void> preloadVideos(List<String> urls) async {
    for (final url in urls) {
      getCachedVideoPath(url).catchError((_) {});
      // fire-and-forget, don't block
    }
  }

  // Clear old cache files (call on app start if needed)
  Future<void> clearCache() async {
    final cacheDir = await _getCacheDir();
    if (await cacheDir.exists()) {
      await cacheDir.delete(recursive: true);
    }
    _memoryCache.clear();
  }
}