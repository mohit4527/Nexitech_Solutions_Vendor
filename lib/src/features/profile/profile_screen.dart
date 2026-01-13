import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../widgets/bottom_navigation.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_providers.dart';
import '../auth/auth_model.dart';
import '../auth/auth_repository.dart';
import '../shops/shop_service.dart';
import '../../core/widgets/fixs_logo.dart';
import '../../core/utils.dart';
import '../../core/exceptions.dart';

/// Vendor profile screen with complete user information
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    // Fetch shops when profile screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(shopsProvider.notifier).fetchShops();
    });
  }

  void _fetchProfile() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Get current auth state to check if token exists
      final authState = ref.read(authStateProvider);

      if (authState.accessToken != null) {
        print(
            '🔍 [PROFILE_SCREEN] Fetching profile with token: ${authState.accessToken!.substring(0, 20)}...');

        // Call profile API
        final authRepository = ref.read(authRepositoryProvider);
        final result = await authRepository.getProfile();

        if (!mounted) return; // Check mounted after async operation

        result.when(
          success: (user) {
            print(
                '✅ [PROFILE_SCREEN] Profile fetched successfully: ${user.name}');
            // Update auth state with fresh user data
            ref
                .read(authStateProvider.notifier)
                .setAuthState(authState.copyWith(user: user));
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
          },
          failure: (error) {
            print('❌ [PROFILE_SCREEN] Profile fetch failed: $error');
            if (mounted) {
              setState(() {
                _isLoading = false;
                _errorMessage = error.toString();
              });
            }
          },
        );
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'No authentication token found';
          });
        }
      }
    } catch (e) {
      print('💥 [PROFILE_SCREEN] Unexpected error: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Unexpected error: $e';
        });
      }
    }
  }

  void _showShopInfoDialog(dynamic shop) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text((shop.name ?? 'Shop Details') as String),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (shop.address != null) Text('Address: ${shop.address}'),
            if (shop.category != null) Text('Category: ${shop.category}'),
            if (shop.phone != null) Text('Phone: ${shop.phone}'),
            Text('Status: ${shop.isActive == true ? "Active" : "Inactive"}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Red Header Section
          Container(
            padding:
                const EdgeInsets.only(top: 40, left: 20, right: 20, bottom: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE53935), // FIXS Red
                  Color(0xFFFF5252), // Bright Red
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            child: Column(
              children: [
                // Top Row with Back Button
                Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const FixsLogoHeader(size: 32),
                    const SizedBox(width: 12),
                    const Text(
                      'My Profile',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),

                const SizedBox(height: 20),

                // Profile Avatar and Basic Info
                if (!_isLoading && user != null) ...[
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(0.3),
                          Colors.white.withOpacity(0.1),
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.name.isNotEmpty ? user.name : 'Mohit Kumar',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.businessName ?? 'Vendor Business',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Content Section
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Color(0xFFE53935)),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Loading profile...',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: Colors.red.withOpacity(0.6),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Error loading profile',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _fetchProfile,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE53935),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Retry',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : user != null
                        ? _buildProfileContent(user)
                        : const Center(
                            child: Text(
                              'No profile data available',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: AppBottomNavigation.getIndexFromPath('/profile'),
      ),
    );
  }

  Widget _buildProfileContent(User user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Contact Information
          _buildSection(
            'Contact Information',
            [
              _buildInfoRow(Icons.phone, 'Phone', user.phoneNumber),
              _buildInfoRow(Icons.email, 'Email', user.email),
            ],
          ),

          const SizedBox(height: 24),

          // My Shops/Salons Section
          _buildShopsSection(),

          const SizedBox(height: 24),

          // Account Actions
          _buildSection(
            'Account Actions',
            [
              _buildActionButton(
                icon: Icons.logout,
                title: 'Logout',
                subtitle: 'Sign out from your account',
                onTap: () {
                  _showLogoutDialog();
                },
                isDestructive: true,
              ),
              const Divider(height: 1),
              _buildActionButton(
                icon: Icons.delete_forever,
                title: 'Delete Account',
                subtitle: 'Permanently delete your account and data',
                onTap: () {
                  _showDeleteAccountDialog();
                },
                isDestructive: true,
              ),
            ],
          ),

          const SizedBox(height: 40), // Extra space at bottom
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: const Color(0xFFE53935),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                icon,
                size: 24,
                color: isDestructive ? Colors.red : const Color(0xFFE53935),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDestructive ? Colors.red : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.pop(); // Close dialog
              _performLogout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _performLogout() async {
    try {
      final authRepository = ref.read(authRepositoryProvider);
      await authRepository.logout();

      // Clear auth state
      ref.read(authStateProvider.notifier).setAuthState(const AuthState());

      // Navigate to login
      if (mounted) {
        context.go('/login');
        AppUtils.showSnackBar(
          context,
          'Logged out successfully',
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          'Logout failed: ${e.toString()}',
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    }
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Delete Account?'),
          ],
        ),
        content: const Text(
          'Are you sure you want to delete your account? This action is permanent and cannot be undone. All your data, shops, services, and bookings will be permanently deleted.',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.pop(); // Close dialog
              _performDeleteAccount();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text(
              'Delete Account',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _performDeleteAccount() async {
    try {
      // Show loading indicator
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          'Deleting account...',
          backgroundColor: Colors.orange,
          textColor: Colors.white,
        );
      }

      // Call delete account API
      final success =
          await ref.read(authStateProvider.notifier).deleteAccount();

      if (!mounted) return;

      if (success) {
        // Navigate to login screen
        context.go('/login');
        AppUtils.showSnackBar(
          context,
          'Account deleted successfully',
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      } else {
        // Show error from state
        final errorMessage = ref.read(authStateProvider).errorMessage;
        AppUtils.showSnackBar(
          context,
          errorMessage ?? 'Failed to delete account',
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showSnackBar(
          context,
          'Error: ${e.toString()}',
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    }
  }

  /// Build shops section showing all vendor's shops/salons
  Widget _buildShopsSection() {
    final shopsState = ref.watch(shopsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'My Shops/Salons',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            if (!shopsState.isLoading)
              Row(
                children: [
                  // Add Shop Button - Only show if no shops exist
                  if (_filterUserShops(shopsState.shops).isEmpty)
                    IconButton(
                      onPressed: () {
                        print(
                            '➕ [PROFILE] Add shop button tapped - No shops exist');
                        context.push('/shop-setup');
                      },
                      icon: const Icon(
                        Icons.add_circle,
                        color: Color(0xFFE53935),
                      ),
                      tooltip: 'Add New Shop',
                    ),
                  // Refresh Button
                  IconButton(
                    onPressed: () {
                      ref.read(shopsProvider.notifier).refreshShops();
                    },
                    icon: const Icon(
                      Icons.refresh,
                      color: Color(0xFFE53935),
                    ),
                    tooltip: 'Refresh',
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (shopsState.isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(
                color: Color(0xFFE53935),
              ),
            ),
          )
        else if (shopsState.errorMessage != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.error_outline,
                  color: Colors.red.shade600,
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  'Error loading shops',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.red.shade800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  shopsState.errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.red.shade700,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    ref.read(shopsProvider.notifier).fetchShops();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Retry',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          )
        else if (shopsState.shops.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.store_outlined,
                  size: 48,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 12),
                Text(
                  'No shops created yet',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Create your first shop to get started',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    context.go('/shop-setup');
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Create Shop'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: _filterUserShops(shopsState.shops)
                .map((shop) => _buildShopCard(shop))
                .toList(),
          ),
      ],
    );
  }

  /// Build individual shop card with detailed information
  Widget _buildShopCard(Shop shop) {
    return GestureDetector(
      onTap: () async {
        try {
          print('🏪 [PROFILE] Shop card tapped: ${shop.name}');
          print('🏪 [PROFILE] Shop ID: ${shop.id}');
          print('🏪 [PROFILE] Shop type: ${shop.runtimeType}');

          // Validate shop data before navigation
          if (shop.id.isEmpty) {
            throw 'Invalid shop ID';
          }

          print('🏪 [PROFILE] Navigating to: /shop-details/${shop.id}');

          // Navigate to shop details screen with extra data
          await context.push('/shop-details/${shop.id}', extra: shop);

          print('🏪 [PROFILE] Navigation completed successfully');
        } catch (e, stackTrace) {
          print('❌ [PROFILE] Navigation error: $e');
          print('❌ [PROFILE] Stack trace: $stackTrace');

          // Fallback - show basic shop info dialog
          _showShopInfoDialog(shop);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with shop name and status
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFE53935),
                    Color(0xFFFF5252),
                  ],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.store,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shop.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Active',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Shop details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Address
                  _buildDetailRow(
                    Icons.location_on,
                    'Address',
                    shop.address,
                    Colors.red,
                  ),
                  const SizedBox(height: 12),

                  // Phone & Email
                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailRow(
                          Icons.phone,
                          'Phone',
                          shop.phone,
                          Colors.red,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildDetailRow(
                          Icons.email,
                          'Email',
                          shop.email,
                          Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Description
                  _buildDetailRow(
                    Icons.description,
                    'Description',
                    shop.description,
                    Colors.orange,
                  ),

                  // Amenities
                  if (shop.amenities.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 16,
                          color: Colors.amber.shade600,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Amenities',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: shop.amenities.map((amenity) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle,
                                size: 14,
                                color: Colors.blue.shade600,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                amenity,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],

                  // Created date
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Created: ${_formatDate(shop.createdAt)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build small detail chip for shop info
  Widget _buildShopDetailChip(IconData icon, String text) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 12,
              color: Colors.grey.shade600,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build detail row for shop information
  Widget _buildDetailRow(
      IconData icon, String label, String value, Color iconColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: iconColor,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Format date for display
  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    return '${date.day} ${months[date.month - 1]}, ${date.year}';
  }

  /// Filter shops to show only current user's shops
  List<Shop> _filterUserShops(List<Shop> allShops) {
    final currentUser = ref.read(authStateProvider).user;

    if (currentUser == null) {
      print('⚠️ [PROFILE] No current user found for filtering shops');
      return [];
    }

    print('🔍 [PROFILE] Filtering shops for user: ${currentUser.email}');
    print('🔍 [PROFILE] Total shops before filtering: ${allShops.length}');

    // Filter shops by matching user email or phone with shop owner
    final userShops = allShops.where((shop) {
      // Match by email (primary method)
      bool matchesEmail = shop.email.toLowerCase().trim() ==
          currentUser.email.toLowerCase().trim();

      // Match by phone (secondary method)
      bool matchesPhone = shop.phone.replaceAll(RegExp(r'[^\d+]'), '') ==
          currentUser.phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

      bool isUserShop = matchesEmail || matchesPhone;

      if (isUserShop) {
        print('✅ [PROFILE] Found user shop: ${shop.name}');
      }

      return isUserShop;
    }).toList();

    print('🔍 [PROFILE] User shops after filtering: ${userShops.length}');

    return userShops;
  }
}
