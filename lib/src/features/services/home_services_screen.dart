/// Home Services Management Screen
/// Complete UI for managing home service offerings, scheduling, and availability
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/fixs_logo.dart';
import '../../widgets/animated_button.dart';
import '../auth/auth_providers.dart';
import 'services_api.dart';

/// Home Services Screen with comprehensive management features
class HomeServicesScreen extends ConsumerStatefulWidget {
  const HomeServicesScreen({super.key});

  @override
  ConsumerState<HomeServicesScreen> createState() => _HomeServicesScreenState();
}

class _HomeServicesScreenState extends ConsumerState<HomeServicesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _homeServiceEnabled = false;
  final _maxDistanceController = TextEditingController(text: '10');
  final _extraChargeController = TextEditingController(text: '50');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadHomeServiceStatus();
  }

  void _loadHomeServiceStatus() {
    // Load current home service settings from user profile
    final authState = ref.read(authStateProvider);
    if (authState.user?.vendorProfile != null) {
      setState(() {
        _homeServiceEnabled = authState.user!.vendorProfile!.acceptsHomeService;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _maxDistanceController.dispose();
    _extraChargeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          _buildHomeServiceToggle(),
          if (_homeServiceEnabled) ...[
            _buildTabBar(),
            Expanded(
              child: Consumer(
                builder: (context, ref, child) {
                  final servicesAsync = ref.watch(servicesProvider);

                  return servicesAsync.when(
                    data: (services) => TabBarView(
                      controller: _tabController,
                      children: [
                        _buildServicesTab(services),
                        _buildScheduleTab(),
                        _buildSettingsTab(),
                        _buildAnalyticsTab(),
                      ],
                    ),
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stack) => Center(
                      child: Text('Error loading services: $error'),
                    ),
                  );
                },
              ),
            ),
          ] else
            _buildEnableHomeServicePrompt(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFE53935),
      foregroundColor: Colors.white,
      elevation: 0,
      title: Row(
        children: [
          const FixsLogoHeader(size: 32),
          const SizedBox(width: 12),
          const Text(
            'Home Services',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: () {
            _showHomeServiceInfo(context);
          },
          icon: const Icon(Icons.info_outline),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildHomeServiceToggle() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.home_work,
                  color: Color(0xFFE53935),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Home Service Offering',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _homeServiceEnabled
                          ? 'Your salon offers home services'
                          : 'Enable to offer services at customer locations',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _homeServiceEnabled,
                onChanged: _toggleHomeService,
                activeColor: const Color(0xFFE53935),
              ),
            ],
          ),
          if (_homeServiceEnabled) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Home service is active! Customers can book your services at their location.',
                      style: TextStyle(
                        color: Colors.red[700],
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: const Color(0xFFE53935),
        unselectedLabelColor: Colors.grey,
        indicatorColor: const Color(0xFFE53935),
        indicatorWeight: 3,
        tabs: const [
          Tab(
            icon: Icon(Icons.room_service),
            text: 'Services',
          ),
          Tab(
            icon: Icon(Icons.schedule),
            text: 'Schedule',
          ),
          Tab(
            icon: Icon(Icons.settings),
            text: 'Settings',
          ),
          Tab(
            icon: Icon(Icons.analytics),
            text: 'Analytics',
          ),
        ],
      ),
    );
  }

  Widget _buildServicesTab(List<Service> services) {
    final homeServices =
        services.where((service) => service.isHomeService).toList();

    return Column(
      children: [
        _buildQuickStats(homeServices.length),
        Expanded(
          child: homeServices.isEmpty
              ? _buildEmptyServicesState()
              : _buildServicesList(homeServices),
        ),
      ],
    );
  }

  Widget _buildQuickStats(int homeServiceCount) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Home Services',
              homeServiceCount.toString(),
              Icons.home_work,
              Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Coverage Area',
              '${_maxDistanceController.text} km',
              Icons.location_on,
              Colors.red,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Extra Charge',
              '₹${_extraChargeController.text}',
              Icons.add_circle,
              Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyServicesState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.home_work_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 24),
          const Text(
            'No Home Services Available',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Add services and enable home service\noption to get started',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              context.go('/services');
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Services'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesList(List<Service> homeServices) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: homeServices.length,
      itemBuilder: (context, index) {
        final service = homeServices[index];
        return _buildHomeServiceCard(service);
      },
    );
  }

  Widget _buildHomeServiceCard(Service service) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Service Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE53935).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.home_work,
                    color: Color(0xFFE53935),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        service.category,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: service.isActive ? Colors.red : Colors.grey,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    service.isActive ? 'Active' : 'Inactive',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Service Details
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildServiceDetail('Duration', '${service.duration} min'),
                const SizedBox(width: 24),
                _buildServiceDetail('Price', '₹${service.price}'),
                const SizedBox(width: 24),
                _buildServiceDetail(
                    'Home Charge', '+₹${_extraChargeController.text}'),
              ],
            ),
          ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      _editHomeService(service);
                    },
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFE53935),
                      side: const BorderSide(color: Color(0xFFE53935)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _viewHomeServiceBookings(service);
                    },
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: const Text('Bookings'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE53935),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTimeSlotCard(),
          const SizedBox(height: 16),
          _buildAvailabilityCalendar(),
          const SizedBox(height: 16),
          _buildBookingRequestsList(),
        ],
      ),
    );
  }

  Widget _buildTimeSlotCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule, color: Color(0xFFE53935)),
              const SizedBox(width: 12),
              const Text(
                'Home Service Hours',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTimeSlotRow('Morning', '9:00 AM - 12:00 PM'),
          _buildTimeSlotRow('Afternoon', '1:00 PM - 5:00 PM'),
          _buildTimeSlotRow('Evening', '6:00 PM - 9:00 PM'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _editTimeSlots,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
            ),
            child: const Text('Edit Time Slots'),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlotRow(String period, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            period,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            time,
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityCalendar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_month, color: Color(0xFFE53935)),
              const SizedBox(width: 12),
              const Text(
                'Availability Calendar',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Simplified calendar view
          Container(
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                'Calendar Integration\n(Coming Soon)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingRequestsList() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.pending_actions, color: Color(0xFFE53935)),
              const SizedBox(width: 12),
              const Text(
                'Pending Requests',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Mock booking requests
          _buildBookingRequest(
              'John Doe', 'Haircut + Styling', 'Tomorrow 3:00 PM'),
          _buildBookingRequest('Sarah Smith', 'Spa Package', 'Dec 5, 2:00 PM'),
        ],
      ),
    );
  }

  Widget _buildBookingRequest(
      String customerName, String service, String time) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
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
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  service,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                Text(
                  time,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.check, color: Colors.red),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.close, color: Colors.red),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildCoverageAreaCard(),
          const SizedBox(height: 16),
          _buildPricingCard(),
          const SizedBox(height: 16),
          _buildAdvancedSettingsCard(),
        ],
      ),
    );
  }

  Widget _buildCoverageAreaCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: Color(0xFFE53935)),
              const SizedBox(width: 12),
              const Text(
                'Service Coverage Area',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _maxDistanceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Maximum Distance (km)',
              hintText: 'Enter service radius in kilometers',
              border: OutlineInputBorder(),
              suffixText: 'km',
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _updateCoverageArea,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
            ),
            child: const Text('Update Coverage'),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.monetization_on, color: Color(0xFFE53935)),
              const SizedBox(width: 12),
              const Text(
                'Home Service Pricing',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _extraChargeController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Additional Charge for Home Service',
              hintText: 'Enter extra charge amount',
              border: OutlineInputBorder(),
              prefixText: '₹ ',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'This amount will be added to the base service price for home visits',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _updatePricing,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
            ),
            child: const Text('Update Pricing'),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedSettingsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune, color: Color(0xFFE53935)),
              const SizedBox(width: 12),
              const Text(
                'Advanced Settings',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Auto-accept bookings'),
            subtitle: const Text('Automatically accept home service requests'),
            value: false,
            onChanged: (value) {},
            activeColor: const Color(0xFFE53935),
          ),
          SwitchListTile(
            title: const Text('SMS notifications'),
            subtitle: const Text('Send SMS updates to customers'),
            value: true,
            onChanged: (value) {},
            activeColor: const Color(0xFFE53935),
          ),
          SwitchListTile(
            title: const Text('Weekend availability'),
            subtitle: const Text('Offer home services on weekends'),
            value: true,
            onChanged: (value) {},
            activeColor: const Color(0xFFE53935),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildRevenueCard(),
          const SizedBox(height: 16),
          _buildBookingsAnalytics(),
          const SizedBox(height: 16),
          _buildCustomerInsights(),
        ],
      ),
    );
  }

  Widget _buildRevenueCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE53935), Color(0xFFFF5252)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.trending_up, color: Colors.white, size: 24),
              SizedBox(width: 12),
              Text(
                'Home Service Revenue',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            '₹25,480',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.arrow_upward, color: Colors.white, size: 16),
              const SizedBox(width: 4),
              Text(
                '+23% from last month',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsAnalytics() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart, color: Color(0xFFE53935)),
              const SizedBox(width: 12),
              const Text(
                'Booking Analytics',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildAnalyticItem('Total Bookings', '156', Colors.blue),
              ),
              Expanded(
                child: _buildAnalyticItem('Completed', '142', Colors.red),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildAnalyticItem('Cancelled', '8', Colors.red),
              ),
              Expanded(
                child: _buildAnalyticItem('Pending', '6', Colors.orange),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerInsights() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.people, color: Color(0xFFE53935)),
              const SizedBox(width: 12),
              const Text(
                'Customer Insights',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInsightRow('Average Rating', '4.8 ⭐'),
          _buildInsightRow('Repeat Customers', '67%'),
          _buildInsightRow('Popular Time', '2:00 PM - 5:00 PM'),
          _buildInsightRow('Top Service', 'Haircut & Styling'),
        ],
      ),
    );
  }

  Widget _buildInsightRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnableHomeServicePrompt() {
    return Expanded(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.home_work_outlined,
                size: 100,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 24),
              const Text(
                'Enable Home Services',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Offer your salon services at customer locations.\nIncrease your revenue by providing convenient home visits.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              AnimatedButton(
                onPressed: () {
                  setState(() {
                    _homeServiceEnabled = true;
                  });
                  _toggleHomeService(true);
                },
                child: const Text(
                  'Enable Home Services',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Method implementations
  void _toggleHomeService(bool value) async {
    setState(() {
      _homeServiceEnabled = value;
    });

    // TODO: Update vendor profile API call to toggle acceptsHomeService
    // final authService = ref.read(authServiceProvider);
    // await authService.updateVendorProfile({'acceptsHomeService': value});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value
              ? 'Home service enabled successfully!'
              : 'Home service disabled',
        ),
        backgroundColor: value ? Colors.red : Colors.grey,
      ),
    );
  }

  void _editHomeService(Service service) {
    // Navigate to edit service screen with home service flag
    context.go('/services/edit/${service.id}?homeService=true');
  }

  void _viewHomeServiceBookings(Service service) {
    // Navigate to bookings filtered for this service
    context.go('/bookings?service=${service.id}');
  }

  void _editTimeSlots() {
    // Show time slot editor dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Time Slots'),
        content: const Text('Time slot editor coming soon'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _updateCoverageArea() {
    // TODO: API call to update coverage area
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Coverage area updated successfully!'),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _updatePricing() {
    // TODO: API call to update home service pricing
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pricing updated successfully!'),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showHomeServiceInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Home Services Info'),
        content: const Text(
          'Home services allow you to offer your salon services at customer locations. '
          'This feature helps you:\n\n'
          '• Reach more customers\n'
          '• Increase revenue\n'
          '• Provide convenient service\n'
          '• Build customer loyalty',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}
