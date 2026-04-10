class UserProfile {
  const UserProfile({
    required this.userId,
    required this.name,
    required this.age,
    required this.gender,
    required this.occupation,
    required this.sleepHours,
    required this.stressLevel,
    this.medicalBackground,
  });

  final String userId;
  final String name;
  final int age;
  final String gender;
  final String occupation;
  final double sleepHours;
  final int stressLevel;
  final String? medicalBackground;

  UserProfile copyWith({
    String? name,
    int? age,
    String? gender,
    String? occupation,
    double? sleepHours,
    int? stressLevel,
    String? medicalBackground,
  }) {
    return UserProfile(
      userId: userId,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      occupation: occupation ?? this.occupation,
      sleepHours: sleepHours ?? this.sleepHours,
      stressLevel: stressLevel ?? this.stressLevel,
      medicalBackground: medicalBackground ?? this.medicalBackground,
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'name': name,
        'age': age,
        'gender': gender,
        'occupation': occupation,
        'sleepHours': sleepHours,
        'stressLevel': stressLevel,
        'medicalBackground': medicalBackground,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      userId: json['userId'] as String,
      name: json['name'] as String? ?? '',
      age: json['age'] as int? ?? 0,
      gender: json['gender'] as String? ?? '',
      occupation: json['occupation'] as String? ?? '',
      sleepHours: (json['sleepHours'] as num? ?? 0).toDouble(),
      stressLevel: json['stressLevel'] as int? ?? 0,
      medicalBackground: json['medicalBackground'] as String?,
    );
  }
}
