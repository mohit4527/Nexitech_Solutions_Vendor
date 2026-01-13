/// Modern Shop Setup Screen - Complete vendor onboarding with API integration
///
/// Multi-step wizard for vendors to set up their salon/shop details
/// Integrated with salon creation API for seamless onboarding
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/services/geocoding_service.dart';
import '../../widgets/animated_button.dart';
import '../../core/widgets/fixs_logo.dart';
import '../auth/auth_providers.dart';
import '../../debug/token_debug.dart';
import '../shops/shop_service.dart';

// Shop Setup State Provider
class ShopSetupState {
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;
  final Map<String, dynamic> formData;

  const ShopSetupState({
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
    this.formData = const {},
  });

  ShopSetupState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
    Map<String, dynamic>? formData,
  }) {
    return ShopSetupState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      successMessage: successMessage,
      formData: formData ?? this.formData,
    );
  }
}

class ShopSetupNotifier extends StateNotifier<ShopSetupState> {
  ShopSetupNotifier() : super(const ShopSetupState());

  final Dio _dio = Dio();

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  Future<void> createSalon(Map<String, dynamic> salonData, String token) async {
    print('🏪 [SALON_API] Starting salon creation...');
    print(
        '🏪 [SALON_API] Token received: ${token.length > 20 ? token.substring(0, 20) + '...' : token}');
    print('🏪 [SALON_API] Original data: $salonData');
    print('📍 [SALON_API] Address type: ${salonData['address'].runtimeType}');
    print('📍 [SALON_API] Address value: ${salonData['address']}');

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      // Address is now a string, coordinates are separate if provided
      print('✅ [SALON_API] Address format: String');
      print(
          '✅ [SALON_API] Coordinates: ${salonData['coordinates'] ?? 'Not provided'}');

      print('🏪 [SALON_API] Final data to send: $salonData');

      await _attemptSalonCreation(salonData, token);
    } catch (e) {
      print('❌ [SALON_API] Unexpected error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An unexpected error occurred: $e',
      );
    }
  }

  Future<void> _attemptSalonCreation(
      Map<String, dynamic> salonData, String token,
      {int retryCount = 0}) async {
    final url = 'https://backend.fixsservices.com/api/salons';

    print('🌐 [SALON_API] Request URL: $url');
    print('🔑 [SALON_API] Authorization token: Bearer $token');

    try {
      // Create FormData for multipart request
      final formData = FormData();

      // Add fields with proper JSON encoding for complex types
      salonData.forEach((key, value) {
        if (value != null && key != 'photos' && key != 'kycDocs') {
          if (key == 'workingHours' && value is Map) {
            // Convert workingHours object to JSON string
            formData.fields.add(MapEntry(
                key, '{"start":"${value['start']}","end":"${value['end']}"}'));
          } else if (key == 'amenities' && value is List) {
            // Convert amenities list to JSON string
            final amenitiesJson = value.map((e) => '"$e"').join(',');
            formData.fields.add(MapEntry(key, '[$amenitiesJson]'));
          } else if (key == 'coordinates' && value is List) {
            // Convert coordinates list to JSON string
            formData.fields.add(MapEntry(key, '[${value.join(',')}]'));
          } else if (key == 'homeServiceAvailable') {
            // Explicitly handle boolean to ensure correct API format
            formData.fields.add(MapEntry(key, value.toString().toLowerCase()));
          } else {
            formData.fields.add(MapEntry(key, value.toString()));
          }
        }
      });

      print('📤 [SALON_API] FormData fields: ${formData.fields}');

      final response = await _dio.post<dynamic>(
        url,
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      print('📥 [SALON_API] Response status: ${response.statusCode}');
      print('📥 [SALON_API] Response data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ [SALON_API] Salon created successfully');
        state = state.copyWith(
          isLoading: false,
          successMessage: 'Salon created successfully!',
        );
      } else {
        throw Exception('Failed to create salon: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      print('❌ [SALON_API] DioException: ${e.message}');
      print('❌ [SALON_API] Response data: ${e.response?.data}');

      // Handle 401 unauthorized - token expired
      if (e.response?.statusCode == 401 && retryCount == 0) {
        print('🔄 [SALON_API] Token expired, attempting to refresh...');

        // Token has expired, notify parent to refresh and retry
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'AUTH_TOKEN_EXPIRED',
        );
        return;
      }

      String errorMessage = 'Failed to create salon';
      if (e.response?.data is Map) {
        final data = e.response!.data as Map;
        errorMessage = data['message']?.toString() ?? errorMessage;
      }

      state = state.copyWith(
        isLoading: false,
        errorMessage: errorMessage,
      );
    }
  }

  Future<void> retrySalonCreation(
      Map<String, dynamic> salonData, String newToken) async {
    print('🔄 [SALON_API] Retrying salon creation with new token...');
    state = state.copyWith(isLoading: true, errorMessage: null);

    await _attemptSalonCreation(salonData, newToken, retryCount: 1);
  }

  /// Create salon with images (multipart upload)
  Future<void> createSalonWithImages(
    Map<String, dynamic> salonData,
    List<String> imagePaths,
    String token,
  ) async {
    print('🏪 [SALON_API] Starting salon creation with images...');
    print('📸 [SALON_API] Images to upload: ${imagePaths.length}');

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final url = 'https://backend.fixsservices.com/api/salons';
      final formData = FormData();

      // Add text fields
      salonData.forEach((key, value) {
        if (value != null) {
          if (key == 'workingHours' && value is Map) {
            formData.fields.add(MapEntry(
                key, '{"start":"${value['start']}","end":"${value['end']}"}'));
          } else if (key == 'amenities' && value is List) {
            final amenitiesJson = value.map((e) => '"$e"').join(',');
            formData.fields.add(MapEntry(key, '[$amenitiesJson]'));
          } else if (key == 'coordinates' && value is List) {
            formData.fields.add(MapEntry(key, '[${value.join(',')}]'));
          } else if (key == 'homeServiceAvailable') {
            formData.fields.add(MapEntry(key, value.toString().toLowerCase()));
          } else {
            formData.fields.add(MapEntry(key, value.toString()));
          }
        }
      });

      // Add image files
      for (int i = 0; i < imagePaths.length; i++) {
        final imagePath = imagePaths[i];
        print('📸 [SALON_API] Adding image ${i + 1}: $imagePath');

        formData.files.add(
          MapEntry(
            'photos', // Backend expects 'photos' field
            await MultipartFile.fromFile(
              imagePath,
              filename: 'salon_image_${i + 1}.jpg',
            ),
          ),
        );
      }

      print('📤 [SALON_API] Sending ${formData.files.length} images');

      final response = await _dio.post<dynamic>(
        url,
        data: formData,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      print('📥 [SALON_API] Response: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ [SALON_API] Salon created with images successfully!');
        state = state.copyWith(
          isLoading: false,
          successMessage: 'Salon created successfully!',
        );
      } else {
        throw Exception('Failed to create salon');
      }
    } on DioException catch (e) {
      print('❌ [SALON_API] Error: ${e.message}');
      print('❌ [SALON_API] Response: ${e.response?.data}');

      if (e.response?.statusCode == 401) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'AUTH_TOKEN_EXPIRED',
        );
        return;
      }

      String errorMessage = 'Failed to create salon';
      if (e.response?.data is Map) {
        errorMessage = e.response!.data['message']?.toString() ?? errorMessage;
      }

      state = state.copyWith(
        isLoading: false,
        errorMessage: errorMessage,
      );
    } catch (e) {
      print('❌ [SALON_API] Unexpected error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unexpected error: $e',
      );
    }
  }
}

