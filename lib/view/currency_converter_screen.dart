import 'package:flutter/material.dart';
import 'package:get/get.dart'; // ⭐️ We'll use this for snackbars
import 'package:mohan/utils/app_teststyle.dart';
import 'package:mohan/view/widgets/custom_textfield.dart';
import 'dart:convert'; // ⭐️ For parsing JSON
import 'package:http/http.dart' as http; // ⭐️ For making API calls

class CurrencyConverterScreen extends StatefulWidget {
  const CurrencyConverterScreen({super.key});

  @override
  State<CurrencyConverterScreen> createState() =>
      _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends State<CurrencyConverterScreen> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();

  // ⭐️ State variables
  String _fromCurrency = 'USD';
  String _toCurrency = 'INR';
  bool _isFetchingList = true; // ⭐️ For loading the currency list
  bool _isConverting = false; // ⭐️ For the conversion loading spinner
  List<String> _currencies = ['USD', 'INR']; // ⭐️ Default values
  String _rateText = "Fetching rate..."; // ⭐️ For the helper text
  double _rate = 83.0; // ⭐️ Placeholder rate

  @override
  void initState() {
    super.initState();
    _fetchCurrencies(); // ⭐️ Load all currencies when the screen starts
    _fetchRateAndConvert(); // ⭐️ Get the initial USD->INR rate
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  /// ⭐️ Fetches the list of all available currencies from the API
  Future<void> _fetchCurrencies() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.frankfurter.app/currencies'),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          _currencies = data.keys.toList()..sort();
          _isFetchingList = false;
        });
      } else {
        throw Exception('Failed to load currencies');
      }
    } catch (e) {
      Get.snackbar('Error', 'Could not fetch currency list: $e');
      setState(() {
        _isFetchingList = false;
      });
    }
  }

  /// ⭐️ Fetches the latest exchange rate from the API
  Future<void> _fetchRateAndConvert() async {
    if (_fromCurrency == _toCurrency) {
      setState(() {
        _rate = 1.0;
        _rateText = '1 $_fromCurrency = 1.00 $_toCurrency';
        _performLocalConversion(); // Perform conversion with 1:1 rate
      });
      return;
    }

    setState(() {
      _isConverting = true;
      _rateText = 'Fetching rate...';
    });

    try {
      final response = await http.get(
        Uri.parse(
          'https://api.frankfurter.app/latest?from=$_fromCurrency&to=$_toCurrency',
        ),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        setState(() {
          _rate = data['rates'][_toCurrency];
          _rateText =
              '1 $_fromCurrency = ${_rate.toStringAsFixed(4)} $_toCurrency';
          _performLocalConversion(); // ⭐️ Update the 'To' field
          _isConverting = false;
        });
      } else {
        throw Exception('Failed to load exchange rate');
      }
    } catch (e) {
      Get.snackbar('Error', 'Could not get exchange rate: $e');
      setState(() {
        _isConverting = false;
        _rateText = 'Error fetching rate';
      });
    }
  }

  /// ⭐️ Performs the conversion locally using the fetched rate
  void _performLocalConversion() {
    if (_fromController.text.isEmpty) {
      _toController.text = '';
      return;
    }
    double? fromAmount = double.tryParse(_fromController.text);
    if (fromAmount != null) {
      double toAmount = fromAmount * _rate;
      _toController.text = toAmount.toStringAsFixed(2);
    } else {
      _toController.text = 'Invalid input';
    }
  }

  /// ⭐️ Swaps the 'From' and 'To' currencies
  void _swapCurrencies() {
    setState(() {
      final temp = _fromCurrency;
      _fromCurrency = _toCurrency;
      _toCurrency = temp;

      // Swap text field values
      final fromText = _fromController.text;
      _fromController.text = _toController.text.contains('Invalid')
          ? ''
          : _toController.text;
      _toController.text = fromText.contains('Invalid') ? '' : fromText;
    });
    _fetchRateAndConvert(); // Get new rate and convert
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Currency Converter', style: AppTextStyle.h2)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // "From" Currency Input
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'From',
                    prefixIcon: Icons.money, // ⭐️ Changed icon
                    controller: _fromController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (value) =>
                        _performLocalConversion(), // ⭐️ Use local conversion
                  ),
                ),
                _buildCurrencyDropdown(_fromCurrency, (val) {
                  setState(() {
                    _fromCurrency = val!;
                  });
                  _fetchRateAndConvert(); // ⭐️ Fetch new rate
                }),
              ],
            ),
            const SizedBox(height: 16),

            // ⭐️ --- SWAP BUTTON --- ⭐️
            IconButton(
              icon: Icon(
                Icons.swap_vert,
                color: Theme.of(context).primaryColor,
              ),
              onPressed: _swapCurrencies,
            ),
            const SizedBox(height: 16),

            // "To" Currency Input (Disabled)
            Row(
              children: [
                Expanded(
                  child: Stack(
                    alignment: Alignment.centerRight,
                    children: [
                      AbsorbPointer(
                        child: CustomTextField(
                          label: 'To',
                          prefixIcon: Icons.money, // ⭐️ Changed icon
                          controller: _toController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ),
                      if (_isConverting)
                        Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                    ],
                  ),
                ),
                _buildCurrencyDropdown(_toCurrency, (val) {
                  setState(() {
                    _toCurrency = val!;
                  });
                  _fetchRateAndConvert(); // ⭐️ Fetch new rate
                }),
              ],
            ),
            const SizedBox(height: 40),
            // ⭐️ Rate helper text
            Text(_rateText, style: AppTextStyle.bodyMedium),
          ],
        ),
      ),
    );
  }

  // Helper widget for the currency dropdown
  Widget _buildCurrencyDropdown(String value, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      margin: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        // ⭐️ Changed to a more subtle color
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          style: AppTextStyle.bodyLarge,
          // ⭐️ Build the list from our state variable
          items: _currencies.map((String currency) {
            return DropdownMenuItem<String>(
              value: currency,
              child: Text(
                currency,
                style: AppTextStyle.withColor(
                  AppTextStyle.bodyMedium,
                  Theme.of(context).textTheme.bodyLarge!.color!,
                ),
              ),
            );
          }).toList(),
          onChanged: _isFetchingList
              ? null
              : onChanged, // ⭐️ Disable while fetching
        ),
      ),
    );
  }
}
