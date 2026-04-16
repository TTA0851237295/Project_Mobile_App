import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/borrow.dart';
import 'borrow_detail_screen.dart';

class ActiveBorrowsScreen extends StatefulWidget {
  @override
  _ActiveBorrowsScreenState createState() => _ActiveBorrowsScreenState();
}

class _ActiveBorrowsScreenState extends State<ActiveBorrowsScreen> {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();

  List<Borrow> _activeBorrows = [];
  bool _isLoading = false;
  String? _statusFilter;
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
    _loadActiveBorrows();
  }

  void _loadUserRole() async {
    final role = await _authService.getRole();
    setState(() => _userRole = role);
  }

  void _loadActiveBorrows() async {
    setState(() => _isLoading = true);

    try {
      Map<String, dynamic> params = {};
      if (_statusFilter != null) {
        params['status'] = _statusFilter;
      }

      final response = await _apiService.get('/borrows/active', queryParams: params);

      if (response['success']) {
        final List<dynamic> borrowsJson = response['data']['borrows'];
        setState(() {
          _activeBorrows = borrowsJson.map((json) => Borrow.fromJson(json)).toList();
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

  void _returnBook(int borrowId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Xác nhận'),
        content: Text('Bạn có chắc muốn trả sách này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Trả sách'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final response = await _apiService.put('/borrows/$borrowId/return', {});

      if (response['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Trả sách thành công')),
        );
        _loadActiveBorrows();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sách Đang Mượn'),
        backgroundColor: Colors.green,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() => _statusFilter = value == 'all' ? null : value);
              _loadActiveBorrows();
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'all', child: Text('Tất cả')),
              PopupMenuItem(value: 'borrowed', child: Text('Đang mượn')),
              PopupMenuItem(value: 'overdue', child: Text('Quá hạn')),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _activeBorrows.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.assignment_outlined, size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Không có sách đang mượn',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async => _loadActiveBorrows(),
                  child: ListView.builder(
                    itemCount: _activeBorrows.length,
                    itemBuilder: (context, index) {
                      final borrow = _activeBorrows[index];
                      final isOverdue = borrow.isOverdue ?? false;

                      return Card(
                        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        elevation: isOverdue ? 4 : 2,
                        color: isOverdue ? Colors.red.shade50 : null,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isOverdue ? Colors.red : Colors.green,
                            child: Icon(
                              isOverdue ? Icons.warning : Icons.book,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            borrow.book.title,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: 4),
                              if (_userRole?.toLowerCase() == 'admin')
                                Text('Người mượn: ${borrow.user.fullName}'),
                              Text('Ngày mượn: ${borrow.borrowDate}'),
                              Text('Hạn trả: ${borrow.dueDate}'),
                              if (isOverdue)
                                Text(
                                  'QUÁ HẠN ${borrow.daysOverdue} NGÀY',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              else
                                Text(
                                  'Còn ${borrow.daysRemaining} ngày',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.assignment_return, color: Colors.blue),
                                onPressed: () => _returnBook(borrow.id),
                                tooltip: 'Trả sách',
                              ),
                              Icon(Icons.arrow_forward_ios),
                            ],
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BorrowDetailScreen(borrowId: borrow.id),
                            ),
                          ).then((_) => _loadActiveBorrows()),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

