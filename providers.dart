import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/currency_service.dart';

/// ----------------------------
/// 1️⃣ Load currency info from JSON
/// ----------------------------
final currencyInfoProvider =
    FutureProvider<Map<String, Map<String, String>>>((ref) async {
  final jsonStr = await rootBundle.loadString('assets/currency_names.json');
  final Map<String, dynamic> data = jsonDecode(jsonStr);
  return data.map((key, value) => MapEntry(key, {
        'country': value['country'],
        'name': value['name'],
      }));
});

/// ----------------------------
/// 2️⃣ Service provider
/// ----------------------------
final currencyServiceProvider = Provider((ref) => CurrencyService());

/// ----------------------------
/// 3️⃣ Provider to fetch list of supported currencies
/// ----------------------------
final currencyListProvider = FutureProvider<List<String>>((ref) async {
  return ref.read(currencyServiceProvider).getSupportedCurrencies();
});

/// ----------------------------
/// 4️⃣ StateNotifier for conversion
/// ----------------------------
final conversionProvider =
    StateNotifierProvider<ConversionNotifier, AsyncValue<double?>>((ref) {
  return ConversionNotifier(ref);
});

class ConversionNotifier extends StateNotifier<AsyncValue<double?>> {
  final Ref ref;
  ConversionNotifier(this.ref) : super(const AsyncValue.data(null));

  /// Convert base -> target using CurrencyService
  Future<void> convert(String base, String target, double amount) async {
    state = const AsyncValue.loading();
    try {
      final rate =
          await ref.read(currencyServiceProvider).convertCurrency(base, target);
      state = AsyncValue.data(rate * amount); // multiply by entered amount
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}
