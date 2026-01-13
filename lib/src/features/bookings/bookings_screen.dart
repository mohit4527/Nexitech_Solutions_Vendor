import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/bottom_navigation.dart';
import 'package:go_router/go_router.dart';
import 'bookings_api.dart';
import 'booking_details_screen.dart';
import '../shops/shop_service.dart';

/// Bookings management screen with tabbed interface
class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);

    // Fetch shops first, then bookings when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Ensure shops are loaded first (for salonId filtering)
      ref.read(shopsProvider.notifier).fetchShops().then((_) {
        // Then invalidate bookings to trigger fetch with salonId
        ref.invalidate(bookingsProvider);
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Booking> _getFilteredBookings(List<Booking> allBookings) {
    List<Booking> filtered = allBookings;

    // Filter by tab status
    switch (_tabController.index) {
      case 0:
        // All bookings
        break;
      case 1:
        filtered = allBookings
            .where((b) => b.status == BookingStatus.pending)
            .toList();
        break;
      case 2:
        filtered = allBookings
            .where((b) => b.status == BookingStatus.confirmed)
            .toList();
        break;
      case 3:
        filtered = allBookings
            .where((b) => b.status == BookingStatus.completed)
            .toList();
        break;
      case 4:
        filtered = allBookings
            .where((b) => b.status == BookingStatus.cancelled)
            .toList();
        break;
    }

    // Filter by search query
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered.where((booking) {
        return booking.customerName.toLowerCase().contains(query) ||
            booking.customerPhone.toLowerCase().contains(query) ||
            booking.serviceName.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final bookingsState = ref.watch(bookingsProvider);
    print(
        '📅 BookingsScreen: Building with state: ${bookingsState.runtimeType}');

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Bookings'),
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: false,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          onTap: (index) => setState(() {}),
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Pending'),
            Tab(text: 'Confirmed'),
            Tab(text: 'Completed'),
            Tab(text: 'Cancelled'),
          ],
        ),
      ),
      body: bookingsState.when(
        data: (bookings) {
          print('📅 BookingsScreen: Rendering ${bookings.length} bookings');
          final filteredBookings = _getFilteredBookings(bookings);

          return Column(
            children: [
              // Search Bar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search bookings...',
                    prefixIcon:
                        const Icon(Icons.search, color: Color(0xFFE53935)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE53935)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Color(0xFFE53935), width: 2),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),

              // Bookings List
              Expanded(
                child: filteredBookings.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.event_busy,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No bookings found',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Bookings will appear here when customers make appointments',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Colors.grey[500],
                                  ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredBookings.length,
                        itemBuilder: (context, index) {
                          final booking = filteredBookings[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: _BookingCard(
                              booking: booking,
                              onTap: () => _showBookingDetails(booking),
                              onStatusUpdate: (status) =>
                                  _updateBookingStatus(booking.id, status),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Color(0xFFE53935)),
              SizedBox(height: 16),
              Text('Loading bookings...'),
            ],
          ),
        ),
        error: (error, stackTrace) {
          print('📅 BookingsScreen: Error rendering: $error');
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.green[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'Failed to load bookings',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.green[600],
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => ref.invalidate(bookingsProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: AppBottomNavigation.getIndexFromPath('/bookings'),
      ),
    );
  }

  void _showBookingDetails(Booking booking) {
    print('📅 BookingsScreen: Navigating to details for booking ${booking.id}');
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => BookingDetailsScreen(booking: booking),
      ),
    );
  }

  void _updateBookingStatus(String bookingId, BookingStatus newStatus) async {
    print(
        '📅 BookingsScreen: Updating booking $bookingId status to $newStatus');
    try {
      await ref
          .read(bookingsProvider.notifier)
          .updateBookingStatus(bookingId, newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Booking status updated to ${newStatus.name}')),
        );
      }
    } catch (e) {
      print('📅 BookingsScreen: Error updating booking status: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }
}

class _BookingsList extends StatelessWidget {
  final List<Map<String, dynamic>> bookings;
  final void Function(String) onBookingTap;
  final void Function(String, String) onStatusChange;

  const _BookingsList({
    required this.bookings,
    required this.onBookingTap,
    required this.onStatusChange,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No bookings found',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'New bookings will appear here',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[500],
                  ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        // TODO: Implement refresh logic
        await Future.delayed(const Duration(seconds: 1), () {});
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];
          return AnimatedContainer(
            duration: Duration(milliseconds: 300 + (index * 100)),
            curve: Curves.easeInOut,
            child: SlideTransition(
              position: AlwaysStoppedAnimation(
                Offset(0, index * 0.1),
              ),
              child: FadeTransition(
                opacity: const AlwaysStoppedAnimation(1.0),
                child: _BookingCard(
                  booking: Booking(
                    id: booking['id'] as String,
                    customerId: booking['customerId'] as String? ?? '',
                    customerName: booking['customerName'] as String? ?? '',
                    customerMobile: booking['customerMobile'] as String? ?? '',
                    salonId: booking['salonId'] as String? ?? '',
                    serviceIds:
                        List<String>.from(booking['serviceIds'] as List? ?? []),
                    serviceNames: List<String>.from(
                        booking['serviceNames'] as List? ?? []),
                    staffId: booking['staffId'] as String? ?? '',
                    staffName: booking['staffName'] as String? ?? '',
                    bookingDate: DateTime.tryParse(
                            booking['appointmentDate'] as String? ?? '') ??
                        DateTime.now(),
                    timeSlot: booking['appointmentTime'] as String? ?? '',
                    status: BookingStatus.fromString(
                        booking['status'] as String? ?? 'pending'),
                    totalAmount:
                        (booking['totalAmount'] as num?)?.toDouble() ?? 0.0,
                    notes: booking['notes'] as String?,
                    createdAt: DateTime.tryParse(
                            booking['createdAt'] as String? ?? '') ??
                        DateTime.now(),
                    updatedAt: DateTime.tryParse(
                            booking['updatedAt'] as String? ?? '') ??
                        DateTime.now(),
                  ),
                  onTap: () => onBookingTap(booking['id'] as String),
                  onStatusUpdate: (newStatus) =>
                      onStatusChange(booking['id'] as String, newStatus.value),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTap;
  final void Function(BookingStatus) onStatusUpdate;

  const _BookingCard({
    required this.booking,
    required this.onTap,
    required this.onStatusUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: _getStatusColor().withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getStatusIcon(),
                        color: _getStatusColor(),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  booking.customerName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              // 🏠 Home Service Badge
                              if (booking.isHomeService) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF4CAF50),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.home,
                                          size: 10, color: Colors.white),
                                      const SizedBox(width: 2),
                                      const Text(
                                        'HOME',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 8,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            booking.customerPhone,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStatusColor().withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _getStatusColor()),
                      ),
                      child: Text(
                        booking.status.name.toUpperCase(),
                        style: TextStyle(
                          color: _getStatusColor(),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.design_services,
                        size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        booking.serviceName.isNotEmpty
                            ? booking.serviceName
                            : 'Service details not available',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: booking.serviceName.isEmpty
                                  ? Colors.grey[500]
                                  : null,
                              fontStyle: booking.serviceName.isEmpty
                                  ? FontStyle.italic
                                  : null,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (booking.totalAmount > 0) ...[
                      Icon(Icons.currency_rupee,
                          size: 16, color: const Color(0xFFE53935)),
                      Text(
                        booking.totalAmount.toStringAsFixed(0),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFE53935),
                            ),
                      ),
                    ] else
                      Text(
                        'Price TBD',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[500],
                              fontStyle: FontStyle.italic,
                            ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '${_formatDate(booking.appointmentDate)} at ${booking.appointmentTime}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE53935),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.visibility, size: 18),
                    label: const Text(
                      'View Details',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (booking.status) {
      case BookingStatus.pending:
        return Colors.orange;
      case BookingStatus.confirmed:
        return Colors.blue;
      case BookingStatus.completed:
        return Colors.green;
      case BookingStatus.cancelled:
        return Colors.red;
    }
  }

  IconData _getStatusIcon() {
    switch (booking.status) {
      case BookingStatus.pending:
        return Icons.schedule;
      case BookingStatus.confirmed:
        return Icons.check_circle;
      case BookingStatus.completed:
        return Icons.done_all;
      case BookingStatus.cancelled:
        return Icons.cancel;
    }
  }

  String _formatDate(String dateString) {
    final date = DateTime.parse(dateString);
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _BookingDetailsSheet extends StatelessWidget {
  final Booking booking;

  const _BookingDetailsSheet({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFFE53935),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Booking Details',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailRow(label: 'Customer', value: booking.customerName),
                  _DetailRow(label: 'Phone', value: booking.customerPhone),
                  _DetailRow(label: 'Email', value: booking.customerEmail),
                  _DetailRow(label: 'Service', value: booking.serviceName),
                  _DetailRow(
                      label: 'Date',
                      value: _formatDate(booking.appointmentDate)),
                  _DetailRow(label: 'Time', value: booking.appointmentTime),
                  _DetailRow(
                      label: 'Amount',
                      value: '₹${booking.totalAmount.toStringAsFixed(0)}'),
                  _DetailRow(
                      label: 'Status',
                      value: booking.status.name.toUpperCase()),
                  if (booking.notes?.isNotEmpty == true) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Notes',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(booking.notes ?? ''),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateString) {
    final date = DateTime.parse(dateString);
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Text(': ', style: Theme.of(context).textTheme.bodyMedium),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
