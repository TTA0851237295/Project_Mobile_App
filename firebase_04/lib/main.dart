import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';

// import service của bạn
import 'services/firestore_service.dart';
import 'services/auth_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Vietnamese locale
  await initializeDateFormatting('vi', null);

  // Seed dữ liệu: patients / doctors / appointments
  // Uncomment this line if you want to seed data on first run
  // await _seedClinicData();

  runApp(const MyApp());
}

Future<void> _clearOldData(FirestoreService service) async {
  print('🗑️  Đang xóa dữ liệu cũ...');

  try {
    // Xóa appointments cũ
    final oldAppointments = await service.appointmentsCol.get();
    for (var doc in oldAppointments.docs) {
      await doc.reference.delete();
    }

    // Xóa patients cũ
    final oldPatients = await service.patientsCol.get();
    for (var doc in oldPatients.docs) {
      await doc.reference.delete();
    }

    // Xóa doctors cũ
    final oldDoctors = await service.doctorsCol.get();
    for (var doc in oldDoctors.docs) {
      await doc.reference.delete();
    }

    print('✅ Đã xóa dữ liệu cũ!');
  } catch (e) {
    print('⚠️  Lỗi khi xóa dữ liệu cũ (có thể chưa có dữ liệu): $e');
  }
}

Future<void> _seedClinicData() async {
  final service = FirestoreService();

  try {
    print('📝 Bắt đầu tạo dữ liệu mẫu...');

    // Xóa dữ liệu cũ trước
    await _clearOldData(service);

    // ============ TẠO 5 PATIENTS ============
    print('\n👥 Đang tạo 5 bệnh nhân...');

    await service.createPatient(
      patientId: "p001",
      email: "nguyenvana@gmail.com",
      fullName: "Nguyễn Văn A",
      phoneNumber: "0900000001",
      dateOfBirth: DateTime(1990, 5, 10),
      gender: "male",
      address: "123 Nguyễn Trãi, Thanh Xuân, Hà Nội",
      bloodType: "O",
      allergies: ["Peanuts", "Dust"],
      emergencyContact: "0909999001",
    );

    await service.createPatient(
      patientId: "p002",
      email: "tranthib@gmail.com",
      fullName: "Trần Thị B",
      phoneNumber: "0900000002",
      dateOfBirth: DateTime(1985, 8, 15),
      gender: "female",
      address: "456 Láng Hạ, Đống Đa, Hà Nội",
      bloodType: "A",
      allergies: ["Penicillin"],
      emergencyContact: "0909999002",
    );

    await service.createPatient(
      patientId: "p003",
      email: "levanc@gmail.com",
      fullName: "Lê Văn C",
      phoneNumber: "0900000003",
      dateOfBirth: DateTime(1995, 3, 20),
      gender: "male",
      address: "789 Giải Phóng, Hai Bà Trưng, Hà Nội",
      bloodType: "B",
      allergies: [],
      emergencyContact: "0909999003",
    );

    await service.createPatient(
      patientId: "p004",
      email: "phamthid@gmail.com",
      fullName: "Phạm Thị D",
      phoneNumber: "0900000004",
      dateOfBirth: DateTime(2000, 12, 5),
      gender: "female",
      address: "321 Cầu Giấy, Cầu Giấy, Hà Nội",
      bloodType: "AB",
      allergies: ["Seafood", "Pollen"],
      emergencyContact: "0909999004",
    );

    await service.createPatient(
      patientId: "p005",
      email: "hoangvane@gmail.com",
      fullName: "Hoàng Văn E",
      phoneNumber: "0900000005",
      dateOfBirth: DateTime(1988, 7, 25),
      gender: "male",
      address: "654 Hoàng Quốc Việt, Bắc Từ Liêm, Hà Nội",
      bloodType: "O",
      allergies: ["Aspirin"],
      emergencyContact: "0909999005",
    );

    print('✅ Đã tạo 5 bệnh nhân!');

    // ============ TẠO 8 DOCTORS ============
    print('\n👨‍⚕️ Đang tạo 8 bác sĩ...');

    await service.createDoctor(
      doctorId: "d001",
      email: "dr.tranhung@clinic.com",
      fullName: "BS. Trần Văn Hùng",
      phoneNumber: "0911000001",
      specialization: "Cardiology",
      qualification: "MD, PhD",
      experience: 12,
      consultationFee: 350000,
      availableDays: ["Monday", "Wednesday", "Friday"],
      availableTimeSlots: ["09:00", "10:00", "14:00", "15:00"],
      rating: 4.8,
      isActive: true,
    );

    await service.createDoctor(
      doctorId: "d002",
      email: "dr.nguyenlan@clinic.com",
      fullName: "BS. Nguyễn Thị Lan",
      phoneNumber: "0911000002",
      specialization: "Pediatrics",
      qualification: "MD",
      experience: 8,
      consultationFee: 300000,
      availableDays: ["Monday", "Tuesday", "Thursday", "Friday"],
      availableTimeSlots: ["08:00", "09:00", "10:00", "14:00"],
      rating: 4.9,
      isActive: true,
    );

    await service.createDoctor(
      doctorId: "d003",
      email: "dr.leminh@clinic.com",
      fullName: "BS. Lê Văn Minh",
      phoneNumber: "0911000003",
      specialization: "Orthopedics",
      qualification: "MD, MSc",
      experience: 10,
      consultationFee: 400000,
      availableDays: ["Tuesday", "Wednesday", "Saturday"],
      availableTimeSlots: ["09:00", "10:00", "11:00", "15:00"],
      rating: 4.7,
      isActive: true,
    );

    await service.createDoctor(
      doctorId: "d004",
      email: "dr.phamhuong@clinic.com",
      fullName: "BS. Phạm Thị Hương",
      phoneNumber: "0911000004",
      specialization: "Dermatology",
      qualification: "MD",
      experience: 6,
      consultationFee: 280000,
      availableDays: ["Monday", "Wednesday", "Thursday", "Friday"],
      availableTimeSlots: ["08:00", "09:00", "13:00", "14:00"],
      rating: 4.6,
      isActive: true,
    );

    await service.createDoctor(
      doctorId: "d005",
      email: "dr.vutuan@clinic.com",
      fullName: "BS. Vũ Văn Tuấn",
      phoneNumber: "0911000005",
      specialization: "Neurology",
      qualification: "MD, PhD",
      experience: 15,
      consultationFee: 450000,
      availableDays: ["Tuesday", "Thursday", "Friday"],
      availableTimeSlots: ["09:00", "10:00", "14:00", "16:00"],
      rating: 4.9,
      isActive: true,
    );

    await service.createDoctor(
      doctorId: "d006",
      email: "dr.doanmai@clinic.com",
      fullName: "BS. Đoàn Thị Mai",
      phoneNumber: "0911000006",
      specialization: "Ophthalmology",
      qualification: "MD",
      experience: 7,
      consultationFee: 320000,
      availableDays: ["Monday", "Tuesday", "Wednesday", "Saturday"],
      availableTimeSlots: ["08:00", "09:00", "10:00", "13:00"],
      rating: 4.5,
      isActive: true,
    );

    await service.createDoctor(
      doctorId: "d007",
      email: "dr.buiquang@clinic.com",
      fullName: "BS. Bùi Văn Quang",
      phoneNumber: "0911000007",
      specialization: "ENT",
      qualification: "MD, MSc",
      experience: 9,
      consultationFee: 310000,
      availableDays: ["Wednesday", "Thursday", "Friday", "Saturday"],
      availableTimeSlots: ["09:00", "10:00", "14:00", "15:00"],
      rating: 4.7,
      isActive: true,
    );

    await service.createDoctor(
      doctorId: "d008",
      email: "dr.dangthao@clinic.com",
      fullName: "BS. Đặng Thị Thảo",
      phoneNumber: "0911000008",
      specialization: "Gastroenterology",
      qualification: "MD",
      experience: 11,
      consultationFee: 380000,
      availableDays: ["Monday", "Tuesday", "Thursday", "Friday"],
      availableTimeSlots: ["08:00", "09:00", "13:00", "14:00", "15:00"],
      rating: 4.8,
      isActive: true,
    );

    print('✅ Đã tạo 8 bác sĩ!');

    // ============ TẠO 12 APPOINTMENTS ============
    print('\n📅 Đang tạo 12 cuộc hẹn...');

    final now = DateTime.now();

    // Tìm các ngày trong tuần tới phù hợp với available days
    DateTime nextMonday = now;
    while (nextMonday.weekday != DateTime.monday) {
      nextMonday = nextMonday.add(const Duration(days: 1));
    }
    final nextTuesday = nextMonday.add(const Duration(days: 1));
    final nextWednesday = nextMonday.add(const Duration(days: 2));
    final nextThursday = nextMonday.add(const Duration(days: 3));
    final nextFriday = nextMonday.add(const Duration(days: 4));

    // Ngày quá khứ cho appointments đã hoàn thành
    DateTime lastMonday = now.subtract(const Duration(days: 7));
    while (lastMonday.weekday != DateTime.monday) {
      lastMonday = lastMonday.subtract(const Duration(days: 1));
    }
    final lastTuesday = lastMonday.add(const Duration(days: 1));
    final lastWednesday = lastMonday.add(const Duration(days: 2));

    int appointmentCount = 0;

    // A001 - d001 available: Monday, Wednesday, Friday - Scheduled
    print('  Tạo appointment 1/12...');
    await service.createAppointment(
      appointmentId: "a001",
      patientId: "p001",
      doctorId: "d001", // available: Monday, Wednesday, Friday
      appointmentDateTime: nextMonday,
      appointmentTime: "09:00",
      reason: "Khám tim định kỳ",
    );
    appointmentCount++;
    print('  ✓ A001 created (1/12)');

    // A002 - d002 available: Monday, Tuesday, Thursday, Friday - Confirmed
    print('  Tạo appointment 2/12...');
    await service.createAppointment(
      appointmentId: "a002",
      patientId: "p002",
      doctorId: "d002", // available: Monday, Tuesday, Thursday, Friday
      appointmentDateTime: nextMonday,
      appointmentTime: "08:00",
      reason: "Khám sức khỏe cho bé",
    );
    await service.updateAppointmentStatus(
      appointmentId: "a002",
      status: "confirmed",
    );
    appointmentCount++;
    print('  ✓ A002 created (2/12)');

    // A003 - d003 available: Tuesday, Wednesday, Saturday - Completed (quá khứ)
    print('  Tạo appointment 3/12...');
    await service.createAppointment(
      appointmentId: "a003",
      patientId: "p003",
      doctorId: "d003", // available: Tuesday, Wednesday, Saturday
      appointmentDateTime: lastTuesday, // Tuesday trong quá khứ
      appointmentTime: "09:00",
      reason: "Đau khớp gối",
    );
    await service.updateAppointmentStatus(
      appointmentId: "a003",
      status: "completed",
      diagnosis: "Viêm khớp nhẹ",
      prescription: "Thuốc giảm đau, nghỉ ngơi",
      notes: "Tái khám sau 2 tuần",
    );
    appointmentCount++;
    print('  ✓ A003 created (3/12)');

    // A004 - d004 available: Monday, Wednesday, Thursday, Friday - Scheduled
    print('  Tạo appointment 4/12...');
    await service.createAppointment(
      appointmentId: "a004",
      patientId: "p004",
      doctorId: "d004", // available: Monday, Wednesday, Thursday, Friday
      appointmentDateTime: nextWednesday,
      appointmentTime: "08:00",
      reason: "Mụn trứng cá",
    );
    appointmentCount++;
    print('  ✓ A004 created (4/12)');

    // A005 - d005 available: Tuesday, Thursday, Friday - Confirmed
    print('  Tạo appointment 5/12...');
    await service.createAppointment(
      appointmentId: "a005",
      patientId: "p005",
      doctorId: "d005", // available: Tuesday, Thursday, Friday
      appointmentDateTime: nextTuesday,
      appointmentTime: "09:00",
      reason: "Đau đầu thường xuyên",
    );
    await service.updateAppointmentStatus(
      appointmentId: "a005",
      status: "confirmed",
    );
    appointmentCount++;
    print('  ✓ A005 created (5/12)');

    // A006 - d006 available: Monday, Tuesday, Wednesday, Saturday - Completed (quá khứ)
    print('  Tạo appointment 6/12...');
    await service.createAppointment(
      appointmentId: "a006",
      patientId: "p001",
      doctorId: "d006", // available: Monday, Tuesday, Wednesday, Saturday
      appointmentDateTime: lastMonday, // Monday trong quá khứ
      appointmentTime: "08:00",
      reason: "Khám mắt",
    );
    await service.updateAppointmentStatus(
      appointmentId: "a006",
      status: "completed",
      diagnosis: "Cận thị nhẹ",
      prescription: "Kính cận -1.5",
      notes: "Tái khám sau 6 tháng",
    );
    appointmentCount++;
    print('  ✓ A006 created (6/12)');

    // A007 - d001 available: Monday, Wednesday, Friday - Cancelled
    print('  Tạo appointment 7/12...');
    await service.createAppointment(
      appointmentId: "a007",
      patientId: "p002",
      doctorId: "d001", // available: Monday, Wednesday, Friday
      appointmentDateTime: nextWednesday,
      appointmentTime: "14:00",
      reason: "Tái khám",
    );
    await service.updateAppointmentStatus(
      appointmentId: "a007",
      status: "cancelled",
      notes: "Bệnh nhân hủy",
    );
    appointmentCount++;
    print('  ✓ A007 created (7/12)');

    // A008 - d007 available: Wednesday, Thursday, Friday, Saturday - Scheduled
    print('  Tạo appointment 8/12...');
    await service.createAppointment(
      appointmentId: "a008",
      patientId: "p003",
      doctorId: "d007", // available: Wednesday, Thursday, Friday, Saturday
      appointmentDateTime: nextWednesday,
      appointmentTime: "09:00",
      reason: "Viêm họng",
    );
    appointmentCount++;
    print('  ✓ A008 created (8/12)');

    // A009 - d008 available: Monday, Tuesday, Thursday, Friday - Confirmed
    print('  Tạo appointment 9/12...');
    await service.createAppointment(
      appointmentId: "a009",
      patientId: "p004",
      doctorId: "d008", // available: Monday, Tuesday, Thursday, Friday
      appointmentDateTime: nextThursday,
      appointmentTime: "08:00",
      reason: "Đau bụng",
    );
    await service.updateAppointmentStatus(
      appointmentId: "a009",
      status: "confirmed",
    );
    appointmentCount++;
    print('  ✓ A009 created (9/12)');

    // A010 - d004 available: Monday, Wednesday, Thursday, Friday - Completed (quá khứ)
    print('  Tạo appointment 10/12...');
    await service.createAppointment(
      appointmentId: "a010",
      patientId: "p005",
      doctorId: "d004", // available: Monday, Wednesday, Thursday, Friday
      appointmentDateTime: lastWednesday, // Wednesday trong quá khứ
      appointmentTime: "09:00",
      reason: "Dị ứng da",
    );
    await service.updateAppointmentStatus(
      appointmentId: "a010",
      status: "completed",
      diagnosis: "Dị ứng thực phẩm",
      prescription: "Thuốc kháng histamine",
      notes: "Tránh hải sản",
    );
    appointmentCount++;
    print('  ✓ A010 created (10/12)');

    // A011 - d008 available: Monday, Tuesday, Thursday, Friday - Scheduled
    print('  Tạo appointment 11/12...');
    await service.createAppointment(
      appointmentId: "a011",
      patientId: "p001",
      doctorId: "d008", // available: Monday, Tuesday, Thursday, Friday
      appointmentDateTime: nextFriday,
      appointmentTime: "14:00",
      reason: "Khó tiêu",
    );
    appointmentCount++;
    print('  ✓ A011 created (11/12)');

    // A012 - d002 available: Monday, Tuesday, Thursday, Friday - Confirmed
    print('  Tạo appointment 12/12...');
    await service.createAppointment(
      appointmentId: "a012",
      patientId: "p003",
      doctorId: "d002", // available: Monday, Tuesday, Thursday, Friday
      appointmentDateTime: nextFriday,
      appointmentTime: "09:00",
      reason: "Khám tổng quát",
    );
    await service.updateAppointmentStatus(
      appointmentId: "a012",
      status: "confirmed",
    );
    appointmentCount++;
    print('  ✓ A012 created (12/12)');

    print('✅ Đã tạo $appointmentCount/12 cuộc hẹn!');

    print('\n🎉 HOÀN THÀNH TẠO DỮ LIỆU MẪU!');
    print('📊 Tổng kết:');
    print('   - 5 Patients');
    print('   - 8 Doctors (8 chuyên khoa)');
    print('   - 12 Appointments (nhiều trạng thái)');

  } catch (e, stackTrace) {
    print('❌ Lỗi khi tạo dữ liệu: $e');
    print('Stack trace: $stackTrace');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clinic Management - 2151061234',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
        cardTheme: const CardThemeData(
          elevation: 2,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      home: StreamBuilder(
        stream: AuthService().authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData) {
            return const HomeScreen();
          }

          return const LoginScreen();
        },
      ),
    );
  }
}
