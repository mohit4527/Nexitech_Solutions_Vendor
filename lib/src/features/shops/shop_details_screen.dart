import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/fixs_logo.dart';
import 'shop_service.dart';

/// Detailed shop information screen
class ShopDetailsScreen extends ConsumerStatefulWidget {
  final String shopId;
  final Shop? shop; // Optional shop data passed from previous screen

  const ShopDetailsScreen({
    super.key,
    required this.shopId,
    this.shop,
  });

  @override
  ConsumerState<ShopDetailsScreen> createState() => _ShopDetailsScreenState();
}

class _ShopDetailsScreenState extends ConsumerState<ShopDetailsScreen> {
  Shop? _currentShop;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isEditMode = false;

  // Form controllers for editing
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();

  bool _homeServiceAvailable = false;
  String? _selectedGender; // New: Gender field

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    print('🏪 [SHOP_DETAILS] Screen initialized');
    print('🏪 [SHOP_DETAILS] Shop ID: ${widget.shopId}');
    print('🏪 [SHOP_DETAILS] Shop object provided: ${widget.shop != null}');

    if (widget.shop != null) {
      print('🏪 [SHOP_DETAILS] Using provided shop: ${widget.shop!.name}');
      _currentShop = widget.shop;
      _populateControllers();
    } else {
      print('🏪 [SHOP_DETAILS] Fetching shop details for ID: ${widget.shopId}');
      _fetchShopDetails();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    super.dispose();
  }

  void _populateControllers() {
    if (_currentShop != null) {
      _nameController.text = _currentShop!.name;
      _addressController.text = _currentShop!.address;
      _descriptionController.text = _currentShop!.description;
      _phoneController.text = _currentShop!.phone;
      _emailController.text = _currentShop!.email;
      _startTimeController.text = _currentShop!.startTime;
      _endTimeController.text = _currentShop!.endTime;
      _homeServiceAvailable = _currentShop!.homeServiceAvailable;
    }
  }

  Future<void> _fetchShopDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result =
        await ref.read(shopServiceProvider).getShopById(widget.shopId);

