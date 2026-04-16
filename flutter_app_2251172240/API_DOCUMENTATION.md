# API Documentation - Restaurant Reservation System

## Thông tin chung

- **Base URL:** `http://localhost:8080`
- **Student ID:** `2251172240`
- **Content-Type:** `application/json`

## Tài khoản mặc định

### Admin
- **Email:** `admin@restaurant.com`
- **Password:** `admin123`

### Customers có sẵn (từ database seeder)
| Email | Password (đã hash) |
|-------|-------------------|
| nguyenvana@gmail.com | (cần đăng ký lại) |
| tranthib@gmail.com | (cần đăng ký lại) |

---

# PHẦN 2: Authentication & Authorization

## 2.1. Đăng ký Customer

**Endpoint:** `POST /api/auth/register`

**Request:**
```http
POST http://localhost:8080/api/auth/register
Content-Type: application/json

{
    "email": "customer@example.com",
    "password": "password123",
    "full_name": "Nguyễn Văn A",
    "phone_number": "0123456789",
    "address": "123 Đường ABC"
}
```

**Response thành công (201 Created):**
```json
{
    "success": true,
    "message": "Registration successful",
    "data": {
        "token": "eyJhbGciOiJIUzI1NiJ9...",
        "token_type": "Bearer",
        "user": {
            "id": 6,
            "email": "customer@example.com",
            "full_name": "Nguyễn Văn A",
            "phone_number": "0123456789",
            "address": "123 Đường ABC",
            "loyalty_points": 0,
            "is_active": true,
            "role": "CUSTOMER",
            "created_at": "2025-12-31T10:00:00",
            "updated_at": "2025-12-31T10:00:00"
        },
        "student_id": "2251172240"
    }
}
```

**Response lỗi (400 Bad Request):**
```json
{
    "success": false,
    "message": "Email already exists",
    "data": null
}
```

---

## 2.2. Đăng nhập

**Endpoint:** `POST /api/auth/login`

**Request:**
```http
POST http://localhost:8080/api/auth/login
Content-Type: application/json

{
    "email": "admin@restaurant.com",
    "password": "admin123"
}
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Login successful",
    "data": {
        "token": "eyJhbGciOiJIUzI1NiJ9...",
        "token_type": "Bearer",
        "user": {
            "id": 1,
            "email": "admin@restaurant.com",
            "full_name": "Administrator",
            "phone_number": "0900000000",
            "address": "Restaurant HQ",
            "loyalty_points": 0,
            "is_active": true,
            "role": "ADMIN",
            "created_at": "2025-12-31T10:00:00",
            "updated_at": "2025-12-31T10:00:00"
        },
        "student_id": "2251172240"
    }
}
```

**⚠️ LƯU Ý:** Response bắt buộc có trường `student_id` với giá trị `2251172240`

---

## 2.3 & 2.4. Lấy thông tin User hiện tại (Kiểm tra Authentication)

**Endpoint:** `GET /api/auth/me`

**Request:**
```http
GET http://localhost:8080/api/auth/me
Authorization: Bearer {{token}}
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Success",
    "data": {
        "id": 1,
        "email": "admin@restaurant.com",
        "full_name": "Administrator",
        "phone_number": "0900000000",
        "address": "Restaurant HQ",
        "loyalty_points": 0,
        "is_active": true,
        "role": "ADMIN",
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:00:00"
    }
}
```

---

# PHẦN 3: Customer Management API

## 3.1. Lấy danh sách Customers (Chỉ Admin)

**Endpoint:** `GET /api/customers`

**Request:**
```http
GET http://localhost:8080/api/customers?page=0&limit=10
Authorization: Bearer {{admin_token}}
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Success",
    "data": {
        "content": [
            {
                "id": 1,
                "email": "admin@restaurant.com",
                "full_name": "Administrator",
                "phone_number": "0900000000",
                "address": "Restaurant HQ",
                "loyalty_points": 0,
                "is_active": true,
                "role": "ADMIN",
                "created_at": "2025-12-31T10:00:00",
                "updated_at": "2025-12-31T10:00:00"
            }
        ],
        "page": 0,
        "limit": 10,
        "total_elements": 6,
        "total_pages": 1,
        "last": true,
        "first": true
    }
}
```

