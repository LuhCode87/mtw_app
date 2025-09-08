import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/membership.dart';

class MembershipScreen extends StatelessWidget {
  final Membership membership = Membership.mock();

  MembershipScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dateFormat = DateFormat('MMMM d, y');

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Membership'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            _buildStatusCard(theme, isDark),
            const SizedBox(height: 24),
            
            // Member Information
            Text('Member Information', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            _buildInfoItem('Membership ID', membership.id),
            _buildInfoItem('Branch', '${membership.branchName} (${membership.branchLocation})'),
            _buildInfoItem('Member Since', dateFormat.format(membership.joinDate)),
            const SizedBox(height: 24),
            
            // Payment Information
            Text('Payment Information', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            _buildInfoItem('Next Payment Date', dateFormat.format(membership.nextPaymentDate)),
            _buildInfoItem('Next Payment Amount', '\$${membership.nextPaymentAmount.toStringAsFixed(2)}'),
            const SizedBox(height: 32),
            
            // Quick Actions
            Text('Quick Actions', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            _buildActionButton(
              context,
              icon: Icons.autorenew,
              label: 'Renew Membership',
              onPressed: () {},
            ),
            const SizedBox(height: 8),
            _buildActionButton(
              context,
              icon: Icons.edit,
              label: 'Update Details',
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(ThemeData theme, bool isDark) {
    Color statusColor;
    switch (membership.status) {
      case 'Active':
        statusColor = Colors.green;
        break;
      case 'Pending':
        statusColor = Colors.orange;
        break;
      case 'Suspended':
        statusColor = Colors.red;
        break;
      default:
        statusColor = theme.primaryColor;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: const Offset(2, 2),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              membership.status,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Spacer(),
          Icon(Icons.verified, color: theme.primaryColor),
          const SizedBox(width: 8),
          Text(
            'Verified Member',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      onPressed: onPressed,
    );
  }
}
