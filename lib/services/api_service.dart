import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/watch_model.dart';

/// Fetches watch products from the dummyjson public API.
///
/// Endpoints used:
///   GET https://dummyjson.com/products/category/mens-watches
///   GET https://dummyjson.com/products/category/womens-watches
class ApiService {
  static const String _baseUrl = 'https://dummyjson.com/products/category';
  static const String _menUrl = '$_baseUrl/mens-watches';
  static const String _womenUrl = '$_baseUrl/womens-watches';
  static const Duration _timeout = Duration(seconds: 10);

  /// Fetch all watches (men + women) and merge into one list.
  /// Throws an exception on network error — caller handles offline fallback.
  Future<List<Watch>> fetchAllWatches() async {
    final results = await Future.wait([
      _fetchCategory(_menUrl),
      _fetchCategory(_womenUrl),
    ]);
    return [...results[0], ...results[1]];
  }

  Future<List<Watch>> _fetchCategory(String url) async {
    final response = await http
        .get(Uri.parse(url))
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception(
          'API error ${response.statusCode} for $url');
    }

    final Map<String, dynamic> body =
        jsonDecode(response.body) as Map<String, dynamic>;
    final List<dynamic> products = body['products'] as List<dynamic>? ?? [];

    return products
        .map((e) => Watch.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
