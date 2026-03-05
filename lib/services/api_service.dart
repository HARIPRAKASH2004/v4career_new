import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiService {
  static const String baseUrl = kIsWeb 
      ? 'http://localhost:5000/api' 
      : 'http://10.0.2.2:5000/api'; // Use 10.0.2.2 for Android emulator, or your IP for physical devices

  static Future<Map<String, dynamic>> signupInitial(String name, String email, String phone, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/signup-initial'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'phone': phone,
        'otp': otp,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> submitEnquiry(String token, Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/student/create'), // Updated to match standardized REST path
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token', // Standardized Authorization header
      },
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> login(String identifier, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'identifier': identifier,
        'password': password,
      }),
    );
    return jsonDecode(response.body);
  }
}
