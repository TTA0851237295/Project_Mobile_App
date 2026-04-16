// Cấu hình URL cho backend API
// Tự động phát hiện platform và dùng URL phù hợp

import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

class ApiConfig {
  // CHỌN MỘT TRONG CÁC URL SAU:

  // 1. Cho Android Emulator
  static const String ANDROID_EMULATOR = 'http://10.0.2.2:8080/api';

  // 2. Cho iOS Simulator / Web / Desktop
  static const String LOCALHOST = 'http://localhost:8080/api';

  // 3. Cho thiết bị thật (thay YOUR_IP bằng IP máy tính của bạn)
  // Chạy 'ipconfig' trong cmd để xem IP
  static const String PHYSICAL_DEVICE = 'http://192.168.1.100:8080/api';

  // URL HIỆN TẠI ĐANG DÙNG - TỰ ĐỘNG PHÁT HIỆN PLATFORM:
  static String get baseUrl {
    // Nếu chạy trên Web hoặc Desktop -> dùng localhost
    if (kIsWeb) {
      return LOCALHOST; // Web phải dùng localhost
    }

    // Nếu chạy trên mobile
    try {
      if (Platform.isAndroid) {
        return ANDROID_EMULATOR; // Android Emulator dùng 10.0.2.2
      } else if (Platform.isIOS) {
        return LOCALHOST; // iOS Simulator dùng localhost
      }
    } catch (e) {
      // Fallback nếu không xác định được platform
      return LOCALHOST;
    }

    return LOCALHOST;
  }

  // Hướng dẫn:
  // - Flutter Web: Tự động dùng localhost
  // - Android Emulator: Tự động dùng 10.0.2.2
  // - iOS Simulator: Tự động dùng localhost
  // - Thiết bị thật: Cần thay đổi PHYSICAL_DEVICE và chỉnh baseUrl getter
}

