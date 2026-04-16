# API DOCUMENTATION

## Tổng quan
API quản lý thư viện với các chức năng: Authentication, User Management, Book Management, và Borrow Management.

**Base URL**: `http://localhost:8080`

---

## 1. Danh sách tất cả Endpoints

### Authentication
- `POST /api/auth/register` - Đăng ký tài khoản mới
- `POST /api/auth/login` - Đăng nhập
- `GET /api/auth/me` - Lấy thông tin user hiện tại

### User Management
- `GET /api/users` - Lấy danh sách users (Admin only)
- `GET /api/users/{id}` - Lấy thông tin user theo ID
- `PUT /api/users/{id}` - Cập nhật thông tin user
- `DELETE /api/users/{id}` - Xóa user (Admin only)

### Book Management
- `GET /api/books` - Lấy danh sách sách (Public)
- `GET /api/books/{id}` - Lấy thông tin sách theo ID (Public)
- `POST /api/books` - Thêm sách mới (Admin only)
- `PUT /api/books/{id}` - Cập nhật thông tin sách (Admin only)
- `DELETE /api/books/{id}` - Xóa sách (Admin only)
- `GET /api/books/search` - Tìm kiếm sách nâng cao (Public)

### Borrow Management
- `POST /api/borrows` - Mượn sách mới
- `PUT /api/borrows/{id}/return` - Trả sách
- `GET /api/borrows/users/{userId}` - Lấy lịch sử mượn của user
- `GET /api/borrows/books/{bookId}` - Lấy lịch sử mượn của sách
- `GET /api/borrows/active` - Lấy danh sách sách đang mượn

---

## 2. Request/Response Examples

### 2.1 Authentication

#### POST /api/auth/register
**Request Body**:
```json
{
  "email": "user@example.com",
  "password": "password123",
  "fullName": "Nguyen Van A",
  "phoneNumber": "0123456789",
  "address": "Ha Noi",
  "role": "student"
}
```

**Response (201 Created)**:
```json
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "id": 1,
    "email": "user@example.com",
    "fullName": "Nguyen Van A",
    "phoneNumber": "0123456789",
    "address": "Ha Noi",
    "role": "student",
    "createdAt": "2025-12-24T10:30:00"
  }
}
```

#### POST /api/auth/login
**Request Body**:
```json
{
  "email": "admin@test.com",
  "password": "admin123"
}
```

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiJ9...",
    "type": "Bearer",
    "user": {
      "id": 1,
      "email": "admin@test.com",
      "fullName": "Admin User",
      "role": "admin"
    }
  }
}
```

#### GET /api/auth/me
**Headers**:
```
Authorization: Bearer {token}
```

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "User info retrieved successfully",
  "data": {
    "id": 1,
    "email": "user@test.com",
    "fullName": "Nguyen Van A",
    "phoneNumber": "0123456789",
    "address": "Ha Noi",
    "role": "student",
    "createdAt": "2025-12-24T10:00:00"
  }
}
```

---

### 2.2 User Management

#### GET /api/users
**Headers**:
```
Authorization: Bearer {token}
```

**Query Parameters**:
- `page` (optional): Số trang (default: 0)
- `size` (optional): Số lượng/trang (default: 10)
- `role` (optional): Lọc theo role (student, teacher, admin)

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "Users retrieved successfully",
  "data": {
    "users": [
      {
        "id": 1,
        "email": "user1@test.com",
        "fullName": "User One",
        "phoneNumber": "0123456789",
        "address": "Ha Noi",
        "role": "student",
        "createdAt": "2025-12-24T10:00:00"
      }
    ],
    "pagination": {
      "currentPage": 0,
      "totalPages": 5,
      "totalItems": 50,
      "itemsPerPage": 10
    }
  }
}
```

#### GET /api/users/{id}
**Headers**:
```
Authorization: Bearer {token}
```

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "User found",
  "data": {
    "id": 1,
    "email": "user@test.com",
    "fullName": "Nguyen Van A",
    "phoneNumber": "0123456789",
    "address": "Ha Noi",
    "role": "student",
    "createdAt": "2025-12-24T10:00:00"
  }
}
```

#### PUT /api/users/{id}
**Headers**:
```
Authorization: Bearer {token}
```