---

## 3.2. Lấy Customer theo ID

**Endpoint:** `GET /api/customers/:id`

**Request (Admin hoặc chính customer đó):**
```http
GET http://localhost:8080/api/customers/1
Authorization: Bearer {{token}}
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Success",
    "data": {
        "id": 1,
        "email": "admin@restaurant.com",
        "full_name": "Administrator",
        "phone_number": "0900000000",
        "address": "Restaurant HQ",
        "loyalty_points": 0,
        "is_active": true,
        "role": "ADMIN",
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:00:00"
    }
}
```

---

## 3.3. Cập nhật Customer

**Endpoint:** `PUT /api/customers/:id`

**Request:**
```http
PUT http://localhost:8080/api/customers/1
Authorization: Bearer {{token}}
Content-Type: application/json

{
    "full_name": "Nguyễn Văn B",
    "phone_number": "0987654321",
    "address": "456 Đường XYZ"
}
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Customer updated successfully",
    "data": {
        "id": 1,
        "email": "admin@restaurant.com",
        "full_name": "Nguyễn Văn B",
        "phone_number": "0987654321",
        "address": "456 Đường XYZ",
        "loyalty_points": 0,
        "is_active": true,
        "role": "ADMIN",
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:05:00"
    }
}
```

---

# PHẦN 4: Menu Management API

## 4.1. Lấy danh sách Menu Items

**Endpoint:** `GET /api/menu-items`

**Query Parameters:**
| Tham số | Mô tả | Ví dụ |
|---------|-------|-------|
| page | Số trang (bắt đầu từ 0) | 0 |
| limit | Số item mỗi trang | 10 |
| search | Tìm kiếm trong name, description | "phở" |
| category | Lọc theo category | "Main Course" |
| vegetarian_only | Chỉ món chay | true |
| spicy_only | Chỉ món cay | true |
| available_only | Chỉ món còn phục vụ | true |

**Request:**
```http
GET http://localhost:8080/api/menu-items?page=0&limit=10&category=Main Course&available_only=true
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Success",
    "data": {
        "content": [
            {
                "id": 5,
                "name": "Phở bò đặc biệt",
                "description": "Phở bò với đầy đủ các loại thịt",
                "category": "Main Course",
                "price": 85000,
                "image_url": "/images/pho-bo.jpg",
                "preparation_time": 20,
                "is_vegetarian": false,
                "is_spicy": false,
                "is_available": true,
                "rating": 4.80,
                "created_at": "2025-12-31T10:00:00",
                "updated_at": "2025-12-31T10:00:00"
            }
        ],
        "page": 0,
        "limit": 10,
        "total_elements": 8,
        "total_pages": 1,
        "last": true,
        "first": true
    }
}
```

---

## 4.2. Lấy Menu Item theo ID

**Endpoint:** `GET /api/menu-items/:id`

**Request:**
```http
GET http://localhost:8080/api/menu-items/5
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Success",
    "data": {
        "id": 5,
        "name": "Phở bò đặc biệt",
        "description": "Phở bò với đầy đủ các loại thịt",
        "category": "Main Course",
        "price": 85000,
        "image_url": "/images/pho-bo.jpg",
        "preparation_time": 20,
        "is_vegetarian": false,
        "is_spicy": false,
        "is_available": true,
        "rating": 4.80,
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:00:00"
    }
}
```

---

## 4.3. Thêm Menu Item (Chỉ Admin)

**Endpoint:** `POST /api/menu-items`

**Request:**
```http
POST http://localhost:8080/api/menu-items
Authorization: Bearer {{admin_token}}
Content-Type: application/json

{
    "name": "Phở Bò Mới",
    "description": "Phở bò truyền thống",
    "category": "Main Course",
    "price": 80000,
    "preparation_time": 15,
    "is_vegetarian": false,
    "is_spicy": false,
    "image_url": "https://example.com/pho.jpg"
}
```

