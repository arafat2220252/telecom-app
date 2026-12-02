class BalanceInfo {
  const BalanceInfo({
    required this.mainBalanceBdt,
    required this.mainBalanceExpiry,
    required this.internetVolumeMb,
    required this.internetVolumeFormatted,
    required this.internetExpiry,
    required this.minutesRemaining,
    required this.minutesExpiry,
    required this.smsRemaining,
    required this.smsExpiry,
    this.emergencyBalanceBdt = 0.0,
    this.totalInternetMb = 10240.0,
    this.totalMinutes = 300,
    this.totalSms = 500,
  });

  final double mainBalanceBdt;
  final String mainBalanceExpiry;
  final double internetVolumeMb;
  final String internetVolumeFormatted;
  final String internetExpiry;
  final int minutesRemaining;
  final String minutesExpiry;
  final int smsRemaining;
  final String smsExpiry;
  final double emergencyBalanceBdt;
  final double totalInternetMb;
  final int totalMinutes;
  final int totalSms;

  BalanceInfo copyWith({
    double? mainBalanceBdt,
    String? mainBalanceExpiry,
    double? internetVolumeMb,
    String? internetVolumeFormatted,
    String? internetExpiry,
    int? minutesRemaining,
    String? minutesExpiry,
    int? smsRemaining,
    String? smsExpiry,
    double? emergencyBalanceBdt,
    double? totalInternetMb,
    int? totalMinutes,
    int? totalSms,
  }) {
    return BalanceInfo(
      mainBalanceBdt: mainBalanceBdt ?? this.mainBalanceBdt,
      mainBalanceExpiry: mainBalanceExpiry ?? this.mainBalanceExpiry,
      internetVolumeMb: internetVolumeMb ?? this.internetVolumeMb,
      internetVolumeFormatted:
          internetVolumeFormatted ?? this.internetVolumeFormatted,
      internetExpiry: internetExpiry ?? this.internetExpiry,
      minutesRemaining: minutesRemaining ?? this.minutesRemaining,
      minutesExpiry: minutesExpiry ?? this.minutesExpiry,
      smsRemaining: smsRemaining ?? this.smsRemaining,
      smsExpiry: smsExpiry ?? this.smsExpiry,
      emergencyBalanceBdt: emergencyBalanceBdt ?? this.emergencyBalanceBdt,
      totalInternetMb: totalInternetMb ?? this.totalInternetMb,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      totalSms: totalSms ?? this.totalSms,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'mainBalanceBdt': mainBalanceBdt,
      'mainBalanceExpiry': mainBalanceExpiry,
      'internetVolumeMb': internetVolumeMb,
      'internetVolumeFormatted': internetVolumeFormatted,
      'internetExpiry': internetExpiry,
      'minutesRemaining': minutesRemaining,
      'minutesExpiry': minutesExpiry,
      'smsRemaining': smsRemaining,
      'smsExpiry': smsExpiry,
      'emergencyBalanceBdt': emergencyBalanceBdt,
      'totalInternetMb': totalInternetMb,
      'totalMinutes': totalMinutes,
      'totalSms': totalSms,
    };
  }

  factory BalanceInfo.fromMap(Map<String, dynamic> map) {
    return BalanceInfo(
      mainBalanceBdt: (map['mainBalanceBdt'] as num?)?.toDouble() ?? 184.50,
      mainBalanceExpiry:
          map['mainBalanceExpiry'] as String? ?? 'Valid till 28 Nov 2025',
      internetVolumeMb: (map['internetVolumeMb'] as num?)?.toDouble() ?? 4608.0,
      internetVolumeFormatted:
          map['internetVolumeFormatted'] as String? ?? '4.5 GB / 10 GB',
      internetExpiry: map['internetExpiry'] as String? ?? '7 Days left',
      minutesRemaining: (map['minutesRemaining'] as num?)?.toInt() ?? 180,
      minutesExpiry: map['minutesExpiry'] as String? ?? '10 Days left',
      smsRemaining: (map['smsRemaining'] as num?)?.toInt() ?? 450,
      smsExpiry: map['smsExpiry'] as String? ?? '30 Days left',
      emergencyBalanceBdt:
          (map['emergencyBalanceBdt'] as num?)?.toDouble() ?? 0.0,
      totalInternetMb: (map['totalInternetMb'] as num?)?.toDouble() ?? 10240.0,
      totalMinutes: (map['totalMinutes'] as num?)?.toInt() ?? 300,
      totalSms: (map['totalSms'] as num?)?.toInt() ?? 500,
    );
  }
}
