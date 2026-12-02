class User {
  const User({
    required this.phoneNumber,
    required this.name,
    this.userType = 'Prepaid',
    this.starStatus = 'Platinum Star',
    this.gpPoints = 1250,
    this.isEmergencyBalanceAvailable = true,
    this.email = '',
    this.avatarColorIndex = 0,
    this.avatarStyle = 'initials',
    this.avatarSeed = 1,
    this.avatarPhotoBase64 = '',
    this.autoPayEnabled = false,
    this.nidVerified = true,
    this.profileCompleted = false,
  });

  final String phoneNumber;
  final String name;
  final String userType;
  final String starStatus;
  final int gpPoints;
  final bool isEmergencyBalanceAvailable;
  final String email;
  final int avatarColorIndex;
  final String avatarStyle;
  final int avatarSeed;
  final String avatarPhotoBase64;
  final bool autoPayEnabled;
  final bool nidVerified;
  final bool profileCompleted;

  bool get hasCustomPhoto =>
      avatarStyle == 'photo' && avatarPhotoBase64.isNotEmpty;

  bool get hasAiAvatar => avatarStyle.startsWith('ai_');

  bool get hasPortraitAvatar => avatarStyle.startsWith('portrait_');

  String get initials {
    final parts = name
        .trim()
        .split(' ')
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return '${parts[0].substring(0, 1)}${parts[1].substring(0, 1)}'
          .toUpperCase();
    }
    if (parts.isNotEmpty) {
      return parts[0]
          .substring(0, parts[0].length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return 'GP';
  }

  User copyWith({
    String? phoneNumber,
    String? name,
    String? userType,
    String? starStatus,
    int? gpPoints,
    bool? isEmergencyBalanceAvailable,
    String? email,
    int? avatarColorIndex,
    String? avatarStyle,
    int? avatarSeed,
    String? avatarPhotoBase64,
    bool? autoPayEnabled,
    bool? nidVerified,
    bool? profileCompleted,
  }) {
    return User(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      name: name ?? this.name,
      userType: userType ?? this.userType,
      starStatus: starStatus ?? this.starStatus,
      gpPoints: gpPoints ?? this.gpPoints,
      isEmergencyBalanceAvailable:
          isEmergencyBalanceAvailable ?? this.isEmergencyBalanceAvailable,
      email: email ?? this.email,
      avatarColorIndex: avatarColorIndex ?? this.avatarColorIndex,
      avatarStyle: avatarStyle ?? this.avatarStyle,
      avatarSeed: avatarSeed ?? this.avatarSeed,
      avatarPhotoBase64: avatarPhotoBase64 ?? this.avatarPhotoBase64,
      autoPayEnabled: autoPayEnabled ?? this.autoPayEnabled,
      nidVerified: nidVerified ?? this.nidVerified,
      profileCompleted: profileCompleted ?? this.profileCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'phoneNumber': phoneNumber,
      'name': name,
      'userType': userType,
      'starStatus': starStatus,
      'gpPoints': gpPoints,
      'isEmergencyBalanceAvailable': isEmergencyBalanceAvailable,
      'email': email,
      'avatarColorIndex': avatarColorIndex,
      'avatarStyle': avatarStyle,
      'avatarSeed': avatarSeed,
      'avatarPhotoBase64': avatarPhotoBase64,
      'autoPayEnabled': autoPayEnabled,
      'nidVerified': nidVerified,
      'profileCompleted': profileCompleted,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      phoneNumber: map['phoneNumber'] as String? ?? '01700000000',
      name: map['name'] as String? ?? 'GP Member',
      userType: map['userType'] as String? ?? 'Prepaid',
      starStatus: map['starStatus'] as String? ?? 'Silver Star',
      gpPoints: (map['gpPoints'] as num?)?.toInt() ?? 500,
      isEmergencyBalanceAvailable:
          map['isEmergencyBalanceAvailable'] as bool? ?? true,
      email: map['email'] as String? ?? '',
      avatarColorIndex: (map['avatarColorIndex'] as num?)?.toInt() ?? 0,
      avatarStyle: map['avatarStyle'] as String? ?? 'initials',
      avatarSeed: (map['avatarSeed'] as num?)?.toInt() ?? 1,
      avatarPhotoBase64: map['avatarPhotoBase64'] as String? ?? '',
      autoPayEnabled: map['autoPayEnabled'] as bool? ?? false,
      nidVerified: map['nidVerified'] as bool? ?? true,
      profileCompleted: map['profileCompleted'] as bool? ?? false,
    );
  }
}