**Categories hợp lệ:** `Appetizer`, `Main Course`, `Dessert`, `Beverage`, `Soup`

**Response thành công (201 Created):**
```json
{
    "success": true,
    "message": "Menu item created successfully",
    "data": {
        "id": 21,
        "name": "Phở Bò Mới",
        "description": "Phở bò truyền thống",
        "category": "Main Course",
        "price": 80000,
        "image_url": "https://example.com/pho.jpg",
        "preparation_time": 15,
        "is_vegetarian": false,
        "is_spicy": false,
        "is_available": true,
        "rating": 0,
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:00:00"
    }
}
```

---

## 4.4. Cập nhật Menu Item (Chỉ Admin)

**Endpoint:** `PUT /api/menu-items/:id`

**Request:**
```http
PUT http://localhost:8080/api/menu-items/21
Authorization: Bearer {{admin_token}}
Content-Type: application/json

{
    "name": "Phở Bò Đặc Biệt Premium",
    "price": 95000
}
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Menu item updated successfully",
    "data": {
        "id": 21,
        "name": "Phở Bò Đặc Biệt Premium",
        "description": "Phở bò truyền thống",
        "category": "Main Course",
        "price": 95000,
        "image_url": "https://example.com/pho.jpg",
        "preparation_time": 15,
        "is_vegetarian": false,
        "is_spicy": false,
        "is_available": true,
        "rating": 0,
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:05:00"
    }
}
```

---

## 4.5. Xóa Menu Item (Chỉ Admin)

**Endpoint:** `DELETE /api/menu-items/:id`

**Request:**
```http
DELETE http://localhost:8080/api/menu-items/21
Authorization: Bearer {{admin_token}}
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Menu item deleted successfully",
    "data": null
}
```

**Response lỗi (nếu item đang trong reservation chưa completed):**
```json
{
    "success": false,
    "message": "Cannot delete menu item that is in active reservations",
    "data": null
}
```

---

## 4.6. Tìm kiếm Menu Items

**Endpoint:** `GET /api/menu-items/search`

**Request:**
```http
GET http://localhost:8080/api/menu-items/search?keyword=phở&page=0&limit=10
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Success",
    "data": {
        "content": [
            {
                "id": 5,
                "name": "Phở bò đặc biệt",
                "description": "Phở bò với đầy đủ các loại thịt",
                "category": "Main Course",
                "price": 85000,
                "image_url": "/images/pho-bo.jpg",
                "preparation_time": 20,
                "is_vegetarian": false,
                "is_spicy": false,
                "is_available": true,
                "rating": 4.80,
                "created_at": "2025-12-31T10:00:00",
                "updated_at": "2025-12-31T10:00:00"
            }
        ],
        "page": 0,
        "limit": 10,
        "total_elements": 1,
        "total_pages": 1,
        "last": true,
        "first": true
    }
}
```

---

# PHẦN 5: Reservation Management API

## 5.1. Đặt Bàn

**Endpoint:** `POST /api/reservations`

**Request:**
```http
POST http://localhost:8080/api/reservations
Authorization: Bearer {{customer_token}}
Content-Type: application/json

{
    "reservation_date": "2025-01-15T19:00:00",
    "number_of_guests": 4,
    "special_requests": "Bàn gần cửa sổ"
}
```

**Response thành công (201 Created):**
```json
{
    "success": true,
    "message": "Reservation created successfully",
    "data": {
        "id": 11,
        "customer_id": 2,
        "reservation_number": "RES-20251231-001",
        "reservation_date": "2025-01-15T19:00:00",
        "number_of_guests": 4,
        "table_number": null,
        "status": "pending",
        "special_requests": "Bàn gần cửa sổ",
        "subtotal": 0,
        "service_charge": 0,
        "discount": 0,
        "total": 0,
        "payment_method": null,
        "payment_status": "pending",
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:00:00",
        "items": []
    }
}
```

---

## 5.2. Thêm Món vào Đơn

