import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';
import '../models/user.dart';
import '../models/borrow.dart';
import '../config/api_config.dart';
import 'auth_service.dart';

class ApiService {
  static String get baseUrl => ApiConfig.baseUrl;
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Helper method để xử lý lỗi kết nối
  Future<T> _handleRequest<T>(Future<http.Response> Function() request, T Function(http.Response) onSuccess) async {
    try {
      final response = await request().timeout(Duration(seconds: 10));
      return onSuccess(response);
    } catch (e) {
      if (e.toString().contains('TimeoutException') || e.toString().contains('SocketException')) {
        throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra:\n1. Backend đang chạy\n2. URL đúng (hiện tại: $baseUrl)');
      }
      rethrow;
    }
  }

  // ========== GENERIC HTTP METHODS ==========
  Future<Map<String, dynamic>> get(String endpoint, {Map<String, dynamic>? queryParams}) async {
    Uri uri = Uri.parse('$baseUrl$endpoint');

    if (queryParams != null && queryParams.isNotEmpty) {
      uri = uri.replace(queryParameters: queryParams.map((key, value) => MapEntry(key, value.toString())));
    }

    return _handleRequest(
      () async => await http.get(uri, headers: await _getHeaders()),
      (response) {
        if (response.statusCode == 200) {
          return json.decode(utf8.decode(response.bodyBytes));
        }
        throw Exception('GET request failed: ${response.statusCode} - ${response.body}');
      },
    );
  }

  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    return _handleRequest(
      () async => await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _getHeaders(),
        body: json.encode(data),
      ),
      (response) {
        if (response.statusCode == 200 || response.statusCode == 201) {
          return json.decode(utf8.decode(response.bodyBytes));
        }
        throw Exception('POST request failed: ${response.statusCode} - ${response.body}');
      },
    );
  }

  Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> data) async {
    return _handleRequest(
      () async => await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _getHeaders(),
        body: json.encode(data),
      ),
      (response) {
        if (response.statusCode == 200) {
          return json.decode(utf8.decode(response.bodyBytes));
        }
        throw Exception('PUT request failed: ${response.statusCode} - ${response.body}');
      },
    );
  }

  Future<Map<String, dynamic>> delete(String endpoint) async {
    return _handleRequest(
      () async => await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _getHeaders(),
      ),
      (response) {
        if (response.statusCode == 200) {
          return json.decode(utf8.decode(response.bodyBytes));
        }
        throw Exception('DELETE request failed: ${response.statusCode} - ${response.body}');
      },
    );
  }


  // ========== BOOKS ==========
  Future<List<Book>> getAllBooks() async {
    return _handleRequest(
      () async => await http.get(
        Uri.parse('$baseUrl/books'),
        headers: await _getHeaders(),
      ),
      (response) {
        if (response.statusCode == 200) {
          final responseData = json.decode(utf8.decode(response.bodyBytes));
          // API trả về: { success, message, data: { books: [...], pagination: {...} } }
          if (responseData['data'] != null && responseData['data']['books'] != null) {
            List<dynamic> booksData = responseData['data']['books'];
            return booksData.map((json) => Book.fromJson(json)).toList();
          }
          throw Exception('Response không có data.books');
        }
        throw Exception('Không thể tải danh sách sách: ${response.statusCode}');
      },
    );
  }

  Future<Book> getBookById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/books/$id'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(utf8.decode(response.bodyBytes));
      // API trả về: { success, message, data: { book object } }
      if (responseData['data'] != null) {
        return Book.fromJson(responseData['data']);
      }
      throw Exception('Response không có data');
    }
    throw Exception('Không thể tải thông tin sách');
  }

  Future<Book> createBook(Book book) async {
    final response = await http.post(
      Uri.parse('$baseUrl/books'),
      headers: await _getHeaders(),
      body: json.encode(book.toJson()),
    );

    if (response.statusCode == 201) {
      final responseData = json.decode(utf8.decode(response.bodyBytes));
      if (responseData['data'] != null) {
        return Book.fromJson(responseData['data']);
      }
      throw Exception('Response không có data');
    }
    throw Exception('Không thể tạo sách: ${response.body}');
  }

  Future<Book> updateBook(int id, Book book) async {
    final response = await http.put(
      Uri.parse('$baseUrl/books/$id'),
      headers: await _getHeaders(),
      body: json.encode(book.toJson()),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(utf8.decode(response.bodyBytes));
      if (responseData['data'] != null) {
        return Book.fromJson(responseData['data']);
      }
      throw Exception('Response không có data');
    }
    throw Exception('Không thể cập nhật sách: ${response.body}');
  }

  Future<void> deleteBook(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/books/$id'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Không thể xóa sách: ${response.body}');
    }
  }

  // ========== USERS ==========
  Future<List<User>> getAllUsers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/users'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(utf8.decode(response.bodyBytes));
      // API trả về: { success, message, data: { users: [...], pagination: {...} } }
      if (responseData['data'] != null && responseData['data']['users'] != null) {
        List<dynamic> usersData = responseData['data']['users'];
        return usersData.map((json) => User.fromJson(json)).toList();
      }
      throw Exception('Response không có data.users');
    }
    throw Exception('Không thể tải danh sách người dùng');
  }

  Future<User> getUserById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/users/$id'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(utf8.decode(response.bodyBytes));
      if (responseData['data'] != null) {
        return User.fromJson(responseData['data']);
      }
      throw Exception('Response không có data');
    }
    throw Exception('Không thể tải thông tin người dùng');
  }

  Future<User> updateUser(int id, User user) async {
    final response = await http.put(
      Uri.parse('$baseUrl/users/$id'),
      headers: await _getHeaders(),
      body: json.encode(user.toJson()),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(utf8.decode(response.bodyBytes));
      if (responseData['data'] != null) {
        return User.fromJson(responseData['data']);
      }
      throw Exception('Response không có data');
    }
    throw Exception('Không thể cập nhật người dùng: ${response.body}');
  }

  Future<void> deleteUser(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/users/$id'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Không thể xóa người dùng: ${response.body}');
    }
  }

  // ========== BORROWS ==========
  Future<Borrow> createBorrow(int bookId, String dueDate, String? notes) async {
    try {
      // Tính daysToBorrow từ dueDate
      int daysToBorrow = 7; // default
      try {
        final dueDateParsed = DateTime.parse(dueDate);
        final today = DateTime.now();
        final difference = dueDateParsed.difference(today).inDays;
        if (difference > 0) {
          daysToBorrow = difference;
        }
      } catch (e) {
        print('⚠️ Cannot parse dueDate, using default 7 days');
      }

      final requestBody = {
        'bookId': bookId,
        'daysToBorrow': daysToBorrow,
        'dueDate': dueDate,
        if (notes != null) 'notes': notes,
      };

      print('🔵 Creating borrow request...');
      print('🔵 URL: $baseUrl/borrows');
      print('🔵 Request body: $requestBody');

      final response = await http.post(
        Uri.parse('$baseUrl/borrows'),
        headers: await _getHeaders(),
        body: json.encode(requestBody),
      ).timeout(Duration(seconds: 10));

      print('🔵 Response status: ${response.statusCode}');
      print('🔵 Response body: ${response.body}');

      if (response.statusCode == 201) {
        final responseData = json.decode(utf8.decode(response.bodyBytes));
        if (responseData['data'] != null) {
          print('✅ Borrow created successfully');
          return Borrow.fromJson(responseData['data']);
        }
        throw Exception('Response không có data');
      }

      // Try to parse error message from response
      try {
        final errorData = json.decode(utf8.decode(response.bodyBytes));
        final errorMessage = errorData['message'] ?? response.body;
        throw Exception(errorMessage);
      } catch (e) {
        throw Exception('Không thể mượn sách (Status: ${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      print('❌ Error creating borrow: $e');
      if (e.toString().contains('TimeoutException') || e.toString().contains('SocketException')) {
        throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra backend đang chạy.');
      }
      rethrow;
    }
  }

  Future<List<Borrow>> getBorrowsByUserId(int userId) async {
    try {
      print('🔵 Đang lấy danh sách mượn của user $userId...');
      final response = await http.get(
        Uri.parse('$baseUrl/borrows?userId=$userId'),
        headers: await _getHeaders(),
      ).timeout(Duration(seconds: 10));

      print('🔵 Response status: ${response.statusCode}');
      print('🔵 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(utf8.decode(response.bodyBytes));
        // API trả về: { success, message, data: { borrows: [...], pagination: {...} } }
        if (responseData['data'] != null) {
          if (responseData['data']['borrows'] != null) {
            List<dynamic> borrowsData = responseData['data']['borrows'];
            print('✅ Tìm thấy ${borrowsData.length} phiếu mượn');
            return borrowsData.map((json) => Borrow.fromJson(json)).toList();
          }
          // Trường hợp data không có borrows, trả về empty list
          print('⚠️ Data không có borrows field, trả về empty list');
          return [];
        }
        throw Exception('Response không có data');
      }
      throw Exception('Không thể tải lịch sử mượn: ${response.body}');
    } catch (e) {
      print('❌ Lỗi getBorrowsByUserId: $e');
      if (e.toString().contains('TimeoutException') || e.toString().contains('SocketException')) {
        throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra backend đang chạy.');
      }
      rethrow;
    }
  }

  Future<List<Borrow>> getBorrowsByBookId(int bookId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/borrows/books/$bookId'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final responseData = json.decode(utf8.decode(response.bodyBytes));
      if (responseData['data'] != null && responseData['data']['borrows'] != null) {
        List<dynamic> borrowsData = responseData['data']['borrows'];
        return borrowsData.map((json) => Borrow.fromJson(json)).toList();
      }
      throw Exception('Response không có data.borrows');
    }
    throw Exception('Không thể tải lịch sử mượn của sách');
  }

  Future<List<Borrow>> getAllBorrows() async {
    try {
      print('🔵 Đang lấy tất cả phiếu mượn...');
      final response = await http.get(
        Uri.parse('$baseUrl/borrows'),
        headers: await _getHeaders(),
      ).timeout(Duration(seconds: 10));

      print('🔵 Response status: ${response.statusCode}');
      print('🔵 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(utf8.decode(response.bodyBytes));
        if (responseData['data'] != null) {
          if (responseData['data']['borrows'] != null) {
            List<dynamic> borrowsData = responseData['data']['borrows'];
            print('✅ Tìm thấy ${borrowsData.length} phiếu mượn');
            return borrowsData.map((json) => Borrow.fromJson(json)).toList();
          }
          // Trường hợp data không có borrows, trả về empty list
          print('⚠️ Data không có borrows field, trả về empty list');
          return [];
        }
        throw Exception('Response không có data');
      }
      throw Exception('Không thể tải danh sách phiếu mượn: ${response.body}');
    } catch (e) {
      print('❌ Lỗi getAllBorrows: $e');
      if (e.toString().contains('TimeoutException') || e.toString().contains('SocketException')) {
        throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra backend đang chạy.');
      }
      rethrow;
    }
  }

  Future<Borrow> returnBook(int borrowId) async {
    try {
      print('🔵 Returning book for borrow $borrowId...');

      final response = await http.put(
        Uri.parse('$baseUrl/borrows/$borrowId/return'),
        headers: await _getHeaders(),
      ).timeout(Duration(seconds: 10));

      print('🔵 Response status: ${response.statusCode}');
      print('🔵 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(utf8.decode(response.bodyBytes));
        if (responseData['data'] != null) {
          print('✅ Book returned successfully');
          return Borrow.fromJson(responseData['data']);
        }
        throw Exception('Response không có data');
      }

      // Try to parse error message from response
      try {
        final errorData = json.decode(utf8.decode(response.bodyBytes));
        final errorMessage = errorData['message'] ?? response.body;
        throw Exception(errorMessage);
      } catch (e) {
        throw Exception('Không thể trả sách (Status: ${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      print('❌ Error returning book: $e');
      if (e.toString().contains('TimeoutException') || e.toString().contains('SocketException')) {
        throw Exception('Không thể kết nối đến server. Vui lòng kiểm tra backend đang chạy.');
      }
      rethrow;
    }
  }
}