final shopSetupProvider =
    StateNotifierProvider<ShopSetupNotifier, ShopSetupState>(
  (ref) => ShopSetupNotifier(),
);

class ShopSetupScreen extends ConsumerStatefulWidget {
  const ShopSetupScreen({super.key});

  @override
  ConsumerState<ShopSetupScreen> createState() => _ShopSetupScreenState();
}

class _ShopSetupScreenState extends ConsumerState<ShopSetupScreen> {
  final PageController _pageController = PageController();

  // Form Controllers
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();

  // Form Data
  List<String> _selectedAmenities = [];
  List<String> _uploadedImages = [];
  bool _homeServiceAvailable = false;
  String? _selectedGender; // New: Gender field

  // Store salon data for retry
  Map<String, dynamic>? _lastSalonData;

  final List<String> _availableAmenities = [
    'WiFi',
    'AC',
    'Parking',
    'Card Payment',
    'Online Booking',
    'Wheelchair Accessible',
    'Kids Friendly',
    'Music System',
    'TV',
    'Magazine/Books',
  ];

  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    // Set default working hours
    _startTimeController.text = '09:00';
    _endTimeController.text = '21:00';
    print('🏪 [SHOP_SETUP] Modern shop setup screen initialized');
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _descriptionController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shopSetupState = ref.watch(shopSetupProvider);