    result.when(
      success: (shop) {
        if (mounted) {
          setState(() {
            _currentShop = shop;
            _isLoading = false;
          });
          _populateControllers();
        }
      },
      failure: (error) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = error.message;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Column(
        children: [
          // Custom Header
          _buildHeader(),

          // Content
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 40, left: 20, right: 20, bottom: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE53935),
            Color(0xFFFF5252),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // Back Button
            GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Logo and Title
            const FixsLogo(size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _currentShop?.name ?? 'Shop Details',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Edit/Save/Cancel Buttons
            if (!_isEditMode) ...[
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isEditMode = true;
                  });
                  print('🔧 [SHOP_DETAILS] Edit mode enabled');
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.edit,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ] else ...[
              // Cancel Button
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isEditMode = false;
                  });
                  _populateControllers(); // Reset fields
                  print('❌ [SHOP_DETAILS] Edit mode cancelled');
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Save Button
              GestureDetector(
                onTap: _saveShop,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _saveShop() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final updateData = {
        'name': _nameController.text.trim(),
        'address': _addressController.text.trim(),
        'description': _descriptionController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'workingHours': {
          'start': _startTimeController.text.trim(),
          'end': _endTimeController.text.trim(),
        },
        'homeServiceAvailable': _homeServiceAvailable,
        'gender': _selectedGender, // New: Gender field
      };

      final result = await ref.read(shopServiceProvider).updateShop(
            widget.shopId,
            updateData,
          );

      if (mounted) {
        result.when(
          success: (updatedShop) {
            setState(() {
              _currentShop = updatedShop;
              _isLoading = false;
              _isEditMode = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Shop updated successfully!'),
                backgroundColor: Colors.red,
              ),
            );
          },
          failure: (error) {
            setState(() {
              _isLoading = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to update shop: ${error.message}'),
                backgroundColor: Colors.red,
              ),
            );
          },
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteShop() async {
    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Shop'),
        content: const Text(
          'Are you sure you want to delete this shop? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final result =
          await ref.read(shopServiceProvider).deleteShop(widget.shopId);

      if (mounted) {
        result.when(
          success: (_) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Shop deleted successfully!'),
                backgroundColor: Colors.red,
              ),
            );

            // Go back to previous screen
            context.pop();
          },
          failure: (error) {
            setState(() {
              _isLoading = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to delete shop: ${error.message}'),
                backgroundColor: Colors.red,
              ),
            );
          },
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Color(0xFFE53935),
            ),
            SizedBox(height: 16),
            Text(
              'Loading shop details...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading shop details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.red.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.red.shade600,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _fetchShopDetails,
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
    }

    if (_currentShop == null) {
      return const Center(
        child: Text(
          'Shop not found',
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shop Header Card
            _buildShopHeaderCard(),

            const SizedBox(height: 20),

            // Contact Information
            _buildContactCard(),

            const SizedBox(height: 20),

            // Working Hours
            _buildWorkingHoursCard(),

            const SizedBox(height: 20),

            // Home Service
            _buildHomeServiceCard(),

            const SizedBox(height: 20),

            // Gender / Customer Type
            _buildGenderCard(),

            const SizedBox(height: 20),

            // Shop Details
            _buildDetailsCard(),

            const SizedBox(height: 20), // Amenities
            if (_currentShop!.amenities.isNotEmpty) ...[
              _buildAmenitiesCard(),
              const SizedBox(height: 20),
            ],

            // Images Gallery
            if (_currentShop!.images.isNotEmpty) ...[
              _buildGalleryCard(),
              const SizedBox(height: 20),
            ],

            // Location Info
            if (_currentShop!.coordinates != null) ...[
              _buildLocationCard(),
              const SizedBox(height: 20),
            ],

            // Creation Info
            _buildCreationInfoCard(),

            const SizedBox(height: 30),

            // Delete Button
            if (!_isEditMode) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _deleteShop,
                  icon: const Icon(Icons.delete_forever),
                  label: const Text(
                    'Delete Shop',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildShopHeaderCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.shade600,
            Colors.blue.shade400,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.store,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isEditMode)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: TextFormField(
                            controller: _nameController,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Shop Name',
                              hintStyle: TextStyle(
                                color: Colors.grey,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Shop name is required';
                              }
                              return null;
                            },
                          ),
                        )
                      else
                        Text(
                          _currentShop!.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 16,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Active Shop',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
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
            const SizedBox(height: 16),
            if (_isEditMode)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Shop Description',
                    hintStyle: TextStyle(
                      color: Colors.grey,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              )
            else if (_currentShop!.description.isNotEmpty)
              Text(
                _currentShop!.description,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.9),
                  height: 1.4,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard() {
    return _buildCard(
      'Contact Information',
      Icons.contact_phone,
      [
        if (_isEditMode) ...[
          _buildEditableDetailRow(
            Icons.phone,
            'Phone Number',
            _phoneController,
            Colors.red,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Phone number is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildEditableDetailRow(
            Icons.email,
            'Email Address',
            _emailController,
            Colors.blue,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Email is required';
              }
              if (!value.contains('@')) {
                return 'Enter a valid email';
              }
              return null;
            },
          ),
        ] else ...[
          _buildDetailRow(
            Icons.phone,
            'Phone Number',
            _currentShop!.phone,
            Colors.red,
            onTap: () {
              // Add call functionality
              print('📞 Calling: ${_currentShop!.phone}');
            },
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            Icons.email,
            'Email Address',
            _currentShop!.email,
            Colors.blue,
            onTap: () {
              // Add email functionality
              print('📧 Emailing: ${_currentShop!.email}');
            },
          ),
        ],
      ],
    );
  }

  Widget _buildWorkingHoursCard() {
    return _buildCard(
      'Working Hours',
      Icons.access_time,
      [
        if (_isEditMode) ...[
          Row(
            children: [
              Expanded(
                child: _buildEditableDetailRow(
                  Icons.login,
                  'Start Time',
                  _startTimeController,
                  Colors.red,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Start time is required';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildEditableDetailRow(
                  Icons.logout,
                  'End Time',
                  _endTimeController,
                  Colors.red,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'End time is required';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ] else ...[
          _buildDetailRow(
            Icons.access_time,
            'Shop Hours',
            '${_currentShop!.startTime} - ${_currentShop!.endTime}',
            Colors.blue,
          ),
        ],
      ],
    );
  }

  Widget _buildHomeServiceCard() {
    return _buildCard(
      'Home Service',
      Icons.home_work,
      [
        if (_isEditMode) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.home_work,
                  color: _homeServiceAvailable ? Colors.red : Colors.grey,
                  size: 24,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Home Service Available',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _homeServiceAvailable
                            ? 'Customers can book services at home'
                            : 'Only in-shop services available',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _homeServiceAvailable,
                  onChanged: (value) {
                    setState(() {
                      _homeServiceAvailable = value;
                    });
                  },
                  activeColor: Colors.red,
                ),
              ],
            ),
          ),
        ] else ...[
          _buildDetailRow(
            Icons.home_work,
            'Home Service',
            _currentShop!.homeServiceAvailable ? 'Available' : 'Not Available',
            _currentShop!.homeServiceAvailable ? Colors.red : Colors.grey,
          ),
        ],
      ],
    );
  }

  Widget _buildGenderCard() {
    return _buildCard(
      'Gender / Customer Type',
      Icons.wc,
      [
        if (_isEditMode) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select which customers you serve',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButton<String>(
                    value: _selectedGender,
                    hint: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('Select gender'),
                    ),
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    items: ['Men', 'Women', 'Family'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(value),
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedGender = newValue;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          _buildDetailRow(
            Icons.wc,
            'Customer Type',
            _selectedGender ?? _currentShop?.gender ?? 'Not specified',
            Colors.grey,
          ),
        ],
      ],
    );
  }

  Widget _buildDetailsCard() {
    return _buildCard(
      'Shop Details',
      Icons.info_outline,
      [
        if (_isEditMode) ...[
          _buildEditableDetailRow(
            Icons.location_on,
            'Address',
            _addressController,
            Colors.red,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Address is required';
              }
              return null;
            },
          ),
        ] else ...[
          _buildDetailRow(
            Icons.location_on,
            'Address',
            _currentShop!.address,
            Colors.red,
          ),
        ],
        const SizedBox(height: 16),
        _buildDetailRow(
          Icons.description,
          'Description',
          _currentShop!.description.isEmpty
              ? 'No description provided'
              : _currentShop!.description,
          Colors.orange,
        ),
      ],
    );
  }