**Endpoint:** `POST /api/reservations/:id/items`

**Request:**
```http
POST http://localhost:8080/api/reservations/11/items
Authorization: Bearer {{customer_token}}
Content-Type: application/json

{
    "menu_item_id": 5,
    "quantity": 2
}
```

**Response thành công (201 Created):**
```json
{
    "success": true,
    "message": "Item added successfully",
    "data": {
        "id": 11,
        "customer_id": 2,
        "reservation_number": "RES-20251231-001",
        "reservation_date": "2025-01-15T19:00:00",
        "number_of_guests": 4,
        "table_number": null,
        "status": "pending",
        "special_requests": "Bàn gần cửa sổ",
        "subtotal": 170000,
        "service_charge": 17000,
        "discount": 0,
        "total": 187000,
        "payment_method": null,
        "payment_status": "pending",
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:01:00",
        "items": [
            {
                "id": 1,
                "menu_item_id": 5,
                "menu_item_name": "Phở bò đặc biệt",
                "quantity": 2,
                "price": 85000,
                "item_total": 170000,
                "created_at": "2025-12-31T10:01:00"
            }
        ]
    }
}
```

**Ghi chú:**
- `subtotal` = tổng giá các món
- `service_charge` = 10% của subtotal
- `total` = subtotal + service_charge - discount

---

## 5.3. Xác nhận Đặt Bàn (Chỉ Admin)

**Endpoint:** `PUT /api/reservations/:id/confirm`

**Request:**
```http
PUT http://localhost:8080/api/reservations/11/confirm
Authorization: Bearer {{admin_token}}
Content-Type: application/json

{
    "table_number": "T01"
}
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Reservation confirmed successfully",
    "data": {
        "id": 11,
        "customer_id": 2,
        "reservation_number": "RES-20251231-001",
        "reservation_date": "2025-01-15T19:00:00",
        "number_of_guests": 4,
        "table_number": "T01",
        "status": "confirmed",
        "special_requests": "Bàn gần cửa sổ",
        "subtotal": 170000,
        "service_charge": 17000,
        "discount": 0,
        "total": 187000,
        "payment_method": null,
        "payment_status": "pending",
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:02:00",
        "items": [...]
    }
}
```

**Response lỗi:**
```json
{
    "success": false,
    "message": "Table is not available: T01",
    "data": null
}
```

---

## 5.4. Lấy Đặt Bàn theo ID

**Endpoint:** `GET /api/reservations/:id`

**Request:**
```http
GET http://localhost:8080/api/reservations/11
Authorization: Bearer {{token}}
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Success",
    "data": {
        "id": 11,
        "customer_id": 2,
        "reservation_number": "RES-20251231-001",
        "reservation_date": "2025-01-15T19:00:00",
        "number_of_guests": 4,
        "table_number": "T01",
        "status": "confirmed",
        "special_requests": "Bàn gần cửa sổ",
        "subtotal": 170000,
        "service_charge": 17000,
        "discount": 0,
        "total": 187000,
        "payment_method": null,
        "payment_status": "pending",
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:02:00",
        "items": [
            {
                "id": 1,
                "menu_item_id": 5,
                "menu_item_name": "Phở bò đặc biệt",
                "quantity": 2,
                "price": 85000,
                "item_total": 170000,
                "created_at": "2025-12-31T10:01:00"
            }
        ]
    }
}
```

---

## 5.5. Lấy Đặt Bàn của Customer

**Endpoint:** `GET /api/customers/:id/reservations`

**Query Parameters:**
| Tham số | Mô tả | Ví dụ |
|---------|-------|-------|
| page | Số trang | 0 |
| limit | Số item mỗi trang | 10 |
| status | Lọc theo trạng thái | pending, confirmed, seated, completed, cancelled |

