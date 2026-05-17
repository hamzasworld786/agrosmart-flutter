import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/api_service.dart';
import 'result_screen.dart';

class FertilizerInputScreen extends StatefulWidget {
  const FertilizerInputScreen({super.key});

  @override
  State<FertilizerInputScreen> createState() => _FertilizerInputScreenState();
}

class _FertilizerInputScreenState extends State<FertilizerInputScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for Fertilizer API (exact field names)
  final TextEditingController _temparatureController = TextEditingController();
  final TextEditingController _humidityController = TextEditingController();
  final TextEditingController _moistureController = TextEditingController();
  final TextEditingController _soilTypeController = TextEditingController();
  final TextEditingController _cropTypeController = TextEditingController();
  final TextEditingController _nitrogenController = TextEditingController();
  final TextEditingController _potassiumController = TextEditingController();
  final TextEditingController _phosphorousController = TextEditingController();

  final List<String> soilTypes = ['Sandy', 'Loamy', 'Black', 'Red', 'Clayey'];
  final List<String> cropTypes = [
    'Maize',
    'Sugarcane',
    'Cotton',
    'Tobacco',
    'Paddy',
    'Wheat',
    'Barley',
  ];

  String? _selectedSoilType;
  String? _selectedCropType;

  @override
  void dispose() {
    _temparatureController.dispose();
    _humidityController.dispose();
    _moistureController.dispose();
    _soilTypeController.dispose();
    _cropTypeController.dispose();
    _nitrogenController.dispose();
    _potassiumController.dispose();
    _phosphorousController.dispose();
    super.dispose();
  }

  // Toggle language between English and Urdu
  void _toggleLanguage() {
    final currentLocale = context.locale;
    if (currentLocale.languageCode == 'en') {
      context.setLocale(const Locale('ur'));
    } else {
      context.setLocale(const Locale('en'));
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final apiService = Provider.of<ApiService>(context, listen: false);

      // Use exact field names expected by your Fertilizer API
      Map<String, dynamic> data = {
        'Temparature': double.parse(
          _temparatureController.text,
        ), // Note: misspelled!
        'Humidity ': double.parse(_humidityController.text), // Note: has space!
        'Moisture': double.parse(_moistureController.text),
        'Soil Type': _selectedSoilType ?? _soilTypeController.text,
        'Crop Type': _selectedCropType ?? _cropTypeController.text,
        'Nitrogen': double.parse(_nitrogenController.text),
        'Potassium': double.parse(_potassiumController.text),
        'Phosphorous': double.parse(_phosphorousController.text),
      };

      Map<String, dynamic> result = await apiService.fertilizerRecommendation(
        data,
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              title: 'fertilizer_screen.title'.tr(),
              result: result,
              type: 'fertilizer',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final apiService = Provider.of<ApiService>(context);
    
    // Get bottom padding for navigation bar
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text('fertilizer_screen.title'.tr()),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          // Language toggle button
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: IconButton(
              icon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    context.locale.languageCode == 'en'
                        ? Icons.g_translate
                        : Icons.language,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    context.locale.languageCode == 'en'
                        ? '🇬🇧 EN'
                        : '🇵🇰 اردو',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              onPressed: _toggleLanguage,
              tooltip: 'Switch Language',
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: bottomPadding + 20, // Add bottom padding for navigation bar
        ),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildInfoCard(),
              const SizedBox(height: 20),
              _buildTextField(
                _temparatureController,
                'fertilizer_screen.temperature'.tr(),
                'Enter temperature (0-50)',
                Icons.thermostat,
              ),
              _buildTextField(
                _humidityController,
                'fertilizer_screen.humidity'.tr(),
                'Enter humidity (0-100)',
                Icons.water_drop,
              ),
              _buildTextField(
                _moistureController,
                'fertilizer_screen.moisture'.tr(),
                'Enter soil moisture (0-100)',
                Icons.grass,
              ),
              _buildDropdownField(
                'fertilizer_screen.soil_type'.tr(),
                soilTypes,
                _selectedSoilType,
                (value) {
                  setState(() => _selectedSoilType = value);
                },
              ),
              _buildDropdownField(
                'fertilizer_screen.crop_type'.tr(),
                cropTypes,
                _selectedCropType,
                (value) {
                  setState(() => _selectedCropType = value);
                },
              ),
              _buildTextField(
                _nitrogenController,
                'fertilizer_screen.nitrogen'.tr(),
                'Enter N value (0-140)',
                Icons.science,
              ),
              _buildTextField(
                _potassiumController,
                'fertilizer_screen.potassium'.tr(),
                'Enter K value (0-200)',
                Icons.science,
              ),
              _buildTextField(
                _phosphorousController,
                'fertilizer_screen.phosphorous'.tr(),
                'Enter P value (0-150)',
                Icons.science,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: apiService.isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: apiService.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        'fertilizer_screen.get_recommendation'.tr(),
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
              ),
              if (apiService.errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(
                    apiService.errorMessage,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
              // Extra bottom space to ensure button is above navigation bar
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      color: Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info, color: Colors.green),
                const SizedBox(width: 10),
                Text(
                  'fertilizer_screen.fertilizer_guide'.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              '• Temperature: 0-50°C\n'
              '• Humidity: 0-100%\n'
              '• Moisture: 0-100%\n'
              '• Nitrogen (N): 0-140 kg/ha\n'
              '• Potassium (K): 0-200 kg/ha\n'
              '• Phosphorous (P): 0-150 kg/ha',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String hint,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.green),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }
          if (double.tryParse(value) == null) {
            return 'Please enter a valid number';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildDropdownField(
    String label,
    List<String> items,
    String? selectedValue,
    Function(String?) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(Icons.agriculture, color: Colors.green),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        value: selectedValue,
        items: items.map((item) {
          return DropdownMenuItem(value: item, child: Text(item));
        }).toList(),
        onChanged: onChanged,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select $label';
          }
          return null;
        },
      ),
    );
  }
}