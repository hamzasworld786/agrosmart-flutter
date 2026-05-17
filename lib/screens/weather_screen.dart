import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/api_service.dart';
import 'result_screen.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _cropController = TextEditingController();

  // Manual location controllers
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lonController = TextEditingController();

  Position? _currentPosition;
  bool _isLoadingLocation = false;
  bool _useGps = true; // Toggle between GPS and Manual
  String _locationStatus = '';

  // Default coordinates (Islamabad)
  final double _defaultLat = 33.6844;
  final double _defaultLon = 73.0479;

  @override
  void dispose() {
    _cropController.dispose();
    _latController.dispose();
    _lonController.dispose();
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

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _locationStatus = 'common.loading'.tr();
    });

    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationStatus =
              'Location services are disabled. Please enable them.';
          _isLoadingLocation = false;
        });
        return;
      }

      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationStatus =
                'Location permission denied. Please grant permission.';
            _isLoadingLocation = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationStatus =
              'Location permissions are permanently denied. Please enable in settings.';
          _isLoadingLocation = false;
        });
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          distanceFilter: 100,
        ),
      );
      _currentPosition = position;

      // Clear manual entries when GPS works
      _latController.clear();
      _lonController.clear();

      setState(() {
        _locationStatus =
            '📍 ${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}';
        _isLoadingLocation = false;
        _useGps = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Location obtained! Click "Get Weather Tips"'.tr()),
        ),
      );
    } catch (e) {
      setState(() {
        _locationStatus = 'Error: Could not get location. Try manual entry.';
        _isLoadingLocation = false;
      });
      print('Location error: $e');
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final apiService = Provider.of<ApiService>(context, listen: false);

      double lat;
      double lon;

      // Determine which coordinates to use
      if (_useGps && _currentPosition != null) {
        // Use GPS coordinates
        lat = _currentPosition!.latitude;
        lon = _currentPosition!.longitude;
      } else if (_latController.text.isNotEmpty &&
          _lonController.text.isNotEmpty) {
        // Use manual coordinates
        lat = double.parse(_latController.text);
        lon = double.parse(_lonController.text);
        setState(() {
          _locationStatus = '📍 Manual: $lat, $lon';
        });
      } else {
        // Use default coordinates (Islamabad)
        lat = _defaultLat;
        lon = _defaultLon;
        setState(() {
          _locationStatus = '📍 Using default: Islamabad';
        });
      }

      Map<String, dynamic> data = {
        'lat': lat,
        'lon': lon,
        'crop': _cropController.text.trim(),
      };

      print('📡 Weather request: $data');

      Map<String, dynamic> result = await apiService.weatherTips(data);

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              title: 'weather_screen.title'.tr(),
              result: result,
              type: 'weather',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final apiService = Provider.of<ApiService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('weather_screen.title'.tr()),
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

              // Toggle between GPS and Manual
              _buildToggleSection(),
              const SizedBox(height: 15),

              // Location section (GPS or Manual)
              _useGps ? _buildGpsSection() : _buildManualSection(),
              const SizedBox(height: 20),

              _buildTextField(),
              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: apiService.isLoading || _isLoadingLocation
                    ? null
                    : _submit,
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
                        'weather_screen.get_tips'.tr(),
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

  Widget _buildToggleSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ChoiceChip(
          label: Text('weather_screen.use_gps'.tr()),
          selected: _useGps,
          onSelected: (selected) {
            setState(() {
              _useGps = true;
            });
          },
          selectedColor: Colors.green[300],
        ),
        const SizedBox(width: 20),
        ChoiceChip(
          label: Text('weather_screen.manual_entry'.tr()),
          selected: !_useGps,
          onSelected: (selected) {
            setState(() {
              _useGps = !selected;
            });
          },
          selectedColor: Colors.green[300],
        ),
      ],
    );
  }

  Widget _buildGpsSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  _currentPosition == null
                      ? Icons.location_off
                      : Icons.location_on,
                  color: Colors.green,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _locationStatus.isEmpty
                        ? 'weather_screen.location'.tr()
                        : _locationStatus,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _isLoadingLocation ? null : _getCurrentLocation,
              icon: _isLoadingLocation
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.gps_fixed),
              label: Text(
                _isLoadingLocation
                    ? 'common.loading'.tr()
                    : 'weather_screen.get_location'.tr(),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'weather_screen.manual_entry'.tr(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _latController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'weather_screen.latitude'.tr(),
                      hintText: 'e.g., 33.6844',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.map, size: 20),
                    ),
                    validator: (value) {
                      if (_useGps == false &&
                          (value == null || value.isEmpty)) {
                        return 'Enter latitude';
                      }
                      if (value != null && value.isNotEmpty) {
                        try {
                          double.parse(value);
                        } catch (e) {
                          return 'Invalid number';
                        }
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _lonController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'weather_screen.longitude'.tr(),
                      hintText: 'e.g., 73.0479',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.map, size: 20),
                    ),
                    validator: (value) {
                      if (_useGps == false &&
                          (value == null || value.isEmpty)) {
                        return 'Enter longitude';
                      }
                      if (value != null && value.isNotEmpty) {
                        try {
                          double.parse(value);
                        } catch (e) {
                          return 'Invalid number';
                        }
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'weather_screen.quick_select'.tr(),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 5),
            Wrap(
              spacing: 10,
              children: [
                _buildQuickLocationButton('Islamabad', 33.6844, 73.0479),
                _buildQuickLocationButton('Lahore', 31.5204, 74.3587),
                _buildQuickLocationButton('Karachi', 24.8607, 67.0011),
                _buildQuickLocationButton('Multan', 30.1575, 71.5249),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickLocationButton(String name, double lat, double lon) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _latController.text = lat.toString();
          _lonController.text = lon.toString();
          _locationStatus = '📍 Selected: $name ($lat, $lon)';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$name selected! Click "Get Weather Tips"'.tr()),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green[100],
        foregroundColor: Colors.green[900],
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(name),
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
                  'weather_screen.advice_title'.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Get AI-powered farming advice based on:\n'
              '• Current temperature and humidity\n'
              '• Wind speed and weather conditions\n'
              '• Your specific crop type\n'
              '• Real-time location data',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField() {
    return TextFormField(
      controller: _cropController,
      decoration: InputDecoration(
        labelText: 'weather_screen.crop_optional'.tr(),
        hintText: 'weather_screen.crop_hint'.tr(),
        prefixIcon: Icon(Icons.agriculture, color: Colors.green),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
