import 'dart:io';
import 'package:dio/dio.dart';

class ApiService {
  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.10.3:8000/api',
  );

  ApiService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: _baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 60),
            sendTimeout: const Duration(seconds: 30),
            headers: {'Content-Type': 'application/json'},
          ),
        );

  final Dio _dio;

  String _friendlyErrorMessage(DioException e, String action) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.connectionError) {
      return '$action失败：无法连接到后端服务，请确认手机和电脑在同一局域网，且当前服务地址 $_baseUrl 可访问';
    }
    if (e.type == DioExceptionType.receiveTimeout) {
      return '$action失败：服务器响应超时，请稍后重试';
    }
    if (e.type == DioExceptionType.sendTimeout) {
      return '$action失败：请求发送超时，请检查当前网络';
    }

    final serverMessage = e.response?.data is Map<String, dynamic>
        ? e.response?.data['message']?.toString()
        : null;

    return '$action失败：${serverMessage ?? e.message ?? '网络错误'}';
  }

  Future<Map<String, dynamic>> recognizeProduct(File imageFile) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(imageFile.path),
      });

      final response = await _dio.post('/recognize', data: formData);
      final body = response.data as Map<String, dynamic>;

      if (body['code'] == 0) {
        return (body['data'] as Map).cast<String, dynamic>();
      }
      throw Exception(body['message']?.toString() ?? '识别失败');
    } on DioException catch (e) {
      throw Exception(_friendlyErrorMessage(e, '识别请求'));
    }
  }

  Future<Map<String, dynamic>> searchProducts({
    required List<String> keywords,
    Map<String, dynamic>? filters,
    String sortBy = 'recommended',
    double? minPrice,
    double? maxPrice,
    double? minRating,
    String? shopType,
    String? color,
    String? brand,
  }) async {
    try {
      final payload = {
        'keywords': keywords,
        'sort_by': sortBy,
        if (filters != null) 'filters': filters,
        if (minPrice != null) 'min_price': minPrice,
        if (maxPrice != null) 'max_price': maxPrice,
        if (minRating != null) 'min_rating': minRating,
        if (shopType != null && shopType.isNotEmpty) 'shop_type': shopType,
        if (color != null && color.isNotEmpty) 'color': color,
        if (brand != null && brand.isNotEmpty) 'brand': brand,
      };

      final response = await _dio.post('/search', data: payload);
      final body = response.data as Map<String, dynamic>;

      if (body['code'] == 0) {
        return (body['data'] as Map).cast<String, dynamic>();
      }
      throw Exception(body['message']?.toString() ?? '搜索失败');
    } on DioException catch (e) {
      throw Exception(_friendlyErrorMessage(e, '搜索请求'));
    }
  }

  Future<List<dynamic>> getPriceBands({
    required List<String> keywords,
    Map<String, dynamic>? filters,
  }) async {
    try {
      final payload = {
        'keywords': keywords,
        if (filters != null) 'filters': filters,
      };

      final response = await _dio.post('/search/price-bands', data: payload);
      final body = response.data as Map<String, dynamic>;

      if (body['code'] == 0) {
        final data = body['data'] as Map<String, dynamic>;
        return data['price_bands'] as List<dynamic>;
      }
      throw Exception(body['message']?.toString() ?? '价格区间获取失败');
    } on DioException catch (e) {
      throw Exception(_friendlyErrorMessage(e, '价格区间请求'));
    }
  }

  Future<List<String>> suggestModels(String query, {String? category}) async {
    try {
      final response = await _dio.get(
        '/suggest',
        queryParameters: {
          'q': query,
          if (category != null && category.isNotEmpty) 'category': category,
        },
      );
      final body = response.data as Map<String, dynamic>;
      if (body['code'] == 0) {
        final data = body['data'] as Map<String, dynamic>;
        return (data['suggestions'] as List<dynamic>).cast<String>();
      }
      return [];
    } on DioException {
      return [];
    }
  }

  Future<List<String>> listPriceCompareModels({required String category, String query = ''}) async {
    try {
      final response = await _dio.get(
        '/suggest',
        queryParameters: {
          'q': query,
          'category': category,
        },
      );
      final body = response.data as Map<String, dynamic>;
      if (body['code'] == 0) {
        final data = body['data'] as Map<String, dynamic>;
        return (data['suggestions'] as List<dynamic>).cast<String>();
      }
      return [];
    } on DioException {
      return [];
    }
  }

  Future<Map<String, dynamic>> compareProducts({
    required String category,
    String? brand,
    String? model,
  }) async {
    try {
      final response = await _dio.post('/search/compare', data: {
        'category': category,
        if (brand != null && brand.isNotEmpty) 'brand': brand,
        if (model != null && model.isNotEmpty) 'model': model,
      });
      final body = response.data as Map<String, dynamic>;
      if (body['code'] == 0) {
        return (body['data'] as Map).cast<String, dynamic>();
      }
      throw Exception(body['message']?.toString() ?? '跨平台比价失败');
    } on DioException catch (e) {
      throw Exception(_friendlyErrorMessage(e, '跨平台比价请求'));
    }
  }

  Future<Map<String, dynamic>> applyNaturalLanguageFilter(String query) async {
    try {
      final response = await _dio.post('/filter/nl', data: {'text': query});
      final body = response.data as Map<String, dynamic>;

      if (body['code'] == 0) {
        return (body['data'] as Map).cast<String, dynamic>();
      }
      throw Exception(body['message']?.toString() ?? '筛选失败');
    } on DioException catch (e) {
      throw Exception(_friendlyErrorMessage(e, '筛选请求'));
    }
  }
}
