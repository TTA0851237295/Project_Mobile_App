// Import thư viện 'io' để có thể nhận input từ người dùng
import 'dart:io';

void main() {
  // TODO 1: In ra màn hình "Ứng dụng Hello World đầu tiên!"
  print('Ứng dụng Hello World đầu tiên!');

  // TODO 2: Yêu cầu người dùng nhập tên
  print('Vui lòng nhập tên của bạn:');

  // TODO 3: Đọc tên người dùng nhập vào.
  // Gợi ý: Dùng stdin.readLineSync() và lưu vào biến 'name'.
  // Biến 'name' nên có kiểu String? (vì người dùng có thể không nhập gì)
  String? name = stdin.readLineSync(); //  (for 2.6)

  // TODO 4: Yêu cầu người dùng nhập tuổi
  print('Vui lòng nhập tuổi của bạn:');
  String? ageInput = stdin.readLineSync();

  // TODO 5: Chuyển đổi tuổi từ String? sang int.
  // Dùng int.parse(ageInput!) và xử lý trường hợp 'ageInput' là null hoặc không phải số.
  // Gợi ý: Dùng `??` để gán giá trị mặc định nếu null,
  // ví dụ: int age = int.parse(ageInput ?? '0');
  int age = int.parse(ageInput ?? '0');

  // TODO 6: Dùng câu lệnh điều khiển `if-else`
  // Nếu tuổi >= 18, in ra "Chào [tên], bạn là Người trưởng thành."
  // Nếu không, in ra "Chào [tên], bạn là Vị thành niên."
  if (age >= 18) {
    // TODO 6.1: In ra màn hình khi là người trưởng thành
    print("Chào $name, bạn là Người trưởng thành.");
  } else {
    // TODO 6.2: In ra màn hình khi là vị thành niên
    print("Chào $name, bạn là Vị thành niên.");
  }

  // TODO 7: Dùng vòng lặp `for`
  // In ra các số từ 1 đến tuổi của người dùng.
  print('In các số từ 1 đến $age của bạn:');
  for (int i = 1; i <= age; i++) {
    // TODO 7.1: In ra biến 'i'
    stdout.write('$i ');
  }
}
