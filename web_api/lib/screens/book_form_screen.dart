import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/api_service.dart';

class BookFormScreen extends StatefulWidget {
  final Book? book;

  BookFormScreen({this.book});

  @override
  _BookFormScreenState createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _isbnController;
  late TextEditingController _descriptionController;
  late TextEditingController _totalCopiesController;
  late TextEditingController _availableCopiesController;
  late TextEditingController _publishedYearController;
  late TextEditingController _publisherController;

  String _selectedCategory = 'Novel';
  final List<String> _categories = ['Novel', 'Science', 'History', 'Technology'];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.book?.title ?? '');
    _authorController = TextEditingController(text: widget.book?.author ?? '');
    _isbnController = TextEditingController(text: widget.book?.isbn ?? '');
    _descriptionController = TextEditingController(text: widget.book?.description ?? '');
    _totalCopiesController = TextEditingController(
      text: widget.book?.totalCopies.toString() ?? '1',
    );
    _availableCopiesController = TextEditingController(
      text: widget.book?.availableCopies.toString() ?? '1',
    );
    _publishedYearController = TextEditingController(
      text: widget.book?.publishedYear?.toString() ?? '',
    );
    _publisherController = TextEditingController(text: widget.book?.publisher ?? '');

    if (widget.book != null) {
      _selectedCategory = widget.book!.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book == null ? 'Thêm Sách Mới' : 'Sửa Thông Tin Sách'),
        backgroundColor: Colors.blue,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Tiêu đề *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập tiêu đề';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _authorController,
              decoration: InputDecoration(
                labelText: 'Tác giả *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập tác giả';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _isbnController,
              decoration: InputDecoration(
                labelText: 'ISBN *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.numbers),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập ISBN';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: InputDecoration(
                labelText: 'Thể loại *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Mô tả',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _totalCopiesController,
                    decoration: InputDecoration(
                      labelText: 'Tổng số *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.inventory),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Bắt buộc';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Số không hợp lệ';
                      }
                      return null;
                    },
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _availableCopiesController,
                    decoration: InputDecoration(
                      labelText: 'Còn lại *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.check_circle),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Bắt buộc';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Số không hợp lệ';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _publishedYearController,
              decoration: InputDecoration(
                labelText: 'Năm xuất bản',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _publisherController,
              decoration: InputDecoration(
                labelText: 'Nhà xuất bản',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business),
              ),
            ),
            SizedBox(height: 24),
            _isLoading
                ? Center(child: CircularProgressIndicator())
                : ElevatedButton(
              onPressed: _saveBook,
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                backgroundColor: Colors.blue,
              ),
              child: Text(
                widget.book == null ? 'Thêm Sách' : 'Cập Nhật',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveBook() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final book = Book(
        title: _titleController.text,
        author: _authorController.text,
        isbn: _isbnController.text,
        category: _selectedCategory,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        totalCopies: int.parse(_totalCopiesController.text),
        availableCopies: int.parse(_availableCopiesController.text),
        publishedYear: _publishedYearController.text.isEmpty
            ? null
            : int.parse(_publishedYearController.text),
        publisher: _publisherController.text.isEmpty
            ? null
            : _publisherController.text,
      );

      try {
        if (widget.book == null) {
          await _apiService.createBook(book);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Đã thêm sách thành công')),
          );
        } else {
          await _apiService.updateBook(widget.book!.id!, book);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Đã cập nhật sách thành công')),
          );
        }
        Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}