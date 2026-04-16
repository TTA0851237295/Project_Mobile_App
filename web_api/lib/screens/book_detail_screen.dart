import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../models/book.dart';
import '../models/borrow.dart';
import 'book_form_screen.dart';
import 'package:intl/intl.dart';

class BookDetailScreen extends StatefulWidget {
  final int bookId;

  BookDetailScreen({required this.bookId});

  @override
  _BookDetailScreenState createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  Book? _book;
  bool _isLoading = true;
  String? _role;
  List<Borrow> _borrowHistory = [];
  bool _isLoadingHistory = false;
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
    _loadBorrowHistory();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final role = await _authService.getRole();
      final book = await _apiService.getBookById(widget.bookId);

      setState(() {
        _book = book;
        _role = role;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _loadBorrowHistory() async {
    setState(() => _isLoadingHistory = true);
    try {
      final history = await _apiService.getBorrowsByBookId(widget.bookId);
      setState(() {
        _borrowHistory = history;
        _isLoadingHistory = false;
      });
    } catch (e) {
      setState(() => _isLoadingHistory = false);
      // Không hiển thị lỗi vì đây là chức năng phụ
    }
  }

  Future<void> _deleteBook() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Xác nhận xóa'),
        content: Text('Bạn có chắc chắn muốn xóa sách này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _apiService.deleteBook(widget.bookId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Xóa sách thành công'), backgroundColor: Colors.green),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi: ${e.toString()}'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _role?.toLowerCase() == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: Text('Chi Tiết Sách'),
        backgroundColor: Colors.blue,
        actions: [
          if (isAdmin && _book != null) ...[
            IconButton(
              icon: Icon(Icons.edit),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BookFormScreen(book: _book),
                  ),
                );
                if (result == true) _loadData();
              },
            ),
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: _deleteBook,
            ),
          ],
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _book == null
              ? Center(child: Text('Không tìm thấy sách'))
              : Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      labelColor: Colors.blue,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: Colors.blue,
                      tabs: [
                        Tab(icon: Icon(Icons.info), text: 'Thông tin'),
                        Tab(icon: Icon(Icons.history), text: 'Lịch sử mượn'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildBookInfoTab(),
                          _buildBorrowHistoryTab(),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildBookInfoTab() {
    return SingleChildScrollView(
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
                    child: Icon(Icons.book, size: 80, color: Colors.blue),
                  ),
                  SizedBox(height: 16),
                  Text(
                    _book!.title,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Divider(height: 24),
                  _buildInfoRow('Tác giả', _book!.author),
                  _buildInfoRow('ISBN', _book!.isbn),
                  _buildInfoRow('Thể loại', _book!.category ?? ''),
                  _buildInfoRow('Nhà xuất bản', _book!.publisher ?? ''),
                  _buildInfoRow('Năm xuất bản', _book!.publishedYear?.toString() ?? ''),
                  _buildInfoRow('Tổng số', _book!.totalCopies.toString()),
                  _buildInfoRow(
                    'Còn lại',
                    _book!.availableCopies.toString(),
                    color: _book!.availableCopies > 0 ? Colors.green : Colors.red,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 16),
          Card(
            elevation: 4,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mô tả',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    _book!.description ?? 'Không có mô tả',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          if (_book!.availableCopies > 0) ...[
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(Icons.assignment),
                label: Text('Mượn Sách', style: TextStyle(fontSize: 18)),
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/create_borrow',
                    arguments: _book!.id,
                  ).then((_) {
                    _loadData();
                    _loadBorrowHistory();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBorrowHistoryTab() {
    if (_isLoadingHistory) {
      return Center(child: CircularProgressIndicator());
    }

    if (_borrowHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Chưa có lịch sử mượn',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBorrowHistory,
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: _borrowHistory.length,
        itemBuilder: (context, index) {
          final borrow = _borrowHistory[index];
          final isReturned = borrow.status.toLowerCase() == 'returned';

          return Card(
            margin: EdgeInsets.only(bottom: 12),
            elevation: 2,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isReturned ? Colors.green : Colors.orange,
                child: Icon(
                  isReturned ? Icons.check_circle : Icons.book,
                  color: Colors.white,
                ),
              ),
              title: Text(
                borrow.user.fullName,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 4),
                  Text('📧 ${borrow.user.email}'),
                  Text('📅 Mượn: ${_formatDate(borrow.borrowDate)}'),
                  Text('📅 Hẹn trả: ${_formatDate(borrow.dueDate)}'),
                  if (borrow.returnDate != null)
                    Text('✅ Đã trả: ${_formatDate(borrow.returnDate!)}'),
                  Text(
                    '🔖 ${_getStatusText(borrow.status)}',
                    style: TextStyle(
                      color: _getStatusColor(borrow.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              trailing: Icon(
                isReturned ? Icons.done_all : Icons.pending_outlined,
                color: isReturned ? Colors.green : Colors.orange,
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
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

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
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

  Widget _buildInfoRow(String label, String value, {Color? color}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 16, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

