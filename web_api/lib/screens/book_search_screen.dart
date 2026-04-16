import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/book.dart';
import 'book_detail_screen.dart';

class BookSearchScreen extends StatefulWidget {
  @override
  _BookSearchScreenState createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<Book> _books = [];
  bool _isLoading = false;
  String? _selectedCategory;
  bool _availableOnly = false;

  final List<String> _categories = ['Novel', 'Science', 'History', 'Technology'];

  @override
  void initState() {
    super.initState();
    _searchBooks();
  }

  void _searchBooks() async {
    setState(() => _isLoading = true);

    try {
      Map<String, dynamic> params = {};

      if (_searchController.text.isNotEmpty) {
        params['q'] = _searchController.text;
      }
      if (_selectedCategory != null) {
        params['category'] = _selectedCategory;
      }
      if (_availableOnly) {
        params['available_only'] = 'true';
      }

      final response = await _apiService.get('/books/search', queryParams: params);

      if (response['success']) {
        final List<dynamic> booksJson = response['data']['books'];
        setState(() {
          _books = booksJson.map((json) => Book.fromJson(json)).toList();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tìm Kiếm Sách'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Tìm kiếm (Tiêu đề, Tác giả, ISBN)',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _searchBooks();
                      },
                    ),
                  ),
                  onSubmitted: (_) => _searchBooks(),
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'Thể loại',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          DropdownMenuItem(value: null, child: Text('Tất cả')),
                          ..._categories.map((cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(cat),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() => _selectedCategory = value);
                          _searchBooks();
                        },
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: CheckboxListTile(
                        title: Text('Còn sách'),
                        value: _availableOnly,
                        onChanged: (value) {
                          setState(() => _availableOnly = value ?? false);
                          _searchBooks();
                        },
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _searchBooks,
                  icon: Icon(Icons.search),
                  label: Text('Tìm kiếm'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 45),
                  ),
                ),
              ],
            ),
          ),
          Divider(),
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _books.isEmpty
                    ? Center(
                        child: Text(
                          'Không tìm thấy sách nào',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _books.length,
                        itemBuilder: (context, index) {
                          final book = _books[index];
                          return Card(
                            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: book.availableCopies > 0
                                    ? Colors.green
                                    : Colors.red,
                                child: Icon(Icons.book, color: Colors.white),
                              ),
                              title: Text(
                                book.title,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 4),
                                  Text('Tác giả: ${book.author}'),
                                  Text('Thể loại: ${book.category}'),
                                  Text(
                                    'Còn: ${book.availableCopies}/${book.totalCopies}',
                                    style: TextStyle(
                                      color: book.availableCopies > 0
                                          ? Colors.green
                                          : Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Icon(Icons.arrow_forward_ios),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BookDetailScreen(bookId: book.id!),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

