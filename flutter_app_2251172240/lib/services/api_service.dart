import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/api_response.dart';
import '../models/user_model.dart';
import '../models/menu_item_model.dart';

class ApiService {
  // For real Android device, use your computer's actual IP address
  // Make sure your phone and computer are on the same WiFi network
  static const String baseUrl = 'http://10.57.76.102:8080';

  static String? _token;

  // Get token from SharedPreferences
  static Future<String?> getToken() async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    return _token;
  }

  // Save token to SharedPreferences
  static Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  // Clear token
  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  // Get headers with optional authorization
  static Future<Map<String, String>> _getHeaders({bool withAuth = false}) async {
    Map<String, String> headers = {
      'Content-Type': 'application/json',
    };
    if (withAuth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // Login API
  static Future<ApiResponse<LoginResponse>> login(
      String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final jsonData = jsonDecode(response.body);
      final apiResponse = ApiResponse<LoginResponse>.fromJson(
        jsonData,
        (data) => LoginResponse.fromJson(data),
      );

      if (apiResponse.success && apiResponse.data != null) {
        await saveToken(apiResponse.data!.token);
      }

      return apiResponse;
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Connection error: $e',
        data: null,
      );
    }
  }

  // Get Menu Items API
  static Future<ApiResponse<MenuItemsResponse>> getMenuItems({
    int page = 0,
    int limit = 10,
    String? search,
    String? category,
    bool? vegetarianOnly,
    bool? spicyOnly,
    bool? availableOnly,
  }) async {
    try {
      Map<String, String> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (vegetarianOnly == true) {
        queryParams['vegetarian_only'] = 'true';
      }
      if (spicyOnly == true) {
        queryParams['spicy_only'] = 'true';
      }
      if (availableOnly == true) {
        queryParams['available_only'] = 'true';
      }

      final uri = Uri.parse('$baseUrl/api/menu-items')
          .replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await _getHeaders(),
      );

      final jsonData = jsonDecode(response.body);
      return ApiResponse<MenuItemsResponse>.fromJson(
        jsonData,
        (data) => MenuItemsResponse.fromJson(data),
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Connection error: $e',
        data: null,
      );
    }
  }

  // Get Menu Item by ID
  static Future<ApiResponse<MenuItem>> getMenuItemById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/menu-items/$id'),
        headers: await _getHeaders(),
      );

      final jsonData = jsonDecode(response.body);
      return ApiResponse<MenuItem>.fromJson(
        jsonData,
        (data) => MenuItem.fromJson(data),
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Connection error: $e',
        data: null,
      );
    }
  }
}