  Widget _buildAmenitiesCard() {
    return _buildCard(
      'Amenities & Features',
      Icons.featured_play_list,
      [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: _currentShop!.amenities.map((amenity) {
            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 16,
                    color: Colors.red.shade600,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    amenity,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildGalleryCard() {
    return _buildCard(
      'Photo Gallery',
      Icons.photo_library,
      [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1,
          ),
          itemCount: _currentShop!.images.length,
          itemBuilder: (context, index) {
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  _currentShop!.images[index],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade200,
                      child: Icon(
                        Icons.image_not_supported,
                        color: Colors.grey.shade400,
                        size: 40,
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.grey.shade200,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                          color: const Color(0xFFE53935),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLocationCard() {
    return _buildCard(
      'Location',
      Icons.map,
      [
        Row(
          children: [
            Icon(
              Icons.gps_fixed,
              color: Colors.blue.shade600,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              'Coordinates',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: Row(
            children: [
              Text(
                'Lat: ${_currentShop!.coordinates![1].toStringAsFixed(6)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'Lng: ${_currentShop!.coordinates![0].toStringAsFixed(6)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCreationInfoCard() {
    return _buildCard(
      'Shop Information',
      Icons.info,
      [
        _buildInfoRow(
          'Created On',
          _formatDate(_currentShop!.createdAt),
          Icons.calendar_today,
        ),
        const SizedBox(height: 12),
        _buildInfoRow(
          'Last Updated',
          _formatDate(_currentShop!.updatedAt),
          Icons.update,
        ),
        const SizedBox(height: 12),
        _buildInfoRow(
          'Shop ID',
          _currentShop!.id,
          Icons.fingerprint,
        ),
      ],
    );
  }

  Widget _buildCard(String title, IconData icon, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFFE53935),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildEditableDetailRow(
    IconData icon,
    String label,
    TextEditingController controller,
    Color color, {
    String? Function(String?)? validator,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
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
                const SizedBox(height: 4),
                TextFormField(
                  controller: controller,
                  validator: validator,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    IconData icon,
    String label,
    String value,
    Color color, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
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
            if (onTap != null)
              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.grey.shade600,
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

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
}
