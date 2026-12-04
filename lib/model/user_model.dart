
class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String bio;
  final String address;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    this.phoneNumber = '',
    this.bio = '',
    this.address = '',
  });

  // Convert UserModel into a Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'bio': bio,
      'address': address,
    };
  }

  // Convert Firestore data into UserModel
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      bio: map['bio'] ?? '',
      address: map['address'] ?? '',
    );
  }
}