    print('🔄 [SHOP_SETUP] Build method called - Step: $_currentStep');
    print('🔄 [SHOP_SETUP] Loading: ${shopSetupState.isLoading}');

    // Show error if any
    if (shopSetupState.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Check if it's a token expiration error
        if (shopSetupState.errorMessage == 'AUTH_TOKEN_EXPIRED') {
          _handleTokenExpiration();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(shopSetupState.errorMessage!),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        ref.read(shopSetupProvider.notifier).clearError();
      });
    }

    // Show success and navigate to dashboard
    if (shopSetupState.successMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(shopSetupState.successMessage!),
            backgroundColor: Colors.green,
          ),
        );
        print(
            '✅ [SHOP_SETUP] Setup completed successfully, refreshing shops and navigating to dashboard...');

        // Refresh shops list to reflect the new shop
        ref.read(shopsProvider.notifier).fetchShops().then((_) {
          if (mounted) {
            context.go('/dashboard');
          }
        });
      });
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header Section - Similar to Login/Signup
          Container(
            padding:
                const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 30),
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
                // Logo and Back Button Row
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (_currentStep > 0) {
                          _previousStep();
                        } else {
                          context.go('/dashboard');
                        }
                      },
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FixsLogoHeader(size: 40),
                          SizedBox(width: 12),
                          Text(
                            'Shop Setup',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 48), // Balance the back button
                  ],
                ),

                const SizedBox(height: 20),

                // Progress Indicator
                Row(
                  children: List.generate(3, (index) {
                    return Expanded(
                      child: Container(
                        margin: EdgeInsets.symmetric(
                            horizontal: index == 1 ? 8 : 0),
                        height: 4,
                        decoration: BoxDecoration(
                          color: index <= _currentStep
                              ? Colors.white
                              : Colors.white.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 16),

                // Step Title
                Text(
                  _getStepTitle(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                Text(
                  _getStepSubtitle(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // Main Content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildBasicInfoStep(),
                _buildAddressStep(),
                _buildAmenitiesStep(),
              ],
            ),
          ),

          // Bottom Navigation
          if (shopSetupState.isLoading)
            const Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE53935)),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousStep,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE53935)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Text(
                          'Previous',
                          style: TextStyle(
                            color: Color(0xFFE53935),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  if (_currentStep > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: _currentStep > 0 ? 1 : 2,
                    child: AnimatedButton(
                      onPressed: _currentStep < 2 ? _nextStep : _submitForm,
                      child: Text(
                        _currentStep < 2 ? 'Next' : 'Complete Setup',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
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

  String _getStepTitle() {
    switch (_currentStep) {
      case 0:
        return 'Basic Information';
      case 1:
        return 'Address & Location';
      case 2:
        return 'Amenities & Features';
      default:
        return 'Shop Setup';
    }
  }

  String _getStepSubtitle() {
    switch (_currentStep) {
      case 0:
        return 'Tell us about your salon';
      case 1:
        return 'Where is your salon located?';
      case 2:
        return 'What facilities do you offer?';
      default:
        return 'Complete your salon profile';
    }
  }

  Widget _buildBasicInfoStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Salon Name',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              hintText: 'Enter your salon name',
              prefixIcon: const Icon(Icons.store),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE53935), width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Phone Number',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: InputDecoration(
              hintText: 'Enter phone number',
              prefixIcon: const Icon(Icons.phone),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE53935), width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Email Address',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: 'Enter email address',
              prefixIcon: const Icon(Icons.email),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE53935), width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Gender / Customer Type',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButton<String>(
              value: _selectedGender,
              hint: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Select which customers you serve',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              isExpanded: true,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(
                  value: 'male',
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Men'),
                  ),
                ),
                DropdownMenuItem(
                  value: 'female',
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Women'),
                  ),
                ),
                DropdownMenuItem(
                  value: 'family',
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Family (Men & Women)'),
                  ),
                ),
              ],
              onChanged: (String? newValue) {
                setState(() {
                  _selectedGender = newValue;
                });
              },
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Description',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _descriptionController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Describe your salon and services...',
              prefixIcon: const Padding(
                padding: EdgeInsets.only(bottom: 60),
                child: Icon(Icons.description),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE53935), width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildAddressStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Street Address',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _streetController,
            decoration: InputDecoration(
              hintText: 'Enter street address',
              prefixIcon: const Icon(Icons.location_on),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE53935), width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'City',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _cityController,
                      decoration: InputDecoration(
                        hintText: 'Enter city',
                        prefixIcon: const Icon(Icons.location_city),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: Color(0xFFE53935), width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'State',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _stateController,
                      decoration: InputDecoration(
                        hintText: 'Enter state',
                        prefixIcon: const Icon(Icons.map),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: Color(0xFFE53935), width: 2),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Pin Code',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _pincodeController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            decoration: InputDecoration(
              hintText: 'Enter pin code',
              prefixIcon: const Icon(Icons.pin_drop),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE53935), width: 2),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            'Coordinates (Optional)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add precise location coordinates for better visibility',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _latController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Latitude',
                    hintText: '19.0760',
                    prefixIcon: const Icon(Icons.gps_fixed),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Color(0xFFE53935), width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _lngController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Longitude',
                    hintText: '72.8777',
                    prefixIcon: const Icon(Icons.gps_fixed),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Color(0xFFE53935), width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _autoFetchCoordinates,
              icon: const Icon(Icons.auto_fix_high, size: 18),
              label: const Text('Auto-Fetch Coordinates from Address'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade50,
                foregroundColor: Colors.green.shade700,
                elevation: 0,
                side: BorderSide(color: Colors.green.shade200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),

          // Working Hours Section
          const Text(
            'Working Hours',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Set your shop operating hours',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _startTimeController,
                  decoration: const InputDecoration(
                    labelText: 'Start Time (e.g., 09:00)',
                    hintText: '09:00',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.login),
                  ),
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
                child: TextFormField(
                  controller: _endTimeController,
                  decoration: const InputDecoration(
                    labelText: 'End Time (e.g., 21:00)',
                    hintText: '21:00',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.logout),
                  ),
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
          const SizedBox(height: 24),

          // Home Service Section
          const Text(
            'Home Service',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Do you provide services at customer\'s home?',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.home_work,
                  color: _homeServiceAvailable ? Colors.green : Colors.grey,
                  size: 24,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Home Service Available',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _homeServiceAvailable
                            ? 'Customers can book services at home'
                            : 'Only in-shop services available',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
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
                  activeColor: Colors.green,
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildAmenitiesStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Amenities',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Choose the facilities available at your salon',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _availableAmenities.map((amenity) {
              final isSelected = _selectedAmenities.contains(amenity);
              return FilterChip(
                label: Text(
                  amenity,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedAmenities.add(amenity);
                    } else {
                      _selectedAmenities.remove(amenity);
                    }
                  });
                },
                backgroundColor: Colors.grey.shade100,
                selectedColor: const Color(0xFFE53935),
                checkmarkColor: Colors.white,
                side: BorderSide(
                  color: isSelected
                      ? const Color(0xFFE53935)
                      : Colors.grey.shade300,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 40),
          const Text(
            'Shop Images',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add photos of your salon (Optional)',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.grey.shade300,
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: InkWell(
              onTap: _pickImage,
              borderRadius: BorderRadius.circular(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 40,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to add photos',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'JPG, PNG (Max 5MB)',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_uploadedImages.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Uploaded Images (${_uploadedImages.length})',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _uploadedImages.length,
                itemBuilder: (context, index) {
                  return Container(
                    width: 80,
                    height: 80,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 80,
                            height: 80,
                            color: Colors.grey.shade200,
                            child: const Icon(
                              Icons.image,
                              color: Colors.grey,
                              size: 30,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _uploadedImages.removeAt(index);
                              });
                            },
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 14,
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
          ],
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_nameController.text.trim().isEmpty) {
        _showError('Salon name is required');
        return;
      }
      if (_phoneController.text.trim().isEmpty ||
          _phoneController.text.trim().length != 10) {
        _showError('Valid 10-digit phone number is required');
        return;
      }
      if (_emailController.text.trim().isEmpty ||
          !_emailController.text.trim().contains('@')) {
        _showError('Valid email address is required');
        return;
      }
      if (_descriptionController.text.trim().isEmpty ||
          _descriptionController.text.trim().length < 20) {
        _showError('Description must be at least 20 characters');
        return;
      }

      setState(() {
        _currentStep = 1;
      });
      _pageController.animateToPage(
        1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else if (_currentStep == 1) {
      if (_validateAddressStep()) {
        setState(() {
          _currentStep = 2;
        });
        _pageController.animateToPage(
          2,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.animateToPage(
        _currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _validateAddressStep() {
    if (_streetController.text.trim().isEmpty) {
      _showError('Street address is required');
      return false;
    }
    if (_cityController.text.trim().isEmpty) {
      _showError('City is required');
      return false;
    }
    if (_stateController.text.trim().isEmpty) {
      _showError('State is required');
      return false;
    }
    if (_pincodeController.text.trim().isEmpty) {
      _showError('Pin code is required');
      return false;
    }
    if (_pincodeController.text.length != 6) {
      _showError('Pin code must be 6 digits');
      return false;
    }
    return true;
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _uploadedImages.add(image.path);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Image added successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      _showError('Error picking image: $e');
    }
  }

  Future<void> _autoFetchCoordinates() async {
    if (_streetController.text.trim().isEmpty ||
        _cityController.text.trim().isEmpty ||
        _stateController.text.trim().isEmpty ||
        _pincodeController.text.trim().isEmpty) {
      _showError('Please fill address details first to fetch coordinates');
      return;
    }

    try {
      final coordinates = await GeocodingService.getCoordinatesFromAddress(
        street: _streetController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        pincode: _pincodeController.text.trim(),
      );

      if (coordinates != null) {
        setState(() {
          _latController.text = coordinates['latitude']!.toStringAsFixed(6);
          _lngController.text = coordinates['longitude']!.toStringAsFixed(6);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Coordinates fetched successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        _showError(
            'Could not fetch coordinates for this address. Please enter manually.');
      }
    } catch (e) {
      _showError('Error fetching coordinates: $e');
    }
  }

  Future<void> _submitForm() async {
    // Validate all fields
    if (_nameController.text.trim().isEmpty) {
      _showError('Salon name is required');
      return;
    }

    if (_phoneController.text.trim().isEmpty ||
        _phoneController.text.trim().length != 10) {
      _showError('Valid 10-digit phone number is required');
      return;
    }

    if (_emailController.text.trim().isEmpty ||
        !_emailController.text.trim().contains('@')) {
      _showError('Valid email address is required');
      return;
    }

    if (_descriptionController.text.trim().isEmpty ||
        _descriptionController.text.trim().length < 20) {
      _showError('Description must be at least 20 characters');
      return;
    }

    if (!_validateAddressStep()) {
      return;
    }

    if (_selectedGender == null || _selectedGender!.isEmpty) {
      _showError(
          'Please select which customers you serve (Men, Women, or Family)');
      return;
    }

    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
      _showError('User not authenticated');
      return;
    }

    final authState = ref.read(authStateProvider);
    if (authState.accessToken == null) {
      _showError('Authentication token not found');
      return;
    }

    // Debug: Check token availability before salon creation
    print('🔍 [SHOP_SETUP] Checking tokens before salon creation...');
    await TokenDebugger.checkTokensInStorage();
    print(
        '🔍 [SHOP_SETUP] AuthState token: ${authState.accessToken?.substring(0, authState.accessToken!.length > 20 ? 20 : authState.accessToken!.length)}...');

    // Prepare coordinates
    final coordinates = <double>[];
    if (_lngController.text.isNotEmpty && _latController.text.isNotEmpty) {
      try {
        coordinates.add(double.parse(_lngController.text)); // longitude first
        coordinates.add(double.parse(_latController.text)); // latitude second
      } catch (e) {
        // Invalid coordinates, continue without them
      }
    }

    // Create address string format for API
    String addressString =
        '${_streetController.text.trim()}, ${_cityController.text.trim()}, ${_stateController.text.trim()}, ${_pincodeController.text.trim()}';

    final salonData = {
      'name': _nameController.text.trim(),
      'address': addressString, // Send as string, not object
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'description': _descriptionController.text.trim(),
      'amenities': _selectedAmenities,
      'workingHours': {
        'start': _startTimeController.text.trim().isEmpty
            ? '09:00'
            : _startTimeController.text.trim(),
        'end': _endTimeController.text.trim().isEmpty
            ? '21:00'
            : _endTimeController.text.trim(),
      },
      'homeServiceAvailable': _homeServiceAvailable,
      'gender': _selectedGender, // New: Gender field
      // Add coordinates separately if needed
      if (coordinates.isNotEmpty) 'coordinates': coordinates,
    };

    // Store for potential retry
    _lastSalonData = salonData;

    // Upload with images (multipart if images present)
    await ref.read(shopSetupProvider.notifier).createSalonWithImages(
          salonData,
          _uploadedImages, // Pass image paths separately
          authState.accessToken!,
        );
  }

  Future<void> _handleTokenExpiration() async {
    print('🔄 [TOKEN] Handling token expiration...');

    // Try to refresh token
    try {
      // Force token refresh through auth provider
      final authNotifier = ref.read(authStateProvider.notifier);
      await authNotifier.refreshToken();

      // Wait a bit for state to update
      await Future.delayed(const Duration(milliseconds: 500), () {});

      final newAuthState = ref.read(authStateProvider);
      if (newAuthState.accessToken != null && _lastSalonData != null) {
        print(
            '🔄 [TOKEN] Token refreshed successfully, retrying salon creation...');

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🔄 Token refreshed, retrying...'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );

        await ref
            .read(shopSetupProvider.notifier)
            .retrySalonCreation(_lastSalonData!, newAuthState.accessToken!);
      } else {
        // Token refresh failed, redirect to login
        _handleAuthFailure();
      }
    } catch (e) {
      print('❌ [TOKEN] Token refresh failed: $e');
      _handleAuthFailure();
    }
  }

  void _handleAuthFailure() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('❌ Authentication failed. Please login again.'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );

    // Navigate to login after a delay
    Future.delayed(const Duration(seconds: 2), () {
      context.go('/login');
    });
  }
}
