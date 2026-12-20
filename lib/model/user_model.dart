class UserModel {
  final String uid;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String bio;
  final String address;
  final String? profileImageUrl;

  UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    this.phoneNumber = '',
    this.bio = '',
    this.address = '',
    this.profileImageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'bio': bio,
      'address': address,
      'profileImageUrl': profileImageUrl,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      bio: map['bio'] ?? '',
      address: map['address'] ?? '',
      profileImageUrl: map['profileImageUrl'],
    );
  }
}
