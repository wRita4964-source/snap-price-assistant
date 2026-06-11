import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class UnsplashService {
  static final UnsplashService _instance = UnsplashService._internal();
  factory UnsplashService() => _instance;
  
  UnsplashService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.unsplash.com',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Authorization': 'Client-ID ${dotenv.env['UNSPLASH_ACCESS_KEY']}',
        },
      ),
    );
  }

  late final Dio _dio;
  final _cache = <String, String>{};

  static const _queryMap = {
    '无线鼠标': 'wireless mouse technology',
    '蓝牙耳机': 'wireless earbuds headphones',
    '运动鞋': 'sneakers shoes',
    '手机': 'smartphone mobile phone',
    'T恤': 'tshirt fashion apparel',
    '保温杯': 'thermos water bottle',
    '机械键盘': 'mechanical keyboard',
  };

  Future<String?> getImageUrlForCategory(String category) async {
    if (_cache.containsKey(category)) {
      return _cache[category];
    }

    try {
      final query = _queryMap[category] ?? 'product';
      final response = await _dio.get(
        '/photos/random',
        queryParameters: {
          'query': query,
          'orientation': 'squarish',
          'content_filter': 'high',
        },
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final urls = data['urls'] as Map<String, dynamic>?;
        final imageUrl = urls?['regular']?.toString() ?? urls?['small']?.toString();
        
        if (imageUrl != null) {
          _cache[category] = imageUrl;
          return imageUrl;
        }
      }
    } catch (e) {
      return null;
    }
    
    return null;
  }

  void clearCache() {
    _cache.clear();
  }
}
