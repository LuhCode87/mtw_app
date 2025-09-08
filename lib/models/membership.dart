class Membership {
  final String id;
  final String status; // 'Active', 'Pending', 'Suspended'
  final String branchName;
  final String branchLocation;
  final DateTime nextPaymentDate;
  final double nextPaymentAmount;
  final DateTime joinDate;

  Membership({
    required this.id,
    required this.status,
    required this.branchName,
    required this.branchLocation,
    required this.nextPaymentDate,
    required this.nextPaymentAmount,
    required this.joinDate,
  });

  // Mock data for demonstration
  static Membership mock() {
    return Membership(
      id: 'UN-2023-0456',
      status: 'Active',
      branchName: 'Construction Workers Union',
      branchLocation: 'New York City',
      nextPaymentDate: DateTime.now().add(Duration(days: 30)),
      nextPaymentAmount: 45.00,
      joinDate: DateTime(2021, 5, 15),
    );
  }
}
