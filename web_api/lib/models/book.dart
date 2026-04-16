class Book {
  final int? id;
  final String title;
  final String author;
  final String isbn;
  final String category;
  final String? description;
  final int totalCopies;
  final int availableCopies;
  final int? publishedYear;
  final String? publisher;

  Book({
    this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.category,
    this.description,
    required this.totalCopies,
    required this.availableCopies,
    this.publishedYear,
    this.publisher,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      isbn: json['isbn'],
      category: json['category'],
      description: json['description'],
      totalCopies: json['totalCopies'],
      availableCopies: json['availableCopies'],
      publishedYear: json['publishedYear'],
      publisher: json['publisher'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'author': author,
      'isbn': isbn,
      'category': category,
      'description': description,
      'totalCopies': totalCopies,
      'availableCopies': availableCopies,
      'publishedYear': publishedYear,
      'publisher': publisher,
    };
  }
}