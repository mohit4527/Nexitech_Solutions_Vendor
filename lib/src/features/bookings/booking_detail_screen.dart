import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Booking detail screen showing complete booking information
class BookingDetailScreen extends ConsumerWidget {
  final String bookingId;

  const BookingDetailScreen({
    super.key,
    required this.bookingId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mock booking data - in real app, fetch from provider
    final booking = _getMockBooking(bookingId);

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Booking Not Found'),
          backgroundColor: const Color(0xFFE53935),
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text('Booking not found'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Booking #${booking['id']}'),
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton(
            onSelected: (value) {
              switch (value) {
                case 'call':
                  _callCustomer(booking['customerPhone'] as String);
                  break;
                case 'reschedule':
                  _showRescheduleDialog(context, booking);
                  break;
                case 'cancel':
                  _showCancelDialog(context, booking);
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'call',
                child: Row(
                  children: [
                    Icon(Icons.call, size: 20),
                    SizedBox(width: 8),
                    Text('Call Customer'),
                  ],
                ),
              ),
              if (booking['status'] != 'completed' &&
                  booking['status'] != 'cancelled')
                const PopupMenuItem(
                  value: 'reschedule',
                  child: Row(
                    children: [
                      Icon(Icons.schedule, size: 20),
                      SizedBox(width: 8),
                      Text('Reschedule'),
                    ],
                  ),
                ),
              if (booking['status'] == 'pending' ||
                  booking['status'] == 'confirmed')
                const PopupMenuItem(
                  value: 'cancel',
                  child: Row(
                    children: [
                      Icon(Icons.cancel, size: 20, color: Colors.green),
                      SizedBox(width: 8),
                      Text('Cancel Booking',
                          style: TextStyle(color: Colors.green)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            _StatusCard(booking: booking),
            const SizedBox(height: 16),

            // Customer Information
            _CustomerInfoCard(booking: booking),
            const SizedBox(height: 16),

            // Service Details
            _ServiceDetailsCard(booking: booking),
            const SizedBox(height: 16),

            // Booking Timeline
            _BookingTimelineCard(booking: booking),
            const SizedBox(height: 16),

            // Payment Information
            _PaymentInfoCard(booking: booking),
            const SizedBox(height: 24),

            // Action Buttons
            if (booking['status'] == 'pending')
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _rejectBooking(context, booking),
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.green),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _acceptBooking(context, booking),
                      icon: const Icon(Icons.check),
                      label: const Text('Accept'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              )
            else if (booking['status'] == 'confirmed')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _markCompleted(context, booking),
                  icon: const Icon(Icons.done_all),
                  label: const Text('Mark as Completed'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic>? _getMockBooking(String id) {
    // Mock data - replace with actual data fetching
    final bookings = {
      '1': {
        'id': '1',
        'customerName': 'Priya Sharma',
        'customerPhone': '+91 9876543210',
        'customerEmail': 'priya.sharma@email.com',
        'serviceName': 'Hair Cut & Style',
        'serviceCategory': 'Haircut',
        'date': '2024-11-21',
        'time': '10:30 AM',
        'duration': 45,
        'amount': 299,
        'status': 'pending',
        'notes': 'First time customer, prefers layered cut',
        'customerImage': null,
        'bookingDate': '2024-11-20',
        'paymentMethod': 'Online',
        'staffAssigned': 'Not Assigned',
      },
      '2': {
        'id': '2',
        'customerName': 'Ankita Singh',
        'customerPhone': '+91 8765432109',
        'customerEmail': 'ankita.singh@email.com',
        'serviceName': 'Spa & Massage',
        'serviceCategory': 'Spa',
        'date': '2024-11-21',
        'time': '2:00 PM',
        'duration': 60,
        'amount': 799,
        'status': 'confirmed',
        'notes': 'Regular customer, allergic to certain oils',
        'customerImage': null,
        'bookingDate': '2024-11-19',
        'paymentMethod': 'Cash',
        'staffAssigned': 'Meera (Spa Specialist)',
      },
    };

    return bookings[id];
  }

  void _callCustomer(String phoneNumber) {
    // TODO: Implement phone call functionality
    debugPrint('Calling $phoneNumber');
  }

  void _showRescheduleDialog(
      BuildContext context, Map<String, dynamic> booking) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reschedule Booking'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Select new date and time for this booking.'),
            SizedBox(height: 16),
            // TODO: Add date/time picker
            Text('Date & Time picker will be implemented here'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Booking rescheduled successfully!')),
              );
            },
            child: const Text('Reschedule'),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context, Map<String, dynamic> booking) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: const Text('Are you sure you want to cancel this booking?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop(); // Go back to bookings list
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Booking cancelled successfully!'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text('Yes, Cancel',
                style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  void _acceptBooking(BuildContext context, Map<String, dynamic> booking) {
    context.pop(); // Go back to bookings list
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Booking accepted successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _rejectBooking(BuildContext context, Map<String, dynamic> booking) {
    context.pop(); // Go back to bookings list
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Booking rejected!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _markCompleted(BuildContext context, Map<String, dynamic> booking) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 12),
            Text('Complete Service'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Confirm that the service has been completed successfully?',
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          booking['customerName'] as String,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.content_cut,
                          size: 16, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(booking['serviceName'] as String),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.currency_rupee,
                          size: 16, color: Colors.green),
                      const SizedBox(width: 8),
                      Text(
                        '₹${booking['amount']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '✅ Payment will be recorded\n✅ Customer will be notified\n✅ Staff commission will be calculated',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              // TODO: Call API to mark booking as completed
              // await ref.read(bookingsProvider.notifier).updateBookingStatus(
              //   booking['id'],
              //   BookingStatus.completed,
              // );

              context.pop(); // Go back to bookings list
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white),
                      SizedBox(width: 12),
                      Text('Service completed successfully! 🎉'),
                    ],
                  ),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 3),
                ),
              );
            },
            icon: const Icon(Icons.done_all),
            label: const Text('Mark Completed'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final Map<String, dynamic> booking;

  const _StatusCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final status = booking['status'] as String;
    final statusColor = _getStatusColor(status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Booking Status',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    status.toUpperCase(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                  ),
                ],
              ),
            ),
            Icon(
              _getStatusIcon(status),
              color: statusColor,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'confirmed':
        return Icons.check_circle;
      case 'completed':
        return Icons.done_all;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }
}

class _CustomerInfoCard extends StatelessWidget {
  final Map<String, dynamic> booking;

