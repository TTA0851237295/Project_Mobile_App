void main() {
  // TODO 6: Khởi tạo một đối tượng SinhVien tên là 'sv1'
  // Sử dụng constructor 'SinhVien()' bạn đã tạo
  // Gán các giá trị: '220011', 'Nguyễn Văn A', 8.5
  SinhVien sv1 = SinhVien('220011', 'Nguyễn Văn A', 8.5);

  // TODO 7: Gọi phương thức 'inThongTin()' từ đối tượng 'sv1'
  sv1.inThongTin();

  // TODO 8 (Nâng cao): Khởi tạo một đối tượng 'sv2'
  // dùng 'Named Constructor' SinhVien.khoiTaoKhongDiem()
  // Gán giá trị: '220012', 'Trần Thị B'
  SinhVien sv2 = SinhVien.khoiTaoKhongDiem('220012', 'Trần Thị B');

  // TODO 9 (Nâng cao): Gọi phương thức 'inThongTin()' từ 'sv2'
  sv2.inThongTin();
}

class SinhVien {
  // TODO 1: Khai báo 3 thuộc tính (properties)
  // Các thuộc tính này nên là 'private'
  // 1. _maSV (String)
  // 2. _hoTen (String)
  // 3. _diemTB (double)
  String _maSV;
  String _hoTen;
  double _diemTB;

  // TODO 2: Tạo constructor mặc định
  // Sử dụng cú pháp 'this.' của Dart để gán giá trị
  // cho 3 thuộc tính private ở trên
  SinhVien(this._maSV, this._hoTen, this._diemTB);

  // TODO 3 (Nâng cao): Tạo một 'Named Constructor' tên là 'khoiTaoKhongDiem'
  // Constructor này nhận vào 'maSV' và 'hoTen',
  // sau đó gán _diemTB = 0.0
  // Gợi ý: Dùng cú pháp `SinhVien.khoiTaoKhongDiem(...) : ...`
  SinhVien.khoiTaoKhongDiem(String maSV, String hoTen)
      : _maSV = maSV,
        _hoTen = hoTen,
        _diemTB = 0.0;

  // TODO 4: Tạo một phương thức (method) 'inThongTin()'
  // Phương thức này không trả về gì cả (void)
  // và in ra thông tin sinh viên theo dạng:
  // "MSSV: [_maSV] - Họ tên: [_hoTen] - Điểm TB: [_diemTB]"
  void inThongTin() {
    print("MSSV: $_maSV - Họ tên: $_hoTen - Điểm TB: $_diemTB");
  }

  // TODO 5 (Nâng cao): Tạo một 'getter' cho _diemTB
  // cho phép bên ngoài đọc được điểm, nhưng không sửa được
  // Gợi ý: double get diemTB => _diemTB;
  double get diemTB => _diemTB;
}
