import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService extends ChangeNotifier {
  bool _isLoading = false;
  String _errorMessage = '';

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // IMPORTANT: Use your computer's IP address, NOT 127.0.0.1
  // Your computer's IP from ipconfig: 192.168.100.101
  final String baseUrl = 'https://agrosmart-app-service-bcg4hadja2e0ddhe.southeastasia-01.azurewebsites.net/api';
  Future<Map<String, dynamic>> cropRecommendation(
    Map<String, dynamic> data,
  ) async {
    return _postRequest('$baseUrl/crop/', data);
  }

  Future<Map<String, dynamic>> fertilizerRecommendation(
    Map<String, dynamic> data,
  ) async {
    return _postRequest('$baseUrl/fertilizer/', data);
  }

  Future<Map<String, dynamic>> pesticideRecommendation(
    Map<String, dynamic> data,
  ) async {
    return _postRequest('$baseUrl/pesticide/', data);
  }

  Future<Map<String, dynamic>> weatherTips(Map<String, dynamic> data) async {
    return _postRequest('$baseUrl/weather-tips/', data);
  }

  Future<Map<String, dynamic>> _postRequest(
    String url,
    Map<String, dynamic> data,
  ) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      print('📡 Sending POST to: $url');
      print('📦 Data: $data');

      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(data),
          )
          .timeout(const Duration(seconds: 60));

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      _isLoading = false;
      notifyListeners();

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        _errorMessage = 'Server error: ${response.statusCode}';
        notifyListeners();
        return {'status': 'error', 'message': _errorMessage};
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage =
          'Connection error: Make sure Django server is running on port 8000\n\nCheck:\n1. Django running with: python manage.py runserver 0.0.0.0:8000\n2. Your phone and computer on same WiFi\n3. Computer IP: 192.168.100.101';
      notifyListeners();
      print('❌ Error: $e');
      return {'status': 'error', 'message': _errorMessage};
    }
  }
}
