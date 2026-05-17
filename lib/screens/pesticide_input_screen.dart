import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/api_service.dart';
import 'result_screen.dart';

class PesticideInputScreen extends StatefulWidget {
  const PesticideInputScreen({super.key});

  @override
  State<PesticideInputScreen> createState() => _PesticideInputScreenState();
}

class _PesticideInputScreenState extends State<PesticideInputScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _cropController = TextEditingController();
  final TextEditingController _problemController = TextEditingController();

  final List<String> cropSuggestions = [
    'rice',
    'wheat',
    'maize',
    'cotton',
    'sugarcane',
    'tomato',
    'potato',
    'onion',
    'chili',
    'brinjal',
  ];

  @override
  void dispose() {
    _cropController.dispose();
    _problemController.dispose();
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

      // Make sure crop and problem are not empty
      String crop = _cropController.text.toLowerCase().trim();
      String problem = _problemController.text.trim();

      if (crop.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('pesticide_screen.crop_name'.tr())),
        );
        return;
      }

      if (problem.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('pesticide_screen.problem'.tr())),
        );
        return;
      }

      Map<String, dynamic> data = {'crop': crop, 'problem': problem};

      print('📡 Sending pesticide request: $data'); // Debug print

      Map<String, dynamic> result = await apiService.pesticideRecommendation(
        data,
      );

      print('📥 Pesticide response: $result'); // Debug print

      if (mounted) {
        if (result['status'] == 'success') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ResultScreen(
                title: 'pesticide_screen.title'.tr(),
                result: result,
                type: 'pesticide',
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? 'common.error'.tr())),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final apiService = Provider.of<ApiService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('pesticide_screen.title'.tr()),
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
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildInfoCard(),
              const SizedBox(height: 20),
              _buildTextFieldWithSuggestions(
                _cropController,
                'pesticide_screen.crop_name'.tr(),
                'pesticide_screen.crop_hint'.tr(),
                Icons.agriculture,
                cropSuggestions,
              ),
              _buildTextField(
                _problemController,
                'pesticide_screen.problem'.tr(),
                'pesticide_screen.problem_hint'.tr(),
                Icons.bug_report,
                maxLines: 3,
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
                        'pesticide_screen.get_recommendation'.tr(),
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
                  'pesticide_screen.pest_guide'.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              '• Brown spots → Leaf Blast / Brown Spot\n'
              '• Holes in leaves → Fall Armyworm / Borer\n'
              '• White powder → Powdery Mildew\n'
              '• Small insects → Aphids / Whitefly\n'
              '• Holes in fruits → Fruit Borer',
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
    IconData icon, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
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
          return null;
        },
      ),
    );
  }

  Widget _buildTextFieldWithSuggestions(
    TextEditingController controller,
    String label,
    String hint,
    IconData icon,
    List<String> suggestions,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Autocomplete<String>(
        optionsBuilder: (TextEditingValue textEditingValue) {
          if (textEditingValue.text.isEmpty) {
            return const Iterable<String>.empty();
          }
          return suggestions.where(
            (option) => option.toLowerCase().contains(
              textEditingValue.text.toLowerCase(),
            ),
          );
        },
        onSelected: (String selection) {
          controller.text = selection;
        },
        fieldViewBuilder:
            (context, textEditingController, focusNode, onFieldSubmitted) {
              controller.addListener(() {
                textEditingController.text = controller.text;
              });
              return TextFormField(
                controller: textEditingController,
                focusNode: focusNode,
                decoration: InputDecoration(
                  labelText: label,
                  hintText: hint,
                  prefixIcon: Icon(icon, color: Colors.green),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter $label';
                  }
                  return null;
                },
              );
            },
      ),
    );
  }
}