**Request Body**:
```json
{
  "fullName": "Nguyen Van B",
  "phoneNumber": "0987654321",
  "address": "Ho Chi Minh"
}
```

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "User updated successfully",
  "data": {
    "id": 1,
    "email": "user@test.com",
    "fullName": "Nguyen Van B",
    "phoneNumber": "0987654321",
    "address": "Ho Chi Minh",
    "role": "student",
    "updatedAt": "2025-12-24T11:00:00"
  }
}
```

#### DELETE /api/users/{id}
**Headers**:
```
Authorization: Bearer {token}
```

**Yêu cầu**:
- Chỉ admin mới được xóa
- Kiểm tra user có đang mượn sách không (có borrows với status != "returned")
- Nếu đang mượn sách, trả về 400 với message "Cannot delete user with active borrows"
- Nếu không, xóa user và trả về 200

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "User deleted successfully",
  "data": null
}
```

**Error Response (400)**:
```json
{
  "success": false,
  "message": "Cannot delete user with active borrows",
  "data": null
}
```


---

### 2.3 Book Management

#### GET /api/books
**Query Parameters**:
- `page` (optional): Số trang (default: 0)
- `size` (optional): Số lượng/trang (default: 10)
- `category` (optional): Novel, Science, History, Technology
- `search` (optional): Tìm kiếm theo title hoặc author

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "Books retrieved successfully",
  "data": {
    "books": [
      {
        "id": 1,
        "title": "Clean Code",
        "author": "Robert C. Martin",
        "isbn": "9780132350884",
        "category": "Technology",
        "description": "A Handbook of Agile Software Craftsmanship",
        "totalCopies": 5,
        "availableCopies": 3,
        "publishedYear": 2008,
        "publisher": "Prentice Hall"
      }
    ],
    "pagination": {
      "currentPage": 0,
      "totalPages": 10,
      "totalItems": 100,
      "itemsPerPage": 10
    }
  }
}
```

#### GET /api/books/{id}
**Response (200 OK)**:
```json
{
  "success": true,
  "message": "Book found",
  "data": {
    "id": 1,
    "title": "Clean Code",
    "author": "Robert C. Martin",
    "isbn": "9780132350884",
    "category": "Technology",
    "description": "A Handbook of Agile Software Craftsmanship",
    "totalCopies": 5,
    "availableCopies": 3,
    "publishedYear": 2008,
    "publisher": "Prentice Hall",
    "createdAt": "2025-12-24T10:00:00"
  }
}
```

#### POST /api/books (Admin only)
**Headers**:
```
Authorization: Bearer {token}
```

**Request Body**:
```json
{
  "title": "Design Patterns",
  "author": "Gang of Four",
  "isbn": "9780201633610",
  "category": "Technology",
  "description": "Elements of Reusable Object-Oriented Software",
  "totalCopies": 10,
  "publishedYear": 1994,
  "publisher": "Addison-Wesley"
}
```

**Response (201 Created)**:
```json
{
  "success": true,
  "message": "Book created successfully",
  "data": {
    "id": 2,
    "title": "Design Patterns",
    "author": "Gang of Four",
    "isbn": "9780201633610",
    "category": "Technology",
    "description": "Elements of Reusable Object-Oriented Software",
    "totalCopies": 10,
    "availableCopies": 10,
    "publishedYear": 1994,
    "publisher": "Addison-Wesley",
    "createdAt": "2025-12-24T11:00:00"
  }
}
```

#### PUT /api/books/{id} (Admin only)
**Headers**:
```
Authorization: Bearer {token}
```

**Request Body**:
```json
{
  "title": "Clean Code - Updated",
  "totalCopies": 10,
  "description": "Updated description"
}
```

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "Book updated successfully",
  "data": {
    "id": 1,
    "title": "Clean Code - Updated",
    "author": "Robert C. Martin",
    "isbn": "9780132350884",
    "category": "Technology",
    "description": "Updated description",
    "totalCopies": 10,
    "availableCopies": 8,
    "publishedYear": 2008,
    "publisher": "Prentice Hall",
    "updatedAt": "2025-12-24T12:00:00"
  }
}
```

