import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/api_service.dart';
import 'result_screen.dart';

class CropInputScreen extends StatefulWidget {
  final String type;
  const CropInputScreen({super.key, required this.type});

  @override
  State<CropInputScreen> createState() => _CropInputScreenState();
}

class _CropInputScreenState extends State<CropInputScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for Crop Recommendation
  final TextEditingController _nController = TextEditingController();
  final TextEditingController _pController = TextEditingController();
  final TextEditingController _kController = TextEditingController();
  final TextEditingController _tempController = TextEditingController();
  final TextEditingController _humidityController = TextEditingController();
  final TextEditingController _phController = TextEditingController();
  final TextEditingController _rainfallController = TextEditingController();

  @override
  void dispose() {
    _nController.dispose();
    _pController.dispose();
    _kController.dispose();
    _tempController.dispose();
    _humidityController.dispose();
    _phController.dispose();
    _rainfallController.dispose();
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

      Map<String, dynamic> data = {
        'N': double.parse(_nController.text),
        'P': double.parse(_pController.text),
        'K': double.parse(_kController.text),
        'temperature': double.parse(_tempController.text),
        'humidity': double.parse(_humidityController.text),
        'ph': double.parse(_phController.text),
        'rainfall': double.parse(_rainfallController.text),
      };

      Map<String, dynamic> result;

      if (widget.type == 'crop') {
        result = await apiService.cropRecommendation(data);
      } else {
        result = await apiService.fertilizerRecommendation(data);
      }

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              title: widget.type == 'crop'
                  ? 'crop_screen.title'.tr()
                  : 'fertilizer_screen.title'.tr(),
              result: result,
              type: widget.type,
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
        title: Text(
          widget.type == 'crop'
              ? 'crop_screen.title'.tr()
              : 'fertilizer_screen.title'.tr(),
        ),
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
      body: Stack(
        children: [
          SingleChildScrollView(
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
                    _nController,
                    'crop_screen.nitrogen'.tr(),
                    'Enter N value (0-140)',
                    Icons.science,
                  ),
                  _buildTextField(
                    _pController,
                    'crop_screen.phosphorus'.tr(),
                    'Enter P value (0-145)',
                    Icons.science,
                  ),
                  _buildTextField(
                    _kController,
                    'crop_screen.potassium'.tr(),
                    'Enter K value (0-205)',
                    Icons.science,
                  ),
                  _buildTextField(
                    _tempController,
                    'crop_screen.temperature'.tr(),
                    'Enter temperature (0-50)',
                    Icons.thermostat,
                  ),
                  _buildTextField(
                    _humidityController,
                    'crop_screen.humidity'.tr(),
                    'Enter humidity (0-100)',
                    Icons.water_drop,
                  ),
                  _buildTextField(
                    _phController,
                    'crop_screen.ph'.tr(),
                    'Enter pH (0-14)',
                    Icons.opacity,
                  ),
                  _buildTextField(
                    _rainfallController,
                    'crop_screen.rainfall'.tr(),
                    'Enter rainfall (0-300)',
                    Icons.beach_access,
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
                            'crop_screen.get_recommendation'.tr(),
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
        ],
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
                  'crop_screen.soil_guide'.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '• N (Nitrogen): 0-140 kg/ha\n'
              '• P (Phosphorus): 0-145 kg/ha\n'
              '• K (Potassium): 0-205 kg/ha\n'
              '• pH: 0-14 (6.5-7.5 is ideal)\n'
              '• Temperature: 0-50°C\n'
              '• Humidity: 0-100%\n'
              '• Rainfall: 0-300 mm',
              style: const TextStyle(fontSize: 12),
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
}