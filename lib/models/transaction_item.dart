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
}
