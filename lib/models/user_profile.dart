// PURPOSE:  Describes a user's profile.
// USES:     Plain Dart.
// STRATEGY: A model with to/from map. Note: the screens currently read these values from the services instead.
// DOES:     Holds name, email, photo and preferences.

class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final int dailyCalorieGoal;
  final bool isDarkMode;
  final bool notificationsEnabled;
  final String unitSystem; // metric or imperial

  UserProfile({
    required this.uid,
    required this.email,
    this.displayName = 'Health Enthusiast',
    this.photoUrl,
    this.dailyCalorieGoal = 2000,
    this.isDarkMode = false,
    this.notificationsEnabled = true,
    this.unitSystem = 'metric',
  });

  UserProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    int? dailyCalorieGoal,
    bool? isDarkMode,
    bool? notificationsEnabled,
    String? unitSystem,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      unitSystem: unitSystem ?? this.unitSystem,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'dailyCalorieGoal': dailyCalorieGoal,
      'isDarkMode': isDarkMode,
      'notificationsEnabled': notificationsEnabled,
      'unitSystem': unitSystem,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? 'Health Enthusiast',
      photoUrl: map['photoUrl'],
      dailyCalorieGoal: (map['dailyCalorieGoal'] as num?)?.toInt() ?? 2000,
      isDarkMode: map['isDarkMode'] ?? false,
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      unitSystem: map['unitSystem'] ?? 'metric',
    );
  }
}
