import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class AuthService {
  static String get baseUrl => ApiConfig.baseUrl;

  // Thay localhost bằng IP máy nếu chạy trên thiết bị thực
  // Ví dụ: 'http://192.168.1.100:8080/api'

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? phoneNumber,
    String? address,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode({
          'email': email,
          'password': password,
          'fullName': fullName,
          'phoneNumber': phoneNumber,
          'address': address,
          'role': role, // Gửi role đúng định dạng UPPERCASE
        }),
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 201) {
        return json.decode(utf8.decode(response.bodyBytes));
      } else {
        throw Exception('Đăng ký thất bại: ${response.body}');
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException') || e.toString().contains('SocketException')) {
        throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra:\n1. Backend đang chạy\n2. URL đúng (hiện tại: $baseUrl)\n3. Kết nối mạng');
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print('🔵 Đang đăng nhập với URL: $baseUrl/auth/login');
      print('🔵 Email: $email');

      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      ).timeout(Duration(seconds: 10));

      print('🔵 Response status: ${response.statusCode}');
      print('🔵 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(utf8.decode(response.bodyBytes));
        print('🔵 Parsed response: $responseData');

        // Xử lý response linh hoạt
        String? token;
        Map<String, dynamic>? user;

        // Kiểm tra cấu trúc response theo API doc: { success, message, data: { token, type, user } }
        if (responseData['data'] != null) {
          final data = responseData['data'];
          token = data['token']?.toString();
          user = data['user'] as Map<String, dynamic>?;
        }
        // Fallback: token và user có thể ở cấp root
        else if (responseData['token'] != null) {
          token = responseData['token']?.toString();
          user = responseData['user'] as Map<String, dynamic>?;
        }

        print('🔵 Token: ${token != null ? "Có (${token.substring(0, 20)}...)" : "Không có"}');
        print('🔵 User: $user');

        // Kiểm tra token
        if (token == null || token.isEmpty) {
          print('❌ Lỗi: Token không có trong response');
          print('❌ Response structure: ${responseData.keys.toList()}');
          throw Exception('Server không trả về token. Vui lòng kiểm tra backend.');
        }

        // Lưu token
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);

        // Lưu user info (nếu có)
        if (user != null) {
          await prefs.setString('userId', user['id']?.toString() ?? '');
          await prefs.setString('email', user['email']?.toString() ?? email);
          await prefs.setString('fullName', user['fullName']?.toString() ?? '');
          await prefs.setString('role', user['role']?.toString() ?? 'student'); // Lưu lowercase

          print('✅ Đăng nhập thành công!');
          print('   - UserId: ${user['id']}');
          print('   - Email: ${user['email']}');
          print('   - Role: ${user['role']}');
        } else {
          // Nếu không có user info, chỉ lưu email
          await prefs.setString('email', email);
          await prefs.setString('role', 'student'); // Lưu lowercase

          print('✅ Đăng nhập thành công (không có thông tin user chi tiết)!');
          print('   - Email: $email');
        }

        return responseData;
      } else if (response.statusCode == 401) {
        throw Exception('Email hoặc mật khẩu không đúng');
      } else {
        throw Exception('Đăng nhập thất bại: ${response.body}');
      }
    } catch (e) {
      print('❌ Lỗi đăng nhập: $e');
      if (e.toString().contains('TimeoutException') || e.toString().contains('SocketException')) {
        throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra:\n1. Backend đang chạy\n2. URL đúng (hiện tại: $baseUrl)\n3. Kết nối mạng');
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('role');
  }

  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    final userIdStr = prefs.getString('userId');
    return userIdStr != null ? int.parse(userIdStr) : null;
  }
}