import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/borrow.dart';
import 'borrow_detail_screen.dart';

class MyBorrowHistoryScreen extends StatefulWidget {
  final int? userId;

  MyBorrowHistoryScreen({this.userId});

  @override
  _MyBorrowHistoryScreenState createState() => _MyBorrowHistoryScreenState();
}

class _MyBorrowHistoryScreenState extends State<MyBorrowHistoryScreen> {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  List<Borrow> _borrows = [];
  bool _isLoading = false;
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadUserIdAndBorrows();
  }

  void _loadUserIdAndBorrows() async {
    if (widget.userId != null) {
      _currentUserId = widget.userId;
      _loadBorrows();
    } else {
      final userId = await _authService.getUserId();
      setState(() => _currentUserId = userId);
      _loadBorrows();
    }
  }

  void _loadBorrows() async {
    if (_currentUserId == null) return;

    setState(() => _isLoading = true);

    try {
      final response = await _apiService.get('/borrows/users/$_currentUserId');

      if (response['success']) {
        final List<dynamic> borrowsJson = response['data']['borrows'];
        setState(() {
          _borrows = borrowsJson.map((json) => Borrow.fromJson(json)).toList();
          _borrows.sort((a, b) => b.borrowDate.compareTo(a.borrowDate));
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: ${e.toString()}')),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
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

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lịch Sử Mượn Sách'),
        backgroundColor: Colors.purple,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _borrows.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Chưa có lịch sử mượn sách',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async => _loadBorrows(),
                  child: ListView.builder(
                    itemCount: _borrows.length,
                    itemBuilder: (context, index) {
                      final borrow = _borrows[index];
                      final statusColor = _getStatusColor(borrow.status);

                      return Card(
                        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: statusColor,
                            child: Icon(Icons.book, color: Colors.white),
                          ),
                          title: Text(
                            borrow.book.title,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 4),
                              Text('Tác giả: ${borrow.book.author}'),
                              Text('Ngày mượn: ${borrow.borrowDate}'),
                              Text('Hạn trả: ${borrow.dueDate}'),
                              if (borrow.returnDate != null)
                                Text('Ngày trả: ${borrow.returnDate}'),
                              SizedBox(height: 4),
                                Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Color.fromRGBO(
                                    statusColor.red,
                                    statusColor.green,
                                    statusColor.blue,
                                    0.2,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _getStatusText(borrow.status),
                                  style: TextStyle(
                                    color: statusColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          trailing: Icon(Icons.arrow_forward_ios),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BorrowDetailScreen(borrowId: borrow.id),
                              ),
                            ).then((_) => _loadBorrows());
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

