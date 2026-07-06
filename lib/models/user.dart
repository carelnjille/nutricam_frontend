// ============================================================
//  Modele User (cote application Flutter)
// ============================================================

class AppUser {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String role; // 'user' | 'personnel' | 'admin'
  final bool emailVerified;
  final int? age;
  final double? height;
  final double? weight;
  final String? gender;
  final String? activityLevel;
  final Map<String, dynamic> dailyLimits;
  final double massGoal;
  final List<String> intolerances;
  final List<String> goals;
  final String? statusRequest;
  final DateTime? trackingStartDate;

  AppUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    this.emailVerified = false,
    this.age,
    this.height,
    this.weight,
    this.gender,
    this.activityLevel,
    this.dailyLimits = const {},
    this.massGoal = 0,
    this.intolerances = const [],
    this.goals = const [],
    this.statusRequest,
    this.trackingStartDate,
  });

  bool get isAdmin => role == 'admin';
  bool get isPersonnel => role == 'personnel' || role == 'admin';

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['_id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      emailVerified: json['emailVerified'] ?? false,
      age: json['age'],
      height: (json['height'] as num?)?.toDouble(),
      weight: (json['weight'] as num?)?.toDouble(),
      gender: json['gender'],
      activityLevel: json['activityLevel'],
      dailyLimits: Map<String, dynamic>.from(json['dailyLimits'] ?? {}),
      massGoal: (json['massGoal'] as num?)?.toDouble() ?? 0,
      intolerances: List<String>.from(json['intolerances'] ?? []),
      goals: List<String>.from(json['goals'] ?? []),
      statusRequest: json['statusRequest'],
      trackingStartDate: json['trackingStartDate'] != null
          ? DateTime.tryParse(json['trackingStartDate'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'role': role,
        'emailVerified': emailVerified,
        'age': age,
        'height': height,
        'weight': weight,
        'gender': gender,
        'activityLevel': activityLevel,
        'dailyLimits': dailyLimits,
        'massGoal': massGoal,
        'intolerances': intolerances,
        'goals': goals,
        'statusRequest': statusRequest,
        'trackingStartDate': trackingStartDate?.toIso8601String(),
      };
}
