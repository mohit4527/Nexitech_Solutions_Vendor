import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'services_api.dart';
import '../categories/category_api.dart';
import '../auth/auth_providers.dart';
import '../../core/api_client.dart';

/// Add new service screen for vendor
class AddServiceScreen extends ConsumerStatefulWidget {
  const AddServiceScreen({super.key});

  @override
  ConsumerState<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends ConsumerState<AddServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _durationController = TextEditingController();

  bool _isLoading = false;
  String? _selectedCategoryId;
  File? _selectedImage; // Keep for backward compatibility
  List<File> _selectedImages = []; // Multiple images (2-3)
  final ImagePicker _imagePicker = ImagePicker();
  @override
  void initState() {
    super.initState();
    // Auto-select first category when available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setInitialCategory();
    });
  }

  void _setInitialCategory() {
    final categoriesAsync = ref.read(activeCategoriesProvider);
    categoriesAsync.whenData((categories) {
      if (categories.isNotEmpty && _selectedCategoryId == null) {
        setState(() {
          _selectedCategoryId = categories.first.id;
        });
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  /// Get user's salon ID from /salons API, create one if none exists
  Future<String?> _getUserSalonId() async {
    try {
      final apiClient = ref.read(apiClientProvider);
      final currentUser = ref.read(currentUserProvider);
      print('🏢 [ADD_SERVICE] Fetching user salons...');

      final response = await apiClient.get<dynamic>('/salons');

      print('🏢 [SALON_API] Response status: ${response.statusCode}');
      print('🏢 [SALON_API] Raw response data: ${response.data}');
      print('🏢 [SALON_API] Response type: ${response.data.runtimeType}');

      if (response.statusCode == 200 && response.data != null) {
        // API returns {salons: [...]} not direct array
        final responseData = response.data as Map<String, dynamic>;
        final salons = (responseData['salons'] ?? <dynamic>[]) as List<dynamic>;
        print('🏢 [SALON_API] Found ${salons.length} salons');

        if (salons.isNotEmpty) {
          // Find a salon owned by the current user
          String? ownedSalonId;
          String? ownedSalonName;

          for (int i = 0; i < salons.length; i++) {
            final salon = salons[i] as Map<String, dynamic>;
            print(
                '🏢 [SALON_API] Salon $i: ${salon['name']} (ID: ${salon['_id']})');

            // Check if this salon belongs to the current user
            final owner = salon['owner'] as Map<String, dynamic>?;
            final ownerId = owner?['_id'];
            final currentUserId = currentUser?.id;

            print(
                '🏢 [SALON_API] Owner ID: $ownerId, Current User ID: $currentUserId');

            if (ownerId == currentUserId) {
              ownedSalonId = (salon['_id'] ?? salon['id']) as String?;
              ownedSalonName = (salon['name'] ?? 'Unknown') as String?;
              print(
                  '🏢 [SALON_API] ✅ Found owned salon: $ownedSalonName (ID: $ownedSalonId)');
              break;
            }
          }

          if (ownedSalonId != null) {
            print(
                '🏢 [SALON_API] ✅ Using owned salon: $ownedSalonName (ID: $ownedSalonId)');
            return ownedSalonId;
          } else {
            print(
                '🏢 [SALON_API] ❌ No owned salons found, creating default salon...');
            return await _createDefaultSalon();
          }
        } else {
          print('🏢 [SALON_API] ❌ No salons found, creating default salon...');
          return await _createDefaultSalon();
        }
      } else {
        print(
            '🏢 [SALON_API] ❌ Failed to fetch salons: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('🏢 [SALON_API] ❌ Error fetching salons: $e');
      return null;
    }
  }

  /// Create a default salon for the user
  Future<String?> _createDefaultSalon() async {
    try {
      final apiClient = ref.read(apiClientProvider);
      final currentUser = ref.read(currentUserProvider);

      final salonData = {
        'name': '${currentUser?.name ?? "My"} Salon',
        'description': 'Professional beauty salon services',
        'address': {
          'street': 'Main Street',
          'city': 'City',
          'state': 'State',
          'postalCode': '100001',
          'country': 'India'
        },
        'phone': currentUser?.phoneNumber ?? '9999999999',
        'email': currentUser?.email ?? 'salon@example.com',
        'services': <String>[],
        'workingHours': {
          'monday': {'open': '09:00', 'close': '18:00'},
          'tuesday': {'open': '09:00', 'close': '18:00'},
          'wednesday': {'open': '09:00', 'close': '18:00'},
          'thursday': {'open': '09:00', 'close': '18:00'},
          'friday': {'open': '09:00', 'close': '18:00'},
          'saturday': {'open': '09:00', 'close': '18:00'},
          'sunday': {'open': '10:00', 'close': '17:00'}
        }
      };

      print('🏢 [CREATE_SALON] Creating salon with data: $salonData');

      final response =
          await apiClient.post<dynamic>('/salons', data: salonData);

      print('🏢 [CREATE_SALON] Response status: ${response.statusCode}');
      print('🏢 [CREATE_SALON] Response data: ${response.data}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final salon = response.data as Map<String, dynamic>;
        final salonId = salon['_id'] ?? salon['id'];
        print('🏢 [CREATE_SALON] ✅ Created salon with ID: $salonId');
        return salonId?.toString();
      } else {
        print(
            '🏢 [CREATE_SALON] Failed to create salon: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('🏢 [CREATE_SALON] Error creating salon: $e');
      return null;
    }
  }

  /// Pick image from gallery or camera
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
        print('📷 [IMAGE_PICKER] Selected image: ${image.path}');
      }
    } catch (e) {
      print('📷 [IMAGE_PICKER] Error picking image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error picking image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Pick multiple images (2-3)
  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (images.isNotEmpty) {
        setState(() {
          // Add only up to 3 images total
          final remainingSlots = 3 - _selectedImages.length;
          final imagesToAdd = images.take(remainingSlots).toList();
          _selectedImages.addAll(imagesToAdd.map((e) => File(e.path)));
        });
        print(
            '📷 [IMAGE_PICKER] Selected ${images.length} images, total now: ${_selectedImages.length}');

        if (_selectedImages.length >= 2) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '✅ ${_selectedImages.length} photos added! Service images ready.'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      print('📷 [IMAGE_PICKER] Error picking images: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error picking images: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _saveService() async {
    if (!_formKey.currentState!.validate()) return;

    // Check if category is selected
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Please select a category first.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Get category name from selected ID for consistency
      final categoriesAsync = ref.read(activeCategoriesProvider);

      print('🏷️ [ADD_SERVICE] Starting category validation...');
      print('🏷️ [ADD_SERVICE] Selected category ID: $_selectedCategoryId');

      await categoriesAsync.when(
        data: (categories) async {
          print('🏷️ [ADD_SERVICE] Available categories:');
          for (var cat in categories) {
            print('  - ID: ${cat.id}, Name: ${cat.name}');
          }

          final selectedCategory = categories.firstWhere(
            (cat) => cat.id == _selectedCategoryId,
            orElse: () => categories.first,
          );
          final categoryName = selectedCategory.name;
          print(
              '🏷️ [ADD_SERVICE] ✅ Selected category ID: $_selectedCategoryId');
          print('🏷️ [ADD_SERVICE] ✅ Selected category name: $categoryName');
          print('🏷️ [ADD_SERVICE] ✅ This ID will be sent to API');
        },
        loading: () async {
          print('🏷️ [ADD_SERVICE] ⏳ Categories still loading...');
        },
        error: (error, stack) async {
          print('❌ [ADD_SERVICE] Error loading categories: $error');
        },
      );

      // Create service request with better validation
      final serviceName = _nameController.text.trim().isEmpty
          ? 'Test Service'
          : _nameController.text.trim();
      final serviceDesc = _descriptionController.text.trim().isEmpty
          ? 'Professional service'
          : _descriptionController.text.trim();
      final servicePrice = _priceController.text.trim().isEmpty
          ? 100.0
          : double.parse(_priceController.text.trim());
      final serviceDuration = _durationController.text.trim().isEmpty
          ? 30
          : int.parse(_durationController.text.trim());

      print('🛠️ [ADD_SERVICE] Creating service:');
      print('  Name: $serviceName');
      print('  Description: $serviceDesc');
      print('  Price: $servicePrice');
      print('  Duration: $serviceDuration');
      print('  Category ID: $_selectedCategoryId');

      // Get current user's salon ID from /salons API
      final userSalonId = await _getUserSalonId();

      if (userSalonId == null || userSalonId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                '❌ Unable to get or create salon. Please try again or contact support.'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isLoading = false);
        return;
      }

      print(
          '🏢 [ADD_SERVICE] Using salon ID from API: $userSalonId'); // API expects category ID, not name!
      print(
          '🏷️ [ADD_SERVICE] Using category ID for API: $_selectedCategoryId');

      // Dynamic request with CORRECT API field names
      final request = ServiceRequest(
        title: serviceName, // name → title
        description: serviceDesc,
        price: servicePrice,
        durationMins: serviceDuration, // duration → durationMins
        category: _selectedCategoryId!, // API expects category ID, not name!
        salonId: userSalonId, // Real user's salon/vendor ID
      );

      // Backend only supports single image upload, so use first image if multiple selected
      if (_selectedImages.isNotEmpty) {
        print(
            '📸 [ADD_SERVICE] Uploading first image from ${_selectedImages.length} selected images');
        await ref
            .read(servicesProvider.notifier)
            .createServiceWithImage(request, _selectedImages.first);
      } else if (_selectedImage != null) {
        // Backward compatibility: single image
        print('📸 [ADD_SERVICE] Uploading single selected image');
        await ref
            .read(servicesProvider.notifier)
            .createServiceWithImage(request, _selectedImage);
      } else {
        print(
            '⚠️ [ADD_SERVICE] No image provided, creating service without image');
        await ref.read(servicesProvider.notifier).createService(request);
      }

      // Refresh services list to show new service
      ref.invalidate(servicesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🎉 Service "${request.title}" added successfully!'),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.of(context).pop(true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          '🛠️ Add Service',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFE53935),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Service Name
            _buildTextField(
              controller: _nameController,
              label: 'Service Name',
              hint: 'e.g., Haircut, Massage, Facial',
              icon: Icons.design_services,
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Please enter service name';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Description
            _buildTextField(
              controller: _descriptionController,
              label: 'Description',
              hint: 'Describe your service...',
              icon: Icons.description,
              maxLines: 3,
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Please enter description';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Price
            _buildTextField(
              controller: _priceController,
              label: 'Price (₹)',
              hint: '₹500',
              icon: Icons.currency_rupee,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Please enter price';
                }
                if (double.tryParse(value!) == null) {
                  return 'Please enter valid price';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Category Dropdown (Manual Selection)
            Consumer(
              builder: (context, ref, child) {
                final categoriesAsync = ref.watch(activeCategoriesProvider);

                return categoriesAsync.when(
                  data: (categories) {
                    return _buildCategoryDropdown(categories);
                  },
                  loading: () => Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Text('Loading categories...'),
                      ],
                    ),
                  ),
                  error: (error, stack) => Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error, color: Colors.red[600]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Error loading categories: $error',
                            style: TextStyle(color: Colors.red[600]),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // Image Picker
            _buildImagePicker(),

            const SizedBox(height: 16),

            // Duration
            _buildTextField(
              controller: _durationController,
              label: 'Duration (minutes)',
              hint: '30',
              icon: Icons.access_time,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Please enter duration';
                }
                if (int.tryParse(value!) == null) {
                  return 'Please enter valid duration';
                }
                return null;
              },
            ),

            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveService,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE53935),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        '💾 Save Service',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Container(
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
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFFE53935)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  /// Build category dropdown widget
  Widget _buildCategoryDropdown(List<Category> categories) {
    return Container(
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
      child: DropdownButtonFormField<String>(
        value: _selectedCategoryId,
        decoration: InputDecoration(
          labelText: 'Select Category *',
          prefixIcon: const Icon(Icons.category, color: Color(0xFFE53935)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        hint: const Text('Choose a category'),
        items: categories.map((category) {
          return DropdownMenuItem<String>(
            value: category.id,
            child: Text(category.name),
          );
        }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            _selectedCategoryId = newValue;
          });
        },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select a category';
          }
          return null;
        },
      ),
    );
  }

  /// Build image picker widget (supports 2-3 images)
  Widget _buildImagePicker() {
    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.image, color: Color(0xFFE53935)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Service Images (2-3 photos)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${_selectedImages.length}/3 photos',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _selectedImages.length < 3 ? _pickImages : null,
                  icon: const Icon(Icons.add_photo_alternate),
                  label: const Text('Add Photos'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFE53935),
                  ),
                ),
              ],
            ),
          ),
          if (_selectedImages.isNotEmpty) ...[
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _selectedImages.length,
                itemBuilder: (context, index) {
                  return Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: FileImage(_selectedImages[index]),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Image number badge
                        Positioned(
                          bottom: 4,
                          left: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '#${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        // Remove button
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              onPressed: () {
                                setState(() {
                                  _selectedImages.removeAt(index);
                                });
                              },
                              icon: const Icon(Icons.close,
                                  color: Colors.white, size: 18),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 28,
                                minHeight: 28,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ] else ...[
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.image_outlined, size: 32, color: Colors.grey),
                    SizedBox(height: 8),
                    Text(
                      'Add 2-3 service photos',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
