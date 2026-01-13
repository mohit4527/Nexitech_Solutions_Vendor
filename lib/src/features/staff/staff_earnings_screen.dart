/// Staff Earnings & Reports Screen
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'staff_earnings_model.dart';

class StaffEarningsScreen extends ConsumerStatefulWidget {
  const StaffEarningsScreen({super.key});

  @override
  ConsumerState<StaffEarningsScreen> createState() =>
      _StaffEarningsScreenState();
}

class _StaffEarningsScreenState extends ConsumerState<StaffEarningsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedStartDate =
      DateTime.now().subtract(const Duration(days: 30));
  DateTime _selectedEndDate = DateTime.now();
  String _reportType = 'daily'; // daily, weekly, monthly

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Staff Earnings & Reports'),
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.analytics), text: 'Earnings'),
            Tab(icon: Icon(Icons.assignment), text: 'Transactions'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildEarningsTab(),
                _buildTransactionsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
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
              const Icon(Icons.filter_list, color: Color(0xFFE53935)),
              const SizedBox(width: 8),
              const Text(
                'Filter Reports',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildDateButton(
                  'Start Date',
                  _selectedStartDate,
                  () => _selectDate(context, true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDateButton(
                  'End Date',
                  _selectedEndDate,
                  () => _selectDate(context, false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildReportTypeChip('Daily', 'daily'),
                const SizedBox(width: 8),
                _buildReportTypeChip('Weekly', 'weekly'),
                const SizedBox(width: 8),
                _buildReportTypeChip('Monthly', 'monthly'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateButton(String label, DateTime date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  DateFormat('dd MMM yyyy').format(date),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Icon(Icons.calendar_today, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildReportTypeChip(String label, String value) {
    final isSelected = _reportType == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _reportType = value;
        });
      },
      selectedColor: const Color(0xFFE53935),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildEarningsTab() {
    // Mock data - replace with actual API call
    final mockEarnings = _getMockEarnings();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: mockEarnings.length,
      itemBuilder: (context, index) {
        final earnings = mockEarnings[index];
        return _buildEarningsCard(earnings);
      },
    );
  }

  Widget _buildEarningsCard(StaffEarnings earnings) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE53935),
                  child: Text(
                    earnings.staffName[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        earnings.staffName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${earnings.totalServicesCompleted} services completed',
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
            const Divider(height: 24),
            _buildEarningRow(
              'Total Earnings',
              earnings.totalEarnings,
              Colors.green[600]!,
              Icons.attach_money,
            ),
            const SizedBox(height: 8),
            _buildEarningRow(
              'Commission Earned',
              earnings.commissionEarned,
              Colors.blue[600]!,
              Icons.percent,
            ),
            const SizedBox(height: 8),
            _buildEarningRow(
              'Commission Deducted',
              earnings.commissionDeducted,
              Colors.orange[600]!,
              Icons.remove_circle_outline,
            ),
            const Divider(height: 24),
            _buildEarningRow(
              'Net Earnings',
              earnings.netEarnings,
              const Color(0xFFE53935),
              Icons.account_balance_wallet,
              isBold: true,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () => _viewTransactionDetails(earnings),
                  icon: const Icon(Icons.visibility, size: 16),
                  label: const Text('View Details'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFE53935),
                  ),
                ),
                Text(
                  '${DateFormat('dd MMM').format(earnings.periodStart)} - ${DateFormat('dd MMM').format(earnings.periodEnd)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningRow(
    String label,
    double amount,
    Color color,
    IconData icon, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: isBold ? 16 : 14,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
        Text(
          '₹${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isBold ? 18 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsTab() {
    // Mock data - replace with actual API call
    final mockTransactions = _getMockTransactions();

    if (mockTransactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No transactions found',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: mockTransactions.length,
      itemBuilder: (context, index) {
        final transaction = mockTransactions[index];
        return _buildTransactionCard(transaction);
      },
    );
  }

  Widget _buildTransactionCard(ServiceTransaction transaction) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFE53935).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.receipt, color: Color(0xFFE53935)),
        ),
        title: Text(
          transaction.serviceName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Customer: ${transaction.customerName ?? "N/A"}'),
            Text(
              DateFormat('dd MMM yyyy, hh:mm a')
                  .format(transaction.completedAt),
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '₹${transaction.netAmount.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            Text(
              '${transaction.commissionRate}% comm.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _selectedStartDate : _selectedEndDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _selectedStartDate = picked;
        } else {
          _selectedEndDate = picked;
        }
      });
    }
  }

  void _viewTransactionDetails(StaffEarnings earnings) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${earnings.staffName} - Transaction Details',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: earnings.transactions.length,
                  itemBuilder: (context, index) {
                    return _buildTransactionCard(earnings.transactions[index]);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Mock data methods
  List<StaffEarnings> _getMockEarnings() {
    return [
      StaffEarnings(
        staffId: '1',
        staffName: 'Rajesh Kumar',
        totalEarnings: 15000,
        commissionEarned: 7500,
        commissionDeducted: 1500,
        netEarnings: 13500,
        totalServicesCompleted: 45,
        periodStart: _selectedStartDate,
        periodEnd: _selectedEndDate,
        transactions: _getMockTransactions(),
      ),
      StaffEarnings(
        staffId: '2',
        staffName: 'Priya Sharma',
        totalEarnings: 12000,
        commissionEarned: 6000,
        commissionDeducted: 1200,
        netEarnings: 10800,
        totalServicesCompleted: 38,
        periodStart: _selectedStartDate,
        periodEnd: _selectedEndDate,
        transactions: [],
      ),
    ];
  }

  List<ServiceTransaction> _getMockTransactions() {
    return [
      ServiceTransaction(
        id: '1',
        bookingId: 'BK001',
        serviceName: 'Hair Cut & Style',
        servicePrice: 500,
        commissionRate: 50,
        commissionAmount: 250,
        netAmount: 250,
        completedAt: DateTime.now().subtract(const Duration(hours: 2)),
        customerName: 'Amit Singh',
      ),
      ServiceTransaction(
        id: '2',
        bookingId: 'BK002',
        serviceName: 'Facial Treatment',
        servicePrice: 800,
        commissionRate: 50,
        commissionAmount: 400,
        netAmount: 400,
        completedAt: DateTime.now().subtract(const Duration(days: 1)),
        customerName: 'Neha Gupta',
      ),
      ServiceTransaction(
        id: '3',
        bookingId: 'BK003',
        serviceName: 'Body Massage',
        servicePrice: 1200,
        commissionRate: 50,
        commissionAmount: 600,
        netAmount: 600,
        completedAt: DateTime.now().subtract(const Duration(days: 2)),
        customerName: 'Rohit Patel',
      ),
    ];
  }
}
