enum TransactionType {
  recharge,
  packPurchase,
  giftSent,
  balanceTransfer,
  pointsRedeem,
  emergencyLoan,
  flexiplan,
}

class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amountBdt,
    required this.dateText,
    required this.type,
    this.status = 'Success',
    this.recipientNumber,
  });

  final String id;
  final String title;
  final String subtitle;
  final double amountBdt;
  final String dateText;
  final TransactionType type;
  final String status;
  final String? recipientNumber;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'amountBdt': amountBdt,
      'dateText': dateText,
      'type': type.name,
      'status': status,
      if (recipientNumber != null && recipientNumber!.isNotEmpty)
        'recipientNumber': recipientNumber,
    };
  }

  factory TransactionItem.fromMap(Map<String, dynamic> map) {
    final typeName = map['type'] as String? ?? TransactionType.recharge.name;
    final resolvedType = TransactionType.values.firstWhere(
      (value) => value.name == typeName,
      orElse: () => TransactionType.recharge,
    );
    final recipient = map['recipientNumber'] as String?;
    return TransactionItem(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      subtitle: map['subtitle'] as String? ?? '',
      amountBdt: (map['amountBdt'] as num?)?.toDouble() ?? 0.0,
      dateText: map['dateText'] as String? ?? 'Just now',
      type: resolvedType,
      status: map['status'] as String? ?? 'Success',
      recipientNumber: (recipient == null || recipient.isEmpty)
          ? null
          : recipient,
    );
  }
}