  const _CustomerInfoCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final customerName = booking['customerName'] as String;
    final customerPhone = booking['customerPhone'] as String;
    final customerEmail = booking['customerEmail'] as String?;
    final notes = booking['notes'] as String?;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Customer Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE53935).withOpacity(0.1),
                  child: Text(
                    customerName[0],
                    style: const TextStyle(
                      color: Color(0xFFE53935),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customerName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        customerPhone,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      if (customerEmail != null)
                        Text(
                          customerEmail,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    // TODO: Call customer
                  },
                  icon: const Icon(Icons.call, color: Color(0xFFE53935)),
                ),
              ],
            ),
            if (notes != null && notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Special Notes',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700],
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notes,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ServiceDetailsCard extends StatelessWidget {
  final Map<String, dynamic> booking;

  const _ServiceDetailsCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Service Details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            _DetailRow(
              icon: Icons.design_services,
              label: 'Service',
              value: booking['serviceName'] as String,
            ),
            _DetailRow(
              icon: Icons.category,
              label: 'Category',
              value: booking['serviceCategory'] as String,
            ),
            _DetailRow(
              icon: Icons.calendar_today,
              label: 'Date',
              value: booking['date'] as String,
            ),
            _DetailRow(
              icon: Icons.access_time,
              label: 'Time',
              value: booking['time'] as String,
            ),
            _DetailRow(
              icon: Icons.timer,
              label: 'Duration',
              value: '${booking['duration']} minutes',
            ),
            _DetailRow(
              icon: Icons.person,
              label: 'Staff Assigned',
              value: booking['staffAssigned'] as String,
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingTimelineCard extends StatelessWidget {
  final Map<String, dynamic> booking;

  const _BookingTimelineCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final status = booking['status'] as String;
    final bookingDate = booking['bookingDate'] as String;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking Timeline',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            _TimelineItem(
              icon: Icons.add_circle,
              title: 'Booking Created',
              subtitle: bookingDate,
              isCompleted: true,
            ),
            if (status == 'confirmed' || status == 'completed')
              const _TimelineItem(
                icon: Icons.check_circle,
                title: 'Booking Confirmed',
                subtitle: 'Confirmed by vendor',
                isCompleted: true,
              ),
            if (status == 'completed')
              const _TimelineItem(
                icon: Icons.done_all,
                title: 'Service Completed',
                subtitle: 'Service delivered successfully',
                isCompleted: true,
              ),
          ],
        ),
      ),
    );
  }
}

class _PaymentInfoCard extends StatelessWidget {
  final Map<String, dynamic> booking;

  const _PaymentInfoCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final amount = booking['amount'] as int;
    final paymentMethod = booking['paymentMethod'] as String;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Service Amount',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  '₹$amount',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFE53935),
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Payment Method',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  paymentMethod,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label:',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isCompleted;

  const _TimelineItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final color = isCompleted ? Colors.green : Colors.grey;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: color,
                      ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
