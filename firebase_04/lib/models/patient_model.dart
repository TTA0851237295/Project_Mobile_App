import 'package:cloud_firestore/cloud_firestore.dart';

class PatientModel {
  final String patientId;
  final String email;
  final String fullName;
  final String phoneNumber;
  final DateTime dateOfBirth;
  final String gender; // "male" | "female" | "other"
  final String address;
  final String? bloodType; // nullable
  final List<String> allergies; // array
  final String emergencyContact;
  final Timestamp createdAt;

  PatientModel({
    required this.patientId,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.dateOfBirth,
    required this.gender,
    required this.address,
    this.bloodType,
    required this.allergies,
    required this.emergencyContact,
    required this.createdAt,
  });

  // Convert from Firestore DocumentSnapshot to Model
  factory PatientModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return PatientModel(
      patientId: data['patientId'] ?? doc.id,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      dateOfBirth: (data['dateOfBirth'] as Timestamp).toDate(),
      gender: data['gender'] ?? 'other',
      address: data['address'] ?? '',
      bloodType: data['bloodType'], // nullable
      allergies: List<String>.from(data['allergies'] ?? []), // handle array
      emergencyContact: data['emergencyContact'] ?? '',
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  // Convert from Map to Model
  factory PatientModel.fromMap(Map<String, dynamic> data) {
    return PatientModel(
      patientId: data['patientId'] ?? '',
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      dateOfBirth: (data['dateOfBirth'] as Timestamp).toDate(),
      gender: data['gender'] ?? 'other',
      address: data['address'] ?? '',
      bloodType: data['bloodType'], // nullable
      allergies: List<String>.from(data['allergies'] ?? []), // handle array
      emergencyContact: data['emergencyContact'] ?? '',
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  // Convert Model to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'dateOfBirth': Timestamp.fromDate(dateOfBirth),
      'gender': gender,
      'address': address,
      'bloodType': bloodType, // nullable
      'allergies': allergies, // array
      'emergencyContact': emergencyContact,
      'createdAt': createdAt,
    };
  }

  // Copy with method for updates
  PatientModel copyWith({
    String? patientId,
    String? email,
    String? fullName,
    String? phoneNumber,
    DateTime? dateOfBirth,
    String? gender,
    String? address,
    String? bloodType,
    List<String>? allergies,
    String? emergencyContact,
    Timestamp? createdAt,
  }) {
    return PatientModel(
      patientId: patientId ?? this.patientId,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      bloodType: bloodType ?? this.bloodType,
      allergies: allergies ?? this.allergies,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

