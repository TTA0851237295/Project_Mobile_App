class MenuItem {
  final int id;
  final String name;
  final String? description;
  final String category;
  final double price;
  final String? imageUrl;
  final int? preparationTime;
  final bool isVegetarian;
  final bool isSpicy;
  final bool isAvailable;
  final double rating;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MenuItem({
    required this.id,
    required this.name,
    this.description,
    required this.category,
    required this.price,
    this.imageUrl,
    this.preparationTime,
    required this.isVegetarian,
    required this.isSpicy,
    required this.isAvailable,
    required this.rating,
    this.createdAt,
    this.updatedAt,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      category: json['category'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: json['image_url'],
      preparationTime: json['preparation_time'],
      isVegetarian: json['is_vegetarian'] ?? false,
      isSpicy: json['is_spicy'] ?? false,
      isAvailable: json['is_available'] ?? false,
      rating: (json['rating'] ?? 0).toDouble(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }
}

class MenuItemsResponse {
  final List<MenuItem> content;
  final int page;
  final int limit;
  final int totalElements;
  final int totalPages;
  final bool last;
  final bool first;

  MenuItemsResponse({
    required this.content,
    required this.page,
    required this.limit,
    required this.totalElements,
    required this.totalPages,
    required this.last,
    required this.first,
  });

  factory MenuItemsResponse.fromJson(Map<String, dynamic> json) {
    return MenuItemsResponse(
      content: (json['content'] as List<dynamic>?)
              ?.map((item) => MenuItem.fromJson(item))
              .toList() ??
          [],
      page: json['page'] ?? 0,
      limit: json['limit'] ?? 10,
      totalElements: json['total_elements'] ?? 0,
      totalPages: json['total_pages'] ?? 0,
      last: json['last'] ?? false,
      first: json['first'] ?? true,
    );
  }
}

