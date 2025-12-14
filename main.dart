import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

void main() {
  runApp(const ProviderScope(child: CurrencyApp()));
}

class CurrencyApp extends StatelessWidget {
  const CurrencyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
        useMaterial3: true,
      ),
      home: const CurrencyHomePage(),
    );
  }
}

class CurrencyHomePage extends ConsumerStatefulWidget {
  const CurrencyHomePage({super.key});

  @override
  ConsumerState<CurrencyHomePage> createState() => _CurrencyHomePageState();
}

class _CurrencyHomePageState extends ConsumerState<CurrencyHomePage> {
  String? baseCurrency = 'USD';
  String? targetCurrency = 'INR';
  final amountController = TextEditingController(text: '1');

  @override
  Widget build(BuildContext context) {
    final currencyInfoAsync = ref.watch(currencyInfoProvider);
    final conversion = ref.watch(conversionProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFE57F), Color(0xFFFFCA28)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: currencyInfoAsync.when(
                data: (currencyInfo) {
                  final codes = currencyInfo.keys.toList()..sort();

                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        Text(
                          '💱 Smart Currency Converter',
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal.shade800,
                            letterSpacing: 1,
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 600.ms)
                            .slideY(begin: -0.3),
                        const SizedBox(height: 30),
                        Card(
                          elevation: 12,
                          shadowColor: Colors.amber.shade200.withOpacity(0.6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          color: Colors.white.withOpacity(0.9),
                          child: Padding(
                            padding: const EdgeInsets.all(25),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextField(
                                  controller: amountController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: 'Enter Amount',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    prefixIcon: const Icon(
                                      Icons.monetization_on,
                                    ),
                                  ),
                                ).animate().fadeIn(delay: 200.ms),

                                const SizedBox(height: 20),

                                // --- FIXED DROPDOWN ROW TO PREVENT OVERFLOW ---
                                Row(
                                  children: [
                                    Flexible(
                                      child: buildDropdown(
                                        baseCurrency,
                                        (val) =>
                                            setState(() => baseCurrency = val),
                                        codes,
                                        currencyInfo,
                                        "From",
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    FittedBox(
                                      child: Icon(Icons.swap_horiz,
                                          color: Colors.teal),
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: buildDropdown(
                                        targetCurrency,
                                        (val) => setState(
                                            () => targetCurrency = val),
                                        codes,
                                        currencyInfo,
                                        "To",
                                      ),
                                    ),
                                  ],
                                ).animate().fadeIn(delay: 300.ms),

                                const SizedBox(height: 30),

                                GestureDetector(
                                  onTap: () {
                                    if (baseCurrency != null &&
                                        targetCurrency != null) {
                                      final amount = double.tryParse(
                                              amountController.text) ??
                                          1.0;

                                      ref
                                          .read(conversionProvider.notifier)
                                          .convert(
                                            baseCurrency!,
                                            targetCurrency!,
                                            amount,
                                          );
                                    }
                                  },
                                  child: AnimatedContainer(
                                    duration: 300.ms,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 15),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.amber.shade600,
                                          Colors.orange.shade400,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.orange.withOpacity(0.4),
                                          offset: const Offset(3, 4),
                                          blurRadius: 8,
                                        )
                                      ],
                                    ),
                                    child: const Center(
                                      child: Text(
                                        '🔁 Convert',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ).animate().scale(delay: 400.ms),

                                const SizedBox(height: 25),

                                conversion.when(
                                  data: (convertedAmount) {
                                    if (convertedAmount == null) {
                                      return const SizedBox();
                                    }
                                    return Column(
                                      children: [
                                        const Divider(),
                                        const SizedBox(height: 10),
                                        Text(
                                          'Converted Amount',
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          '${convertedAmount.toStringAsFixed(2)} $targetCurrency',
                                          style: GoogleFonts.poppins(
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.teal.shade800,
                                          ),
                                        ),
                                      ],
                                    ).animate().fadeIn(delay: 600.ms);
                                  },
                                  loading: () => const Padding(
                                    padding: EdgeInsets.all(12.0),
                                    child: CircularProgressIndicator(),
                                  ),
                                  error: (err, _) => Text(
                                    'Error: $err',
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ).animate().scale(delay: 400.ms).fadeIn(),
                      ],
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err')),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --------------- FIXED DROPDOWN ---------------
  Widget buildDropdown(
    String? value,
    Function(String?) onChanged,
    List<String> items,
    Map<String, Map<String, String>> currencyInfo,
    String label,
  ) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        filled: true,
        fillColor: Colors.yellow.shade50,
      ),
      onChanged: onChanged,
      items: items.map((code) {
        final info = currencyInfo[code];
        final display = info != null ? '$code - ${info['country']}' : code;

        return DropdownMenuItem(
          value: code,
          child: Text(
            display,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
    );
  }
}