**Request:**
```http
GET http://localhost:8080/api/customers/2/reservations?page=0&limit=10&status=confirmed
Authorization: Bearer {{token}}
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Success",
    "data": {
        "content": [
            {
                "id": 11,
                "customer_id": 2,
                "reservation_number": "RES-20251231-001",
                "reservation_date": "2025-01-15T19:00:00",
                "number_of_guests": 4,
                "table_number": "T01",
                "status": "confirmed",
                "special_requests": "Bàn gần cửa sổ",
                "subtotal": 170000,
                "service_charge": 17000,
                "discount": 0,
                "total": 187000,
                "payment_method": null,
                "payment_status": "pending",
                "created_at": "2025-12-31T10:00:00",
                "updated_at": "2025-12-31T10:02:00",
                "items": null
            }
        ],
        "page": 0,
        "limit": 10,
        "total_elements": 1,
        "total_pages": 1,
        "last": true,
        "first": true
    }
}
```

---

## 5.6. Thanh toán

**Endpoint:** `POST /api/reservations/:id/pay`

**⚠️ YÊU CẦU:** Reservation phải có status = "seated"

**Request:**
```http
POST http://localhost:8080/api/reservations/11/pay
Authorization: Bearer {{token}}
Content-Type: application/json

{
    "payment_method": "card",
    "use_loyalty_points": true,
    "loyalty_points_to_use": 50
}
```

**Payment methods:** `cash`, `card`, `online`

**Quy tắc tính điểm:**
- 1 loyalty point = 1,000 VND
- Giảm tối đa 50% tổng tiền
- Sau thanh toán: cộng 1% tổng tiền vào loyalty points

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Payment successful",
    "data": {
        "id": 11,
        "customer_id": 2,
        "reservation_number": "RES-20251231-001",
        "reservation_date": "2025-01-15T19:00:00",
        "number_of_guests": 4,
        "table_number": "T01",
        "status": "completed",
        "special_requests": "Bàn gần cửa sổ",
        "subtotal": 170000,
        "service_charge": 17000,
        "discount": 50000,
        "total": 137000,
        "payment_method": "card",
        "payment_status": "paid",
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:10:00",
        "items": [...]
    }
}
```

**Response lỗi:**
```json
{
    "success": false,
    "message": "Only seated reservations can be paid",
    "data": null
}
```

---

## 5.7. Hủy Đặt Bàn

**Endpoint:** `DELETE /api/reservations/:id`

**Request:**
```http
DELETE http://localhost:8080/api/reservations/11
Authorization: Bearer {{token}}
```

**Quy tắc:**
- Customer chỉ có thể hủy khi status = "pending" hoặc "confirmed"
- Admin có thể hủy bất kỳ lúc nào
- Nếu đã confirm: bàn sẽ được giải phóng (is_available = true)

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Reservation cancelled successfully",
    "data": {
        "id": 11,
        "customer_id": 2,
        "reservation_number": "RES-20251231-001",
        "reservation_date": "2025-01-15T19:00:00",
        "number_of_guests": 4,
        "table_number": "T01",
        "status": "cancelled",
        "special_requests": "Bàn gần cửa sổ",
        "subtotal": 170000,
        "service_charge": 17000,
        "discount": 0,
        "total": 187000,
        "payment_method": null,
        "payment_status": "pending",
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:15:00",
        "items": [...]
    }
}
```

---

# PHẦN 6: Table Management API

## 6.1. Lấy danh sách Tables

**Endpoint:** `GET /api/tables`

**Query Parameters:**
| Tham số | Mô tả | Ví dụ |
|---------|-------|-------|
| available_only | Chỉ lấy bàn còn trống | true |

**Request:**
```http
GET http://localhost:8080/api/tables?available_only=true
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Success",
    "data": [
        {
            "id": 1,
            "table_number": "T01",
            "capacity": 2,
            "is_available": true,
            "created_at": "2025-12-31T10:00:00",
            "updated_at": "2025-12-31T10:00:00"
        },
        {
            "id": 3,
            "table_number": "T03",
            "capacity": 4,
            "is_available": true,
            "created_at": "2025-12-31T10:00:00",
            "updated_at": "2025-12-31T10:00:00"
        }
    ]
}
```

---

## 6.2. Thêm Table (Chỉ Admin)