#### DELETE /api/books/{id} (Admin only)
**Headers**:
```
Authorization: Bearer {token}
```

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "Book deleted successfully",
  "data": null
}
```

#### GET /api/books/search
**Query Parameters**:
- `q` (optional): Keyword tìm kiếm (search trong title, author, isbn)
- `category` (optional): Lọc theo category (Novel, Science, History, Technology)
- `author` (optional): Lọc theo tác giả
- `available_only` (optional): true/false - Chỉ lấy sách còn available
- `page` (optional): Số trang (default: 0)
- `size` (optional): Số lượng/trang (default: 10)

**Example Request**:
```
GET /api/books/search?q=clean&category=Technology&available_only=true&page=0&size=10
```

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "Books search completed successfully",
  "data": {
    "books": [
      {
        "id": 1,
        "title": "Clean Code",
        "author": "Robert C. Martin",
        "isbn": "9780132350884",
        "category": "Technology",
        "description": "A Handbook of Agile Software Craftsmanship",
        "totalCopies": 5,
        "availableCopies": 3,
        "publishedYear": 2008,
        "publisher": "Prentice Hall"
      }
    ],
    "pagination": {
      "currentPage": 0,
      "totalPages": 1,
      "totalItems": 1,
      "itemsPerPage": 10
    }
  }
}
```


---

### 2.4 Borrow Management


#### POST /api/borrows
**Headers**:
```
Authorization: Bearer {token}
```

**Request Body**:
```json
{
  "bookId": 1,
  "dueDate": "2025-12-31",
  "notes": "Need for project"
}
```

**hoặc với days_to_borrow**:
```json
{
  "bookId": 1,
  "daysToBorrow": 7,
  "notes": "Need for studying"
}
```

**Yêu cầu**:
- Validate input (bookId tồn tại, daysToBorrow từ 1-30 ngày)
- Kiểm tra available_copies > 0
- Kiểm tra user chưa mượn quá 5 sách cùng lúc (status != "returned")
- Kiểm tra user chưa mượn cùng book này (status != "returned")
- Tạo record: borrow_date = hiện tại, due_date = borrow_date + days, status = "borrowed"
- Giảm available_copies của book đi 1

**Response (201 Created)**:
```json
{
  "success": true,
  "message": "Book borrowed successfully",
  "data": {
    "id": 2,
    "user": {
      "id": 2,
      "fullName": "Nguyen Van A",
      "email": "user@test.com"
    },
    "book": {
      "id": 1,
      "title": "Clean Code",
      "author": "Robert C. Martin",
      "isbn": "9780132350884"
    },
    "borrowDate": "2025-12-24",
    "dueDate": "2025-12-31",
    "returnDate": null,
    "status": "borrowed",
    "notes": "Need for project",
    "createdAt": "2025-12-24T14:00:00"
  }
}
```

**Error Responses**:

*Book không còn available (400)*:
```json
{
  "success": false,
  "message": "Book is not available for borrowing",
  "data": null
}
```

*User đã mượn quá 5 sách (400)*:
```json
{
  "success": false,
  "message": "Cannot borrow more than 5 books at the same time",
  "data": null
}
```

*User đã mượn sách này rồi (409)*:
```json
{
  "success": false,
  "message": "User has already borrowed this book",
  "data": null
}
```

#### PUT /api/borrows/{id}/return
**Headers**:
```
Authorization: Bearer {token}
```

**Yêu cầu**:
- Chỉ user mượn sách đó hoặc admin mới được trả
- Kiểm tra borrow tồn tại và status != "returned"
- Cập nhật: return_date = hiện tại, status = "returned"
- Tăng available_copies của book lên 1

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "Book returned successfully",
  "data": {
    "id": 1,
    "user": {
      "id": 2,
      "fullName": "Nguyen Van A",
      "email": "user@test.com"
    },
    "book": {
      "id": 1,
      "title": "Clean Code",
      "author": "Robert C. Martin",
      "isbn": "9780132350884"
    },
    "borrowDate": "2025-12-20",
    "dueDate": "2025-12-27",
    "returnDate": "2025-12-24",
    "status": "returned",
    "notes": null,
    "updatedAt": "2025-12-24T15:00:00"
  }
}
```

**Error Response (400)**:
```json
{
  "success": false,
  "message": "Borrow has already been returned",
  "data": null
}
```

#### GET /api/borrows/active
**Headers**:
```
Authorization: Bearer {token}
```

**Query Parameters**:
- `page` (optional): Số trang (default: 0)
- `size` (optional): Số lượng/trang (default: 10)
- `status` (optional): Lọc theo status (borrowed, overdue)

**Yêu cầu**:
- Chỉ admin mới được xem tất cả
- User thường chỉ xem của mình
- Include thông tin user và book
- Highlight sách quá hạn (due_date < hiện tại)

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "Active borrows retrieved successfully",
  "data": {
    "borrows": [
      {
        "id": 1,
        "user": {
          "id": 2,
          "fullName": "Nguyen Van A",
          "email": "user@test.com",
          "phoneNumber": "0123456789"
        },
        "book": {
          "id": 1,
          "title": "Clean Code",
          "author": "Robert C. Martin",
          "isbn": "9780132350884",
          "category": "Technology"
        },
        "borrowDate": "2025-12-20",
        "dueDate": "2025-12-27",
        "returnDate": null,
        "status": "borrowed",
        "isOverdue": false,
        "daysRemaining": 3
      },
      {
        "id": 2,
        "user": {
          "id": 3,
          "fullName": "Tran Thi B",
          "email": "user2@test.com",
          "phoneNumber": "0987654321"
        },
        "book": {
          "id": 2,
          "title": "Design Patterns",
          "author": "Gang of Four",
          "isbn": "9780201633610",
          "category": "Technology"
        },
        "borrowDate": "2025-12-10",
        "dueDate": "2025-12-20",
        "returnDate": null,
        "status": "overdue",
        "isOverdue": true,
        "daysOverdue": 4
      }
    ],
    "pagination": {
      "currentPage": 0,
      "totalPages": 1,
      "totalItems": 2,
      "itemsPerPage": 10
    }
  }
}
```

