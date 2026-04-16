import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class BorrowDetailScreen extends StatefulWidget {
  final int borrowId;

  BorrowDetailScreen({required this.borrowId});

  @override
  _BorrowDetailScreenState createState() => _BorrowDetailScreenState();
}

class _BorrowDetailScreenState extends State<BorrowDetailScreen> {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  Map<String, dynamic>? _borrow;
  bool _isLoading = true;
  String? _role;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final role = await _authService.getRole();
      final response = await _apiService.get('/api/borrows/${widget.borrowId}');

      if (response['success'] == true) {
        setState(() {
          _borrow = response['data'];
          _role = role;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: ${e.toString()}'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _returnBook() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Xác nhận trả sách'),
        content: Text('Bạn có chắc chắn muốn trả sách này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text('Trả sách'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _apiService.put('/api/borrows/${widget.borrowId}/return', {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Trả sách thành công'), backgroundColor: Colors.green),
        );
        _loadData();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'borrowed':
        return Colors.blue;
      case 'returned':
        return Colors.green;
      case 'overdue':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String? status) {
    switch (status?.toLowerCase()) {
      case 'borrowed':
        return 'Đang mượn';
      case 'returned':
        return 'Đã trả';
      case 'overdue':
        return 'Quá hạn';
      case 'pending':
        return 'Chờ xử lý';
      default:
        return status ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final canReturn = _borrow != null &&
        (_borrow!['status']?.toLowerCase() == 'borrowed' ||
            _borrow!['status']?.toLowerCase() == 'overdue');

    return Scaffold(
      appBar: AppBar(
        title: Text('Chi Tiết Mượn Sách'),
        backgroundColor: Colors.green,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _borrow == null
              ? Center(child: Text('Không tìm thấy thông tin mượn sách'))
              : SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        elevation: 4,
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Center(
                                child: Icon(Icons.assignment, size: 80, color: Colors.green),
                              ),
                              SizedBox(height: 16),
                              Center(
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(_borrow!['status']),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _getStatusText(_borrow!['status']),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ),
                              Divider(height: 24),
                              Text(
                                'Thông tin người mượn',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 8),
                              _buildInfoRow('Họ tên', _borrow!['user']?['fullName'] ?? ''),
                              _buildInfoRow('Email', _borrow!['user']?['email'] ?? ''),
                              _buildInfoRow('SĐT', _borrow!['user']?['phoneNumber'] ?? ''),
                              Divider(height: 24),
                              Text(
                                'Thông tin sách',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 8),
                              _buildInfoRow('Tên sách', _borrow!['book']?['title'] ?? ''),
                              _buildInfoRow('Tác giả', _borrow!['book']?['author'] ?? ''),
                              _buildInfoRow('ISBN', _borrow!['book']?['isbn'] ?? ''),
                              _buildInfoRow('Thể loại', _borrow!['book']?['category'] ?? ''),
                              Divider(height: 24),
                              Text(
                                'Thông tin mượn',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 8),
                              _buildInfoRow('Ngày mượn', _borrow!['borrowDate'] ?? ''),
                              _buildInfoRow('Ngày hẹn trả', _borrow!['dueDate'] ?? ''),
                              if (_borrow!['returnDate'] != null)
                                _buildInfoRow('Ngày trả', _borrow!['returnDate'] ?? ''),
                              if (_borrow!['notes'] != null && _borrow!['notes'].toString().isNotEmpty)
                                _buildInfoRow('Ghi chú', _borrow!['notes'] ?? ''),
                            ],
                          ),
                        ),
                      ),
                      if (canReturn) ...[
                        SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: Icon(Icons.check_circle),
                            label: Text('Trả Sách', style: TextStyle(fontSize: 18)),
                            onPressed: _returnBook,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label + ':',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

