import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CreateBorrowScreen extends StatefulWidget {
  final int? bookId;

  CreateBorrowScreen({this.bookId});

  @override
  _CreateBorrowScreenState createState() => _CreateBorrowScreenState();
}

class _CreateBorrowScreenState extends State<CreateBorrowScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  List<dynamic> _books = [];
  int? _selectedBookId;
  DateTime? _dueDate;
  final _notesController = TextEditingController();
  bool _isLoading = false;
  bool _isLoadingBooks = true;

  @override
  void initState() {
    super.initState();
    _selectedBookId = widget.bookId;
    _loadBooks();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadBooks() async {
    try {
      final response = await _apiService.get('/api/books?size=100');
      if (response['success'] == true) {
        setState(() {
          _books = response['data']['books'] ?? [];
          _isLoadingBooks = false;
        });
      }
    } catch (e) {
      setState(() => _isLoadingBooks = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi tải danh sách sách'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _selectDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _createBorrow() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBookId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vui lòng chọn sách'), backgroundColor: Colors.red),
      );
      return;
    }
    if (_dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vui lòng chọn ngày hẹn trả'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _apiService.post('/borrows', {
        'bookId': _selectedBookId,
        'dueDate': _dueDate!.toIso8601String().split('T')[0],
        'notes': _notesController.text.trim(),
      });

      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Mượn sách thành công'), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: ${e.toString()}'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tạo Phiếu Mượn Sách'),
        backgroundColor: Colors.green,
      ),
      body: _isLoadingBooks
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.assignment_add, size: 80, color: Colors.green),
                    SizedBox(height: 20),
                    Text(
                      'Thông Tin Mượn Sách',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 30),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedBookId,
                      decoration: InputDecoration(
                        labelText: 'Chọn sách',
                        prefixIcon: Icon(Icons.book),
                        border: OutlineInputBorder(),
                      ),
                      items: _books
                          .where((book) => (book['availableCopies'] ?? 0) > 0)
                          .map<DropdownMenuItem<int>>((book) {
                        return DropdownMenuItem<int>(
                          value: book['id'],
                          child: Text(
                            '${book['title']} - ${book['author']} (Còn: ${book['availableCopies']})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedBookId = value);
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Vui lòng chọn sách';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),
                    InkWell(
                      onTap: _selectDueDate,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Ngày hẹn trả',
                          prefixIcon: Icon(Icons.calendar_today),
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          _dueDate == null
                              ? 'Chọn ngày hẹn trả'
                              : _dueDate!.toIso8601String().split('T')[0],
                          style: TextStyle(
                            fontSize: 16,
                            color: _dueDate == null ? Colors.grey : Colors.black,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                      controller: _notesController,
                      decoration: InputDecoration(
                        labelText: 'Ghi chú (tùy chọn)',
                        prefixIcon: Icon(Icons.note),
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _createBorrow,
                      child: _isLoading
                          ? CircularProgressIndicator(color: Colors.white)
                          : Text('Tạo Phiếu Mượn', style: TextStyle(fontSize: 18)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                    SizedBox(height: 16),
                    Card(
                      color: Colors.blue[50],
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.info, color: Colors.blue),
                                SizedBox(width: 8),
                                Text(
                                  'Lưu ý:',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text('• Chỉ có thể mượn sách còn sẵn'),
                            Text('• Không thể mượn sách đang mượn'),
                            Text('• Ngày hẹn trả phải sau ngày mượn'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