#### GET /api/borrows/users/{userId}
**Headers**:
```
Authorization: Bearer {token}
```

**Yêu cầu**:
- Admin hoặc chính user đó mới được xem
- Include thông tin book trong response

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "Lấy lịch sử mượn thành công",
  "data": {
    "borrows": [
      {
        "id": 1,
        "user": {
          "id": 2,
          "fullName": "Nguyen Van A",
          "email": "user@test.com"
        },
        "book": {
          "id": 1,
          "title": "Clean Code",
          "author": "Robert C. Martin",
          "isbn": "9780132350884",
          "category": "Technology"
        },
        "borrowDate": "2025-12-20",
        "dueDate": "2025-12-27",
        "returnDate": null,
        "status": "borrowed",
        "notes": "Need for project"
      }
    ]
  }
}
```

#### GET /api/borrows/books/{bookId}
**Yêu cầu**:
- Public endpoint
- Include thông tin user trong response

**Response (200 OK)**:
```json
{
  "success": true,
  "message": "Lấy lịch sử mượn của sách thành công",
  "data": {
    "borrows": [
      {
        "id": 1,
        "user": {
          "id": 2,
          "fullName": "Nguyen Van A",
          "email": "user@test.com"
        },
        "book": {
          "id": 1,
          "title": "Clean Code",
          "author": "Robert C. Martin",
          "isbn": "9780132350884",
          "category": "Technology"
        },
        "borrowDate": "2025-12-20",
        "dueDate": "2025-12-27",
        "returnDate": "2025-12-24",
        "status": "returned"
      }
    ]
  }
}
```

---

## 3. Authentication Method

### JWT Bearer Token

Tất cả các endpoints (ngoại trừ `/api/auth/*` và `GET /api/books`) yêu cầu JWT token trong header:

```
Authorization: Bearer eyJhbGciOiJIUzI1NiJ9.eyJyb2xlIjoiYWRtaW4iLCJ1c2VySWQiOjExLCJzdWIiOiJhZG1pbkB0ZXN0LmNvbSIsImlhdCI6MTczNDk5ODk2NSwiZXhwIjoxNzM1MDg1MzY1fQ.k8_EuZ2D9uZ5xQxLYqQxVxQxLYqQxVxQxLYqQxVxQxL
```

### Token Claims:
- `userId`: ID của user
- `sub`: Email của user
- `role`: Vai trò (student, teacher, admin)
- `iat`: Issued at timestamp
- `exp`: Expiration timestamp (24 giờ)

### Lấy Token:
1. Đăng nhập qua `/api/auth/login`
2. Lấy token từ response
3. Thêm vào header `Authorization: Bearer {token}` cho các request tiếp theo

---

## 4. Error Codes và Messages

### HTTP Status Codes

| Status Code | Mô tả | Ví dụ |
|------------|-------|-------|
| 200 | OK | Request thành công |
| 201 | Created | Tạo mới thành công |
| 400 | Bad Request | Validation error, dữ liệu không hợp lệ |
| 401 | Unauthorized | Token không hợp lệ hoặc hết hạn |
| 403 | Forbidden | Không có quyền truy cập |
| 404 | Not Found | Resource không tồn tại |
| 409 | Conflict | Dữ liệu bị trùng lặp (email, ISBN) |
| 500 | Internal Server Error | Lỗi server |

### Error Response Format

```json
{
  "success": false,
  "message": "Error description",
  "data": null
}
```

### Validation Error Format

```json
{
  "success": false,
  "message": "Validation failed",
  "errors": {
    "email": "Email is required",
    "password": "Password must be at least 6 characters",
    "fullName": "Full name is required"
  }
}
```

### Common Error Messages

#### Authentication Errors (401)
- `"Invalid email or password"` - Sai email hoặc mật khẩu
- `"Invalid or expired token"` - Token không hợp lệ hoặc hết hạn
- `"Token is missing"` - Thiếu token trong header

#### Authorization Errors (403)
- `"Access denied. Admin role required"` - Chỉ admin mới có quyền
- `"You don't have permission to access this resource"` - Không có quyền truy cập

#### Not Found Errors (404)
- `"User not found"` - Không tìm thấy user
- `"Book not found"` - Không tìm thấy sách
- `"Borrow not found"` - Không tìm thấy phiếu mượn

#### Conflict Errors (409)
- `"Email already exists"` - Email đã tồn tại
- `"ISBN already exists"` - ISBN đã tồn tại
- `"User has already borrowed this book"` - User đã mượn sách này rồi

#### Business Logic Errors (400)
- `"Book is not available for borrowing"` - Sách hết
- `"Borrow has already been returned"` - Sách đã trả rồi
- `"Invalid due date"` - Due date không hợp lệ

---

## 5. Sample Requests (Postman Collection)

### Test Flow Hoàn Chỉnh

#### Step 1: Đăng ký User
```http
POST http://localhost:8080/api/auth/register
Content-Type: application/json

{
  "email": "student@test.com",
  "password": "student123",
  "fullName": "Student Test",
  "phoneNumber": "0123456789",
  "address": "Ha Noi",
  "role": "student"
}
```

#### Step 2: Đăng nhập Admin
```http
POST http://localhost:8080/api/auth/login
Content-Type: application/json

{
  "email": "admin@test.com",
  "password": "admin123"
}
```

**Copy token từ response**

#### Step 3: Thêm Sách (Admin)
```http
POST http://localhost:8080/api/books
Authorization: Bearer {your_admin_token}
Content-Type: application/json

{
  "title": "Clean Code",
  "author": "Robert C. Martin",
  "isbn": "9780132350884",
  "category": "Technology",
  "description": "A Handbook of Agile Software Craftsmanship",
  "totalCopies": 5,
  "publishedYear": 2008,
  "publisher": "Prentice Hall"
}
```

#### Step 4: Xem Danh Sách Sách (Public)
```http
GET http://localhost:8080/api/books?page=0&size=10
```

#### Step 5: Đăng nhập Student
```http
POST http://localhost:8080/api/auth/login
Content-Type: application/json

{
  "email": "student@test.com",
  "password": "student123"
}
```

**Copy token từ response**

#### Step 6: Lấy thông tin User hiện tại
```http
GET http://localhost:8080/api/auth/me
Authorization: Bearer {your_student_token}
```

#### Step 7: Tìm kiếm sách nâng cao
```http
GET http://localhost:8080/api/books/search?q=clean&category=Technology&available_only=true
```

#### Step 8: Mượn Sách (Student)
```http
POST http://localhost:8080/api/borrows
Authorization: Bearer {your_student_token}
Content-Type: application/json

{
  "bookId": 1,
  "daysToBorrow": 7,
  "notes": "Need for studying"
}
```

#### Step 9: Xem danh sách sách đang mượn
```http
GET http://localhost:8080/api/borrows/active
Authorization: Bearer {your_student_token}
```

#### Step 10: Xem lịch sử mượn của User
```http
GET http://localhost:8080/api/borrows/users/2
Authorization: Bearer {your_student_token}
```

#### Step 11: Xem lịch sử mượn của Book
```http
GET http://localhost:8080/api/borrows/books/1
```

#### Step 12: Trả Sách
```http
PUT http://localhost:8080/api/borrows/1/return
Authorization: Bearer {your_student_token}
```

#### Step 13: Xem Danh Sách Users (Admin)
```http
GET http://localhost:8080/api/users?page=0&size=10
Authorization: Bearer {your_admin_token}
```

#### Step 14: Cập Nhật Thông Tin User
```http
PUT http://localhost:8080/api/users/2
Authorization: Bearer {your_student_token}
Content-Type: application/json

{
  "fullName": "Student Updated",
  "phoneNumber": "0987654321",
  "address": "Ho Chi Minh"
}
```

---

## 6. Business Rules

### User Management
- Email phải unique
- Password tối thiểu 6 ký tự
- Role mặc định là "student" khi đăng ký
- User chỉ được cập nhật thông tin của chính mình (trừ admin)
- Admin có thể xem, cập nhật, xóa tất cả users

### Book Management
- ISBN phải unique
- Total copies >= available copies
- Available copies tự động cập nhật khi mượn/trả sách
- Chỉ admin mới được thêm/sửa/xóa sách
- Public có thể xem danh sách sách

### Borrow Management
- User không thể mượn cùng một quyền sách 2 lần (nếu chưa trả)
- Due date phải sau borrow date
- Status tự động chuyển "overdue" nếu quá due date
- User chỉ xem được lịch sử mượn của mình
- Admin xem được tất cả lịch sử mượn
- Available copies giảm khi mượn, tăng khi trả

---

## 7. Database Schema

### Users Table
```sql
CREATE TABLE users (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  email VARCHAR(255) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  full_name VARCHAR(255) NOT NULL,
  phone_number VARCHAR(30),
  address VARCHAR(255),
  role ENUM('student','teacher','admin') DEFAULT 'student',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

### Books Table
```sql
CREATE TABLE books (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(255) NOT NULL,
  author VARCHAR(255) NOT NULL,
  isbn VARCHAR(50) UNIQUE NOT NULL,
  category ENUM('Novel','Science','History','Technology'),
  description TEXT,
  total_copies INT UNSIGNED DEFAULT 1,
  available_copies INT UNSIGNED DEFAULT 1,
  published_year SMALLINT UNSIGNED,
  publisher VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

### Borrows Table
```sql
CREATE TABLE borrows (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT NOT NULL,
  book_id BIGINT NOT NULL,
  borrow_date DATE NOT NULL,
  due_date DATE NOT NULL,
  return_date DATE,
  status ENUM('pending','borrowed','returned','overdue') DEFAULT 'borrowed',
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  active_borrow_key TINYINT GENERATED ALWAYS AS (
    CASE WHEN status = 'returned' THEN NULL ELSE 1 END
  ) STORED,
  UNIQUE KEY uk_active_borrow (user_id, book_id, active_borrow_key),
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (book_id) REFERENCES books(id)
);
```

---

## 8. Testing Checklist

### Authentication
- ✅ Đăng ký user mới với role student
- ✅ Đăng ký với email đã tồn tại (409)
- ✅ Đăng nhập với credentials đúng
- ✅ Đăng nhập với credentials sai (401)
- ✅ Lấy thông tin user hiện tại (GET /api/auth/me)
- ✅ Access protected endpoint không có token (401)
- ✅ Access protected endpoint với token hết hạn (401)

### User Management
- ✅ Admin xem danh sách users
- ✅ Student xem thông tin của chính mình
- ✅ Student không xem được thông tin user khác (403)
- ✅ User cập nhật thông tin của chính mình
- ✅ Admin xóa user không có active borrows
- ✅ Admin không xóa được user có active borrows (400)
- ✅ Student không xóa được user (403)

### Book Management
- ✅ Public xem danh sách sách
- ✅ Admin thêm sách mới
- ✅ Student không thêm được sách (403)
- ✅ Thêm sách với ISBN trùng (409)
- ✅ Admin cập nhật thông tin sách
- ✅ Admin xóa sách không có active borrows
- ✅ Admin không xóa được sách có active borrows (400)
- ✅ Tìm kiếm sách theo category
- ✅ Tìm kiếm sách theo title/author
- ✅ Tìm kiếm sách nâng cao (GET /api/books/search)

### Borrow Management
- ✅ Student mượn sách available
- ✅ Student mượn sách đã hết (400)
- ✅ Student mượn sách đã đang mượn (409)
- ✅ Student không mượn quá 5 sách cùng lúc (400)
- ✅ Student xem lịch sử mượn của mình (GET /api/borrows/users/{userId})
- ✅ Admin xem tất cả lịch sử mượn
- ✅ Public xem lịch sử mượn của sách (GET /api/borrows/books/{bookId})
- ✅ Student trả sách đúng hạn
- ✅ Trả sách đã trả rồi (400)
- ✅ Available copies cập nhật đúng khi mượn/trả
- ✅ Xem danh sách sách đang mượn (GET /api/borrows/active)
- ✅ Highlight sách quá hạn trong active borrows

---

## Support

- **Developer**: TTA Team
- **Email**: support@tta.com
- **Version**: 1.0.0
- **Last Updated**: December 24, 2025

