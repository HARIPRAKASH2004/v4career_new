import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'dart:io';

class ApiService {
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:5000/api';

    if (Platform.isAndroid) {
      // ── Emulator  → 10.0.2.2 maps to host's localhost
      // ── Physical device → use host machine's LAN IP
      const bool isEmulator = bool.fromEnvironment('EMULATOR', defaultValue: false);
      if (isEmulator) return 'http://10.0.2.2:5000/api';
      return 'http://192.168.1.7:5000/api'; // ← your local Wi-Fi IP
    }

    return 'http://localhost:5000/api';
  }

  // Generic Request Helper
  static Future<Map<String, dynamic>> _sendRequest(String method, String path, {String? token, dynamic body, Map<String, String>? queryParams}) async {
    Uri uri = Uri.parse('$baseUrl$path');
    if (queryParams != null) uri = uri.replace(queryParameters: queryParams);

    final headers = {
      'Content-Type': 'application/json',
      'bypass-tunnel-reminder': 'true',
    };
    if (token != null) {
      headers['x-auth-token'] = token;
      headers['Authorization'] = 'Bearer $token';
    }

    try {
      http.Response response;
      switch (method.toUpperCase()) {
        case 'GET': response = await http.get(uri, headers: headers); break;
        case 'POST': response = await http.post(uri, headers: headers, body: jsonEncode(body)); break;
        case 'PUT': response = await http.put(uri, headers: headers, body: jsonEncode(body)); break;
        case 'DELETE': response = await http.delete(uri, headers: headers); break;
        default: throw Exception('Unsupported HTTP method: $method');
      }
      
      print('🚀 [$method] $path -> ${response.statusCode}');
      return jsonDecode(response.body);
    } catch (e) {
      print('❌ [$method] $path Error: $e');
      return {'message': 'Connection error', 'error': e.toString()};
    }
  }

  // --- AUTH ENDPOINTS ---
  static Future<Map<String, dynamic>> login(String identifier, String password) => 
      _sendRequest('POST', '/auth/login', body: {'identifier': identifier, 'password': password});

  static Future<Map<String, dynamic>> signup(Map<String, dynamic> data) => 
      _sendRequest('POST', '/auth/signup', body: data);

  static Future<Map<String, dynamic>> signupInitial(String name, String email, String phone, String password) =>
      _sendRequest('POST', '/auth/signup-initial', body: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
      });

  static Future<Map<String, dynamic>> verifyOtp(String phone, String otp) =>
      _sendRequest('POST', '/auth/verify-otp', body: {
        'phone': phone,
        'otp': otp,
      });

  static Future<Map<String, dynamic>> getProfile(String token) => 
      _sendRequest('GET', '/auth/me', token: token);

  static Future<Map<String, dynamic>> logout(String token) => 
      _sendRequest('POST', '/auth/logout', token: token);

  // --- CLIENT ENDPOINTS ---
  static Future<Map<String, dynamic>> createClient(String token, Map<String, dynamic> data) => 
      _sendRequest('POST', '/clients/create', token: token, body: data);

  static Future<List<dynamic>> getAllClients(String token) async {
    final res = await _sendRequest('GET', '/clients/all', token: token);
    final data = res['clients'] ?? res['data'] ?? [];
    return data is List ? List<dynamic>.from(data) : [];
  }

  static Future<Map<String, dynamic>> updateClient(String token, String id, Map<String, dynamic> data) => 
      _sendRequest('PUT', '/clients/id/$id', token: token, body: data);

  static Future<Map<String, dynamic>> deleteClient(String token, String id) => 
      _sendRequest('DELETE', '/clients/id/$id', token: token);

  // --- SCHEDULE ENDPOINTS ---
  static Future<Map<String, dynamic>> bookSchedule(String token, List<String> dates, String timeSlot) => 
      _sendRequest('POST', '/schedules/book', token: token, body: {'dates': dates, 'time_slot': timeSlot});

  static Future<List<dynamic>> getMySchedules(String token) async {
    final res = await _sendRequest('GET', '/schedules/my-schedules', token: token);
    final data = res['schedules'] ?? res['data'] ?? [];
    return data is List ? List<dynamic>.from(data) : [];
  }

  static Future<Map<String, dynamic>> deleteSchedule(String token, String id) => 
      _sendRequest('DELETE', '/schedules/id/$id', token: token);

  // --- ENQUIRY ENDPOINTS ---
  static Future<Map<String, dynamic>> submitEnquiry(String token, Map<String, dynamic> data) => 
      _sendRequest('POST', '/student/enquiry', token: token, body: data);

  static Future<List<dynamic>> getAllEnquiries(String token) async {
    final res = await _sendRequest('GET', '/student/enquiries', token: token);
    final data = res['enquiries'] ?? res['data'] ?? [];
    return data is List ? List<dynamic>.from(data) : [];
  }

  // --- USER MANAGEMENT ENDPOINTS ---
  static Future<List<dynamic>> getAllUsers(String token) async {
    final res = await _sendRequest('GET', '/users/all', token: token);
    final data = res['users'] ?? res['data'] ?? [];
    return data is List ? List<dynamic>.from(data) : [];
  }

  static Future<Map<String, dynamic>> updateUser(String token, String id, Map<String, dynamic> data) => 
      _sendRequest('PUT', '/users/id/$id', token: token, body: data);
}
