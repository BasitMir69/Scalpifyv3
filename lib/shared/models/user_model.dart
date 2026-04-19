class UserModel {
  final String uid;
  final String email;
  final String name;
  final String gender;
  final int age;
  final bool profileComplete;
  final String? photoUrl;

  const UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.gender,
    required this.age,
    this.profileComplete = false,
    this.photoUrl,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      gender: map['gender'] ?? '',
      age: map['age'] ?? 0,
      profileComplete: map['profileComplete'] ?? false,
      photoUrl: map['photoUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'gender': gender,
      'age': age,
      'profileComplete': profileComplete,
      'photoUrl': photoUrl,
    };
  }

  UserModel copyWith({
    String? name,
    String? gender,
    int? age,
    bool? profileComplete,
    String? photoUrl,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      profileComplete: profileComplete ?? this.profileComplete,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
