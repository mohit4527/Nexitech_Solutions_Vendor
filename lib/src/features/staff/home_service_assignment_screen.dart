/// Home Service Assignment Screen
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'staff_earnings_model.dart';

class HomeServiceAssignmentScreen extends ConsumerStatefulWidget {
  const HomeServiceAssignmentScreen({super.key});

  @override
  ConsumerState<HomeServiceAssignmentScreen> createState() =>
      _HomeServiceAssignmentScreenState();
}

class _HomeServiceAssignmentScreenState
    extends ConsumerState<HomeServiceAssignmentScreen> {
  String _selectedStatus =
      'all'; // all, assigned, en_route, in_progress, completed

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Home Service Assignments'),
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt),
            onPressed: () => _showAssignServiceDialog(),
            tooltip: 'Assign New Service',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatusFilters(),
          Expanded(child: _buildAssignmentsList()),
        ],
      ),
    );
  }

  Widget _buildStatusFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.home_work, color: Color(0xFFE53935)),
              const SizedBox(width: 8),
              const Text(
                'Filter by Status',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatusChip('All', 'all', Icons.view_list),
                const SizedBox(width: 8),
                _buildStatusChip('Assigned', 'assigned', Icons.assignment),
                const SizedBox(width: 8),
                _buildStatusChip('En Route', 'en_route', Icons.directions_car),
                const SizedBox(width: 8),
                _buildStatusChip('In Progress', 'in_progress', Icons.build),
                const SizedBox(width: 8),
                _buildStatusChip('Completed', 'completed', Icons.check_circle),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, String value, IconData icon) {
    final isSelected = _selectedStatus == value;
    return FilterChip(
      avatar:
          Icon(icon, size: 18, color: isSelected ? Colors.white : Colors.grey),
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedStatus = value;
        });
      },
      selectedColor: const Color(0xFFE53935),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildAssignmentsList() {
    final assignments = _getFilteredAssignments();

    if (assignments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No home service assignments found',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: assignments.length,
      itemBuilder: (context, index) {
        return _buildAssignmentCard(assignments[index]);
      },
    );
  }

  Widget _buildAssignmentCard(HomeServiceAssignment assignment) {
    final statusColor = _getStatusColor(assignment.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showAssignmentDetails(assignment),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: const Color(0xFFE53935),
                          child: Text(
                            assignment.staffName[0].toUpperCase(),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                assignment.staffName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Staff Member',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      assignment.status.toUpperCase().replaceAll('_', ' '),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              _buildInfoRow(
                Icons.person,
                'Customer',
                assignment.customerName,
              ),
              const SizedBox(height: 8),
              _buildInfoRow(
                Icons.location_on,
                'Address',
                assignment.customerAddress,
              ),
              if (assignment.customerPhone != null) ...[
                const SizedBox(height: 8),
                _buildInfoRow(
                  Icons.phone,
                  'Phone',
                  assignment.customerPhone!,
                ),
              ],
              const SizedBox(height: 8),
              _buildInfoRow(
                Icons.access_time,
                'Scheduled',
                DateFormat('dd MMM yyyy, hh:mm a')
                    .format(assignment.scheduledTime),
              ),
              const SizedBox(height: 12),
              const Text(
                'Services:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: assignment.services
                    .map((service) => Chip(
                          label: Text(
                            service,
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor:
                              const Color(0xFFE53935).withOpacity(0.1),
                          labelStyle: const TextStyle(color: Color(0xFFE53935)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                        ))
                    .toList(),
              ),
              if (assignment.notes != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.note, size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          assignment.notes!,
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey[700]),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _buildActionButtons(assignment),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: DefaultTextStyle.of(context).style,
              children: [
                TextSpan(
                  text: '$label: ',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                    fontSize: 13,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(HomeServiceAssignment assignment) {
    switch (assignment.status) {
      case 'assigned':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _updateStatus(assignment, 'en_route'),
            icon: const Icon(Icons.directions_car, size: 18),
            label: const Text('Mark En Route'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        );
      case 'en_route':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _updateStatus(assignment, 'in_progress'),
            icon: const Icon(Icons.play_arrow, size: 18),
            label: const Text('Start Service'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
          ),
        );
      case 'in_progress':
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _updateStatus(assignment, 'completed'),
            icon: const Icon(Icons.check_circle, size: 18),
            label: const Text('Mark Completed'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
        );
      case 'completed':
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 20),
              SizedBox(width: 8),
              Text(
                'Service Completed',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'assigned':
        return Colors.blue;
      case 'en_route':
        return Colors.orange;
      case 'in_progress':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showAssignmentDetails(HomeServiceAssignment assignment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Assignment Details',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _buildDetailRow('Booking ID', assignment.bookingId),
              _buildDetailRow('Staff', assignment.staffName),
              _buildDetailRow('Customer', assignment.customerName),
              _buildDetailRow('Phone', assignment.customerPhone ?? 'N/A'),
              _buildDetailRow('Address', assignment.customerAddress),
              _buildDetailRow(
                'Scheduled Time',
                DateFormat('dd MMM yyyy, hh:mm a')
                    .format(assignment.scheduledTime),
              ),
              _buildDetailRow(
                'Status',
                assignment.status.toUpperCase().replaceAll('_', ' '),
              ),
              const SizedBox(height: 16),
              const Text(
                'Services',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              ...assignment.services.map((service) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.check,
                            size: 16, color: Color(0xFFE53935)),
                        const SizedBox(width: 8),
                        Text(service),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  void _showAssignServiceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign Home Service'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Feature coming soon!'),
              SizedBox(height: 16),
              Text(
                'This will allow you to assign staff members to home service bookings.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _updateStatus(HomeServiceAssignment assignment, String newStatus) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Status'),
        content: Text(
          'Update assignment status to ${newStatus.toUpperCase().replaceAll('_', ' ')}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Update via API
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Status updated to $newStatus'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  List<HomeServiceAssignment> _getFilteredAssignments() {
    final allAssignments = _getMockAssignments();
    if (_selectedStatus == 'all') return allAssignments;
    return allAssignments.where((a) => a.status == _selectedStatus).toList();
  }

  List<HomeServiceAssignment> _getMockAssignments() {
    return [
      HomeServiceAssignment(
        id: '1',
        bookingId: 'BK001',
        staffId: '1',
        staffName: 'Rajesh Kumar',
        customerId: 'C001',
        customerName: 'Amit Singh',
        customerAddress: '123, MG Road, Sector 14, Gurgaon - 122001',
        customerPhone: '+91 98765 43210',
        services: ['Hair Cut', 'Beard Trim'],
        scheduledTime: DateTime.now().add(const Duration(hours: 2)),
        status: 'assigned',
        createdAt: DateTime.now(),
      ),
      HomeServiceAssignment(
        id: '2',
        bookingId: 'BK002',
        staffId: '2',
        staffName: 'Priya Sharma',
        customerId: 'C002',
        customerName: 'Neha Gupta',
        customerAddress: '456, DLF Phase 2, Gurgaon - 122002',
        customerPhone: '+91 98765 43211',
        services: ['Facial', 'Cleanup'],
        scheduledTime: DateTime.now().add(const Duration(hours: 4)),
        status: 'en_route',
        notes: 'Customer prefers organic products',
        createdAt: DateTime.now(),
      ),
      HomeServiceAssignment(
        id: '3',
        bookingId: 'BK003',
        staffId: '1',
        staffName: 'Rajesh Kumar',
        customerId: 'C003',
        customerName: 'Rohit Sharma',
        customerAddress: '789, Golf Course Road, Gurgaon - 122003',
        services: ['Body Massage'],
        scheduledTime: DateTime.now(),
        status: 'in_progress',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      HomeServiceAssignment(
        id: '4',
        bookingId: 'BK004',
        staffId: '3',
        staffName: 'Amit Singh',
        customerId: 'C004',
        customerName: 'Priya Patel',
        customerAddress: '321, Sohna Road, Gurgaon - 122018',
        customerPhone: '+91 98765 43213',
        services: ['Hair Spa', 'Hair Color'],
        scheduledTime: DateTime.now().subtract(const Duration(days: 1)),
        status: 'completed',
        createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      ),
    ];
  }
}
