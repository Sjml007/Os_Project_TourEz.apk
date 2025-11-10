import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mohan/controllers/home_controller.dart';
import 'package:mohan/utils/app_teststyle.dart';
import 'package:mohan/view/widgets/custom_textfield.dart';
import 'package:mohan/view/itinerary_list_screen.dart';

class ItinerarySetupScreen extends StatefulWidget {
  const ItinerarySetupScreen({super.key});

  @override
  State<ItinerarySetupScreen> createState() => _ItinerarySetupScreenState();
}

class _ItinerarySetupScreenState extends State<ItinerarySetupScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final HomeController _homeController = Get.find<HomeController>();

  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSaving = false; // ⭐️ --- ADD LOADING STATE --- ⭐️

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    // (This function is unchanged)
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(_startDate!)) {
          _endDate = null;
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    // (This function is unchanged)
    if (_startDate == null) {
      Get.snackbar(
        "Error",
        "Please select a start date first.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate!,
      firstDate: _startDate!,
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null && picked != _endDate) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  // ⭐️ --- UPDATED SAVE FUNCTION --- ⭐️
  Future<void> _saveItinerary() async {
    if (_isSaving) return; // Prevent double-tap
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_startDate == null) {
      Get.snackbar("Error", "Please select a start date.");
      return;
    }
    if (_endDate == null) {
      Get.snackbar("Error", "Please select an end date.");
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final newItinerary = {
      'name': _nameController.text.trim(),
      'startDate': _startDate!,
      'endDate': _endDate!,
    };

    // Call the async controller function
    await _homeController.addItinerary(newItinerary);

    setState(() {
      _isSaving = false;
    });

    Get.snackbar(
      "Success!",
      "Your new itinerary has been saved.",
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );

    // Navigate to the LIST screen
    Get.off(() => const ItineraryListScreen());
  }
  // ⭐️ --- END OF UPDATED SAVE FUNCTION --- ⭐️

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Create Itinerary', style: AppTextStyle.h2)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Give your trip a name', style: AppTextStyle.h3),
              const SizedBox(height: 16),
              CustomTextField(
                label: "e.g., Golden Triangle Trip",
                prefixIcon: Icons.card_travel,
                controller: _nameController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a trip name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Text('When does it start?', style: AppTextStyle.h3),
              const SizedBox(height: 16),
              _buildDatePickerTile(
                title: "Start Date",
                date: _startDate,
                onTap: _pickStartDate,
              ),
              const SizedBox(height: 24),
              Text('When does it end?', style: AppTextStyle.h3),
              const SizedBox(height: 16),
              _buildDatePickerTile(
                title: "End Date",
                date: _endDate,
                onTap: _pickEndDate,
                enabled: _startDate != null,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  // ⭐️ Disable button while saving
                  onPressed: _isSaving ? null : _saveItinerary,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : Text(
                          'Save Itinerary',
                          style: AppTextStyle.withColor(
                            AppTextStyle.buttonLarge,
                            Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePickerTile({
    required String title,
    required DateTime? date,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    // (This helper widget is unchanged)
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color color = !enabled
        ? Colors.grey
        : (date == null
              ? Theme.of(context).hintColor
              : Theme.of(context).textTheme.bodyLarge!.color!);

    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: enabled ? Theme.of(context).primaryColor : Colors.grey,
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyle.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    date == null
                        ? 'Select a date'
                        : DateFormat.yMMMd().format(date),
                    style: AppTextStyle.withColor(
                      AppTextStyle.bodyLarge,
                      color,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
