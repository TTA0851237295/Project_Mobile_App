import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'book_form_screen.dart';
import 'book_detail_screen.dart';

class BookListScreen extends StatefulWidget {
  @override
  _BookListScreenState createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  final ApiService _apiService = ApiService();
  final AuthService _authService = AuthService();
  Future<List<Book>>? _booksFuture;
  String? _role;

  @override
  void initState() {
    super.initState();
    _loadBooks();
    _loadRole();
  }

  void _loadBooks() {
    setState(() {
      _booksFuture = _apiService.getAllBooks();
    });
  }

  void _loadRole() async {
    final role = await _authService.getRole();
    setState(() {
      _role = role;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Danh Sách Sách'),
        backgroundColor: Colors.blue,
        actions: [
          if (_role == 'ADMIN' || _role == 'admin')
            IconButton(
              icon: Icon(Icons.add),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BookFormScreen()),
                );
                if (result == true) {
                  _loadBooks();
                }
              },
            ),
        ],
      ),
      body: _booksFuture == null
          ? Center(child: CircularProgressIndicator())
          : FutureBuilder<List<Book>>(
        future: _booksFuture,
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
                    onPressed: _loadBooks,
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
                  Icon(Icons.book_outlined, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Chưa có sách nào'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(8),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final book = snapshot.data![index];
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue,
                    child: Icon(Icons.book, color: Colors.white),
                  ),
                  title: Text(
                    book.title,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tác giả: ${book.author}'),
                      Text('ISBN: ${book.isbn}'),
                      Text('Thể loại: ${book.category}'),
                      Text(
                        'Còn lại: ${book.availableCopies}/${book.totalCopies}',
                        style: TextStyle(
                          color: book.availableCopies > 0
                              ? Colors.green
                              : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  trailing: (_role == 'ADMIN' || _role == 'admin')
                      ? PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, color: Colors.blue),
                            SizedBox(width: 8),
                            Text('Sửa'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Xóa'),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'edit') {
                        _editBook(book);
                      } else if (value == 'delete') {
                        _deleteBook(book.id!);
                      }
                    },
                  )
                      : null,
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookDetailScreen(bookId: book.id!),
                      ),
                    );
                    if (result == true) {
                      _loadBooks();
                    }
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: (_role?.toLowerCase() == 'admin')
          ? FloatingActionButton(
        onPressed: _addBook,
        child: Icon(Icons.add),
        backgroundColor: Colors.blue,
      )
          : null,
    );
  }

  void _showBookDetail(Book book) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(book.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Tác giả', book.author),
              _buildDetailRow('ISBN', book.isbn),
              _buildDetailRow('Thể loại', book.category),
              if (book.description != null)
                _buildDetailRow('Mô tả', book.description!),
              _buildDetailRow('Tổng số', book.totalCopies.toString()),
              _buildDetailRow('Còn lại', book.availableCopies.toString()),
              if (book.publishedYear != null)
                _buildDetailRow('Năm XB', book.publishedYear.toString()),
              if (book.publisher != null)
                _buildDetailRow('NXB', book.publisher!),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _addBook() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => BookFormScreen()),
    );
    if (result == true) _loadBooks();
  }

  void _editBook(Book book) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => BookFormScreen(book: book)),
    );
    if (result == true) _loadBooks();
  }

  void _deleteBook(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa sách này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _apiService.deleteBook(id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã xóa sách thành công')),
        );
        _loadBooks();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }
}