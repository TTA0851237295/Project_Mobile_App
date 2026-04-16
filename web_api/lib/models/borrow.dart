import 'user.dart';
import 'book.dart';

class Borrow {
  final int id;
  final User user;
  final Book book;
  final String borrowDate;
  final String dueDate;
  final String? returnDate;
  final String status;
  final String? notes;
  final bool? isOverdue;
  final int? daysOverdue;
  final int? daysRemaining;

  Borrow({
    required this.id,
    required this.user,
    required this.book,
    required this.borrowDate,
    required this.dueDate,
    this.returnDate,
    required this.status,
    this.notes,
    this.isOverdue,
    this.daysOverdue,
    this.daysRemaining,
  });

  factory Borrow.fromJson(Map<String, dynamic> json) {
    return Borrow(
      id: json['id'] as int,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      book: Book.fromJson(json['book'] as Map<String, dynamic>),
      borrowDate: json['borrowDate'] as String,
      dueDate: json['dueDate'] as String,
      returnDate: json['returnDate'] as String?,
      status: json['status'] as String,
      notes: json['notes'] as String?,
      isOverdue: json['isOverdue'] as bool?,
      daysOverdue: json['daysOverdue'] as int?,
      daysRemaining: json['daysRemaining'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookId': book.id,
      'borrowDate': borrowDate,
      'dueDate': dueDate,
      'notes': notes,
    };
  }
}

