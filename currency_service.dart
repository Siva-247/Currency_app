import 'package:dio/dio.dart';

class CurrencyService {
  final Dio _dio = Dio();
  final String apiKey =
      '8128644d9aea7d3c8e1009ed'; // Replace with your ExchangeRate-API key
  final String baseUrl = 'https://v6.exchangerate-api.com/v6';

  /// Fetch list of supported currencies
  Future<List<String>> getSupportedCurrencies() async {
    try {
      final response = await _dio.get('$baseUrl/$apiKey/codes');
      final List<dynamic> codes = response.data['supported_codes'];
      return codes.map((e) => e[0] as String).toList();
    } catch (e) {
      throw Exception('Failed to fetch currencies: $e');
    }
  }

  /// Convert currency from base -> target
  Future<double> convertCurrency(String base, String target) async {
    try {
      final response = await _dio.get('$baseUrl/$apiKey/pair/$base/$target');
      final rate = response.data['conversion_rate'] as double;
      return rate;
    } catch (e) {
      throw Exception('Failed to convert currency: $e');
    }
  }
}