**Endpoint:** `POST /api/tables`

**Request:**
```http
POST http://localhost:8080/api/tables
Authorization: Bearer {{admin_token}}
Content-Type: application/json

{
    "table_number": "T09",
    "capacity": 12,
    "is_available": true
}
```

**Response thành công (201 Created):**
```json
{
    "success": true,
    "message": "Table created successfully",
    "data": {
        "id": 9,
        "table_number": "T09",
        "capacity": 12,
        "is_available": true,
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:00:00"
    }
}
```

---

## 6.3. Cập nhật Table (Chỉ Admin)

**Endpoint:** `PUT /api/tables/:id`

**Request:**
```http
PUT http://localhost:8080/api/tables/9
Authorization: Bearer {{admin_token}}
Content-Type: application/json

{
    "capacity": 15,
    "is_available": false
}
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Table updated successfully",
    "data": {
        "id": 9,
        "table_number": "T09",
        "capacity": 15,
        "is_available": false,
        "created_at": "2025-12-31T10:00:00",
        "updated_at": "2025-12-31T10:05:00"
    }
}
```

---

## 6.4. Xóa Table (Chỉ Admin)

**Endpoint:** `DELETE /api/tables/:id`

**Request:**
```http
DELETE http://localhost:8080/api/tables/9
Authorization: Bearer {{admin_token}}
```

**Response thành công (200 OK):**
```json
{
    "success": true,
    "message": "Table deleted successfully",
    "data": null
}
```

---

# PHẦN 7: Error Handling

## Các loại lỗi thường gặp

### 400 Bad Request
```json
{
    "success": false,
    "message": "Email already exists",
    "data": null
}
```

### 401 Unauthorized
```json
{
    "success": false,
    "message": "Invalid email or password",
    "data": null
}
```

### 403 Forbidden
```json
{
    "success": false,
    "message": "Access denied",
    "data": null
}
```

### 404 Not Found
```json
{
    "success": false,
    "message": "Customer not found with id: 999",
    "data": null
}
```

### Validation Error
```json
{
    "success": false,
    "message": "Validation failed",
    "data": {
        "email": "Email must be valid",
        "password": "Password must be at least 6 characters"
    }
}
```

---

# Postman Collection Setup

## Biến môi trường (Environment Variables)

Tạo các biến sau trong Postman Environment:

| Variable | Initial Value | Description |
|----------|---------------|-------------|
| base_url | http://localhost:8080 | API Base URL |
| admin_token | | Token của admin sau khi login |
| customer_token | | Token của customer sau khi login |

## Script tự động lưu token

Thêm vào tab **Tests** của request Login:

```javascript
if (pm.response.code === 200) {
    var jsonData = pm.response.json();
    if (jsonData.data && jsonData.data.token) {
        // Lưu token
        pm.environment.set("token", jsonData.data.token);
        
        // Lưu theo role
        if (jsonData.data.user.role === "ADMIN") {
            pm.environment.set("admin_token", jsonData.data.token);
        } else {
            pm.environment.set("customer_token", jsonData.data.token);
        }
    }
}
```

## Thứ tự test recommended

1. **Login Admin** → Lấy admin_token
2. **Register Customer** → Lấy customer_token
3. **Test Menu APIs** (GET - không cần auth)
4. **Test Customer APIs** (cần auth)
5. **Create Reservation** (customer)
6. **Add Items to Reservation** (customer)
7. **Confirm Reservation** (admin)
8. **Pay Reservation** (cần đổi status sang "seated" trước)
9. **Test Table APIs** (admin)

---

# Lưu ý quan trọng

1. **Token JWT** có thời hạn 24 giờ
2. **Response Login** bắt buộc có trường `student_id: "2251172240"`
3. **Categories hợp lệ:** Appetizer, Main Course, Dessert, Beverage, Soup
4. **Reservation statuses:** pending, confirmed, seated, completed, cancelled, no_show
5. **Payment methods:** cash, card, online
6. **Loyalty points:** 1 point = 1,000 VND, giảm tối đa 50%

