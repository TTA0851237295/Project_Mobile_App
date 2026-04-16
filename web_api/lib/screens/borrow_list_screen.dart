import 'package:flutter/material.dart';
import '../models/borrow.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'package:intl/intl.dart';
import 'create_borrow_screen.dart';
import 'borrow_detail_screen.dart';

class BorrowListScreen extends StatefulWidget {
  @override
  _BorrowListScreenState createState() => _BorrowListScreenState();
}

class _BorrowListScreenState extends State<BorrowListScreen> {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  Future<List<Borrow>>? _borrowsFuture;
  String? _role;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final role = await _authService.getRole();
    final userId = await _authService.getUserId();

    setState(() {
      _role = role;
      _userId = userId;
      // Admin: xem tất cả phiếu mượn
      // User: chỉ xem phiếu mượn của mình
      if (role == 'ADMIN' || role == 'admin') {
        _borrowsFuture = _apiService.getAllBorrows();
      } else if (userId != null) {
        _borrowsFuture = _apiService.getBorrowsByUserId(userId);
      } else {
        _borrowsFuture = Future.value([]);
      }
    });
  }

  String _getScreenTitle() {
    if (_role == 'ADMIN' || _role == 'admin') {
      return 'Tất Cả Phiếu Mượn (Admin)';
    } else {
      return 'Lịch Sử Mượn Sách Của Tôi';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getScreenTitle()),
        backgroundColor: Colors.green,
      ),
      body: _borrowsFuture == null
          ? Center(child: CircularProgressIndicator())
          : FutureBuilder<List<Borrow>>(
        future: _borrowsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 60, color: Colors.red),
                  SizedBox(height: 16),
                  Text('Lỗi: ${snapshot.error}'),
                  ElevatedButton(
                    onPressed: _loadData,
                    child: Text('Thử lại'),
                  ),
                ],
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_outlined, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Chưa có phiếu mượn nào'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(8),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final borrow = snapshot.data![index];
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(borrow.status),
                    child: Icon(
                      _getStatusIcon(borrow.status),
                      color: Colors.white,
                    ),
                  ),
                  title: Text('Phiếu #${borrow.id}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_role == 'ADMIN' || _role == 'admin')
                        Text('Người mượn: ${borrow.user.fullName}'),
                      Text('Sách: ${borrow.book.title}'),
                      Text('Ngày mượn: ${_formatDate(borrow.borrowDate)}'),
                      Text('Hạn trả: ${_formatDate(borrow.dueDate)}'),
                      if (borrow.returnDate != null)
                        Text('Ngày trả: ${_formatDate(borrow.returnDate!)}'),
                      Text(
                        'Trạng thái: ${_getStatusText(borrow.status)}',
                        style: TextStyle(
                          color: _getStatusColor(borrow.status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  trailing: borrow.status == 'borrowed' &&
                      (borrow.user.id == _userId || _role == 'ADMIN' || _role == 'admin')
                      ? IconButton(
                    icon: Icon(Icons.assignment_return, color: Colors.green),
                    onPressed: () => _returnBook(borrow.id),
                  )
                      : null,
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BorrowDetailScreen(borrowId: borrow.id),
                      ),
                    );
                    if (result == true) {
                      _loadData();
                    }
                  },
                ),
              );
            },
          );
        },
      ),
      // Chỉ admin mới có nút tạo phiếu mượn (user mượn từ book detail)
      floatingActionButton: (_role?.toLowerCase() == 'admin')
          ? FloatingActionButton(
              onPressed: _createBorrow,
              child: Icon(Icons.add),
              backgroundColor: Colors.green,
              tooltip: 'Tạo phiếu mượn (Admin)',
            )
          : null,
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'borrowed':
        return Colors.blue;
      case 'returned':
        return Colors.green;
      case 'overdue':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.pending;
      case 'borrowed':
        return Icons.book;
      case 'returned':
        return Icons.check_circle;
      case 'overdue':
        return Icons.warning;
      default:
        return Icons.help;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'Chờ xử lý';
      case 'borrowed':
        return 'Đang mượn';
      case 'returned':
        return 'Đã trả';
      case 'overdue':
        return 'Quá hạn';
      default:
        return status;
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  void _createBorrow() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CreateBorrowScreen()),
    );

    if (result == true) {
      _loadData();
    }
  }


  void _returnBook(int borrowId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Xác nhận trả sách'),
        content: Text('Bạn có chắc muốn trả sách này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Trả sách', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _apiService.returnBook(borrowId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã trả sách thành công')),
        );
        _loadData();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }
}

