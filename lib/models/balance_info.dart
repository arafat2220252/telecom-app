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
}
