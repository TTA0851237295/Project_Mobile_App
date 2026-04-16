import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'book_list_screen.dart';
import 'book_search_screen.dart';
import 'borrow_list_screen.dart';
import 'active_borrows_screen.dart';
import 'my_borrow_history_screen.dart';
import 'user_list_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  String? _role;

  @override
  void initState() {
    super.initState();
    _loadRole();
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
        title: Text('Quản Lý Thư Viện'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ProfileScreen()),
            ),
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await _authService.logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hiển thị role hiện tại
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (_role == 'ADMIN' || _role == 'admin')
                      ? Colors.orange.shade50
                      : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.account_circle,
                      color: (_role == 'ADMIN' || _role == 'admin')
                          ? Colors.orange
                          : Colors.blue,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Vai trò: ${_role == 'ADMIN' || _role == 'admin' ? "Quản trị viên" : (_role == 'TEACHER' ? "Giáo viên" : "Sinh viên")}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: (_role == 'ADMIN' || _role == 'admin')
                            ? Colors.orange.shade700
                            : Colors.blue.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),

              // === Quản lý sách (Tất cả user) ===
              Text(
                'Quản lý sách',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _buildMenuCard(
                    icon: Icons.book,
                    title: 'Danh Sách Sách',
                    color: Colors.blue,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => BookListScreen()),
                    ),
                  ),
                  _buildMenuCard(
                    icon: Icons.search,
                    title: 'Tìm Kiếm Sách',
                    color: Colors.cyan,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => BookSearchScreen()),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24),

              // === PHÂN QUYỀN THEO ROLE ===
              if (_role?.toLowerCase() == 'admin') ...[
                // === ADMIN: Quản lý mượn trả (Toàn bộ hệ thống) ===
                Text(
                  'Quản lý mượn trả (Toàn hệ thống)',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    _buildMenuCard(
                      icon: Icons.assignment,
                      title: 'Tất Cả Phiếu Mượn',
                      color: Colors.green,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => BorrowListScreen()),
                      ),
                    ),
                    _buildMenuCard(
                      icon: Icons.library_books,
                      title: 'Sách Đang Mượn',
                      color: Colors.teal,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ActiveBorrowsScreen()),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),

                // === ADMIN: Quản trị hệ thống ===
                Text(
                  'Quản trị hệ thống',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    _buildMenuCard(
                      icon: Icons.people,
                      title: 'Quản Lý User',
                      color: Colors.orange,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => UserListScreen()),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                // === USER (Student/Teacher): Quản lý mượn trả cá nhân ===
                Text(
                  'Mượn trả sách của tôi',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    _buildMenuCard(
                      icon: Icons.library_books,
                      title: 'Sách Đang Mượn',
                      color: Colors.teal,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ActiveBorrowsScreen()),
                      ),
                    ),
                    _buildMenuCard(
                      icon: Icons.history,
                      title: 'Lịch Sử Của Tôi',
                      color: Colors.purple,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => MyBorrowHistoryScreen()),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60, color: color),
            SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}