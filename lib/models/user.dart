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
}
