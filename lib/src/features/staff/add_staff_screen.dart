import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'staff_api.dart';
import '../../core/api_client.dart';
import '../auth/auth_providers.dart';

/// Add new staff member screen for vendor
class AddStaffScreen extends ConsumerStatefulWidget {
  const AddStaffScreen({super.key});

  @override
  ConsumerState<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends ConsumerState<AddStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _experienceController = TextEditingController();
  final _salaryController = TextEditingController();
  final _totalServicesController = TextEditingController();
  final _commissionController = TextEditingController();

  String? _selectedProfilePhotoPath;
  DateTime _selectedJoinDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);

  final List<String> _selectedExpertise = [];
  final _expertiseOptions = [
    'Hair Cutting',
    'Hair Styling',
    'Hair Coloring',
    'Facial Treatment',
    'Body Massage',
    'Manicure',
    'Pedicure',
    'Eyebrow Threading',
    'Skin Care',
    'Makeup',
  ];

  bool _isActive = true;
  bool _isAvailable = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _experienceController.dispose();
    _salaryController.dispose();
    _totalServicesController.dispose();
    _commissionController.dispose();
    super.dispose();
  }

  /// Get or create salon ID for current user
  Future<String?> _getSalonId() async {
    try {
      print('🏢 [SALON_API] Fetching salons for current user...');
      final apiClient = ref.read(apiClientProvider);
      final currentUser = ref.read(currentUserProvider);

      final response = await apiClient.get('/salons');
      print('🏢 [SALON_API] Response status: ${response.statusCode}');
      print('🏢 [SALON_API] Response type: ${response.data.runtimeType}');

      if (response.statusCode == 200 && response.data != null) {
        // API returns {salons: [...]} not direct array
        final responseData = response.data as Map<String, dynamic>;
        final salons = (responseData['salons'] ?? []) as List<dynamic>;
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
              ownedSalonId = salon['_id']?.toString();    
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
        'services': [],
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

      print('🏢 [CREATE_SALON] Creating default salon...');
      print('🏢 [CREATE_SALON] Salon data: $salonData');

      final response = await apiClient.post('/salons', data: salonData);

      print('📥 [CREATE_SALON] Response status: ${response.statusCode}');
      print('📥 [CREATE_SALON] Response data: ${response.data}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = response.data as Map<String, dynamic>;
        final createdSalon = responseData['salon'] ?? responseData;
        final salonId = createdSalon['_id'] ?? createdSalon['id'];

        print('✅ [CREATE_SALON] Salon created successfully with ID: $salonId');
        return salonId?.toString();
      } else {
        print(
            '❌ [CREATE_SALON] Failed to create salon: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('💥 [CREATE_SALON] Error creating salon: $e');
      return null;
    }
  }

  /// Pick profile photo from gallery or camera
  Future<void> _pickProfilePhoto() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await showDialog<XFile?>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Select Profile Photo'),
          content: const Text('Choose photo source'),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.pop(context,
                    await picker.pickImage(source: ImageSource.camera));
              },
              child: const Text('Camera'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context,
                    await picker.pickImage(source: ImageSource.gallery));
              },
              child: const Text('Gallery'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );

      if (image != null) {
        setState(() {
          _selectedProfilePhotoPath = image.path;
        });
        print('📸 [PHOTO] Selected photo: ${image.path}');
      }
    } catch (e) {
      print('📸 [PHOTO] Error picking photo: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error selecting photo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveStaff() async {
    try {
      print('🎯 AddStaffScreen: Starting form submission...');

      // Validate form
      if (!_formKey.currentState!.validate()) {
        print('🎯 AddStaffScreen: ❌ Form validation failed');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please fill in all required fields'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Validate expertise selection
      if (_selectedExpertise.isEmpty) {
        print('🎯 AddStaffScreen: ❌ No expertise selected');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select at least one area of expertise'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Validate commission rate
      if (_commissionController.text.trim().isEmpty ||
          double.tryParse(_commissionController.text.trim()) == null) {
        print('🎯 AddStaffScreen: ❌ Invalid commission rate');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter valid commission rate'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      print(
          '🔥 [VIP_UI_DEBUG] =================== FORM VALIDATION PASSED ===================');
      print('🔥 [VIP_UI_DEBUG] Form data validation successful!');
      print('🔥 [VIP_UI_DEBUG] Raw form input data:');
      print(
          '🔥 [VIP_UI_DEBUG]   Name Controller: "${_nameController.text}" (length: ${_nameController.text.length})');
      print(
          '🔥 [VIP_UI_DEBUG]   Email Controller: "${_emailController.text}" (length: ${_emailController.text.length})');
      print(
          '🔥 [VIP_UI_DEBUG]   Mobile Controller: "${_mobileController.text}" (length: ${_mobileController.text.length})');
      print(
          '🔥 [VIP_UI_DEBUG]   Experience Controller: "${_experienceController.text}" (length: ${_experienceController.text.length})');
      print(
          '🔥 [VIP_UI_DEBUG]   Salary Controller: "${_salaryController.text}" (length: ${_salaryController.text.length})');
      print(
          '🔥 [VIP_UI_DEBUG]   Selected Expertise: $_selectedExpertise (type: ${_selectedExpertise.runtimeType}, length: ${_selectedExpertise.length})');
      print(
          '🔥 [VIP_UI_DEBUG]   Profile Photo Path: $_selectedProfilePhotoPath');
      print(
          '🔥 [VIP_UI_DEBUG]   Is Available: $_isAvailable (type: ${_isAvailable.runtimeType})');

      setState(() => _isLoading = true);
      print('🔥 [VIP_UI_DEBUG] Loading state set to true');

      // Get the actual salon ID
      print('🔥 [VIP_UI_DEBUG] Getting salon ID...');
      final salonId = await _getSalonId();
      print(
          '🔥 [VIP_UI_DEBUG] Salon ID result: $salonId (type: ${salonId.runtimeType})');

      if (salonId == null) {
        print('🔥 [VIP_UI_DEBUG] ERROR: Salon ID is null! Cannot proceed.');
        throw Exception('Unable to get salon ID. Please try again.');
      }

      print('🔥 [VIP_UI_DEBUG] Creating StaffRequest object with:');
      print('🔥 [VIP_UI_DEBUG]   name: "${_nameController.text.trim()}"');
      print('🔥 [VIP_UI_DEBUG]   email: "${_emailController.text.trim()}"');
      print('🔥 [VIP_UI_DEBUG]   mobile: "${_mobileController.text.trim()}"');
      print('🔥 [VIP_UI_DEBUG]   salonId: "$salonId"');
      print('🔥 [VIP_UI_DEBUG]   expertise: $_selectedExpertise');
      print(
          '🔥 [VIP_UI_DEBUG]   experience: ${int.parse(_experienceController.text.trim())}');
      print(
          '🔥 [VIP_UI_DEBUG]   salary: ${double.parse(_salaryController.text.trim())}');
      print('🔥 [VIP_UI_DEBUG]   profilePhoto: $_selectedProfilePhotoPath');
      print('🔥 [VIP_UI_DEBUG]   isActive: $_isAvailable');

      // Format join date as YYYY-MM-DD
      final joinDateStr =
          '${_selectedJoinDate.year}-${_selectedJoinDate.month.toString().padLeft(2, '0')}-${_selectedJoinDate.day.toString().padLeft(2, '0')}';

      // Format working hours
      final workingHours = {
        'start':
            '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}',
        'end':
            '${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}',
      };

      final request = StaffRequest(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        mobile: _mobileController.text.trim(),
        salonId: salonId,
        expertise: _selectedExpertise,
        experience: int.parse(_experienceController.text.trim()),
        salary: double.parse(_salaryController.text.trim()),
        profilePhotoPath: _selectedProfilePhotoPath, // Enable photo upload
        isActive: _isActive,
        joinDate: joinDateStr,
        totalServices: int.parse(_totalServicesController.text.trim()),
        commissionPercentage: double.parse(_commissionController.text.trim()),
        workingHours: workingHours,
      );

      print('🔥 [VIP_UI_DEBUG] StaffRequest object created successfully!');
      print(
          '🔥 [VIP_UI_DEBUG] Calling createStaffMember API through provider...');
      final success =
          await ref.read(staffProvider.notifier).createStaffMember(request);
      print(
          '🔥 [VIP_UI_DEBUG] createStaffMember returned: $success (type: ${success.runtimeType})');

      if (mounted) {
        if (success) {
          print('🎯 AddStaffScreen: ✅ Staff creation successful!');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('🎉 Staff member added successfully!'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
          print('🎯 AddStaffScreen: 🔙 Navigating back to staff list...');
          Navigator.of(context).pop(true); // Return true to indicate success
        } else {
          print('🎯 AddStaffScreen: ❌ Staff creation failed!');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Failed to add staff member. Please try again.'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e, stackTrace) {
      print('🎯 AddStaffScreen: ❌ UNEXPECTED ERROR: $e');
      print('🎯 AddStaffScreen: ❌ StackTrace: $stackTrace');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Unexpected error: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      print('🎯 AddStaffScreen: 🏁 Form submission completed');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          '👥 Add Staff Member',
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
            // Staff Name
            _buildTextField(
              controller: _nameController,
              label: 'Staff Name',
              hint: 'Enter full name',
              icon: Icons.person,
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Please enter staff name';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Email
            _buildTextField(
              controller: _emailController,
              label: 'Email',
              hint: 'staff@example.com',
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Please enter email';
                }
                if (!value!.contains('@')) {
                  return 'Please enter valid email';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Mobile
            _buildTextField(
              controller: _mobileController,
              label: 'Mobile Number',
              hint: '9876543210',
              icon: Icons.phone,
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Please enter mobile number';
                }
                if (value!.length != 10) {
                  return 'Please enter valid 10-digit mobile number';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Experience
            _buildTextField(
              controller: _experienceController,
              label: 'Experience (years)',
              hint: '2',
              icon: Icons.work,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Please enter experience';
                }
                if (int.tryParse(value!) == null) {
                  return 'Please enter valid experience in years';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Salary
            _buildTextField(
              controller: _salaryController,
              label: 'Monthly Salary (₹)',
              hint: '25000',
              icon: Icons.currency_rupee,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Please enter monthly salary';
                }
                if (double.tryParse(value!) == null) {
                  return 'Please enter valid salary amount';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Join Date
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: ListTile(
                leading:
                    const Icon(Icons.calendar_today, color: Color(0xFFE53935)),
                title: const Text('Join Date'),
                subtitle: Text(
                  '${_selectedJoinDate.day}/${_selectedJoinDate.month}/${_selectedJoinDate.year}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedJoinDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() {
                      _selectedJoinDate = date;
                    });
                  }
                },
              ),
            ),

            const SizedBox(height: 16),

            // Total Services
            _buildTextField(
              controller: _totalServicesController,
              label: 'Total Services Completed',
              hint: '10',
              icon: Icons.check_circle,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Please enter total services';
                }
                if (int.tryParse(value!) == null) {
                  return 'Please enter valid number';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Commission Rate
            _buildTextField(
              controller: _commissionController,
              label: 'Commission Rate (%)',
              hint: '60',
              icon: Icons.percent,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return 'Please enter commission rate';
                }
                final commission = double.tryParse(value!);
                if (commission == null) {
                  return 'Please enter valid percentage';
                }
                if (commission < 0 || commission > 100) {
                  return 'Commission must be between 0-100%';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Working Hours
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.access_time, color: Color(0xFFE53935)),
                      SizedBox(width: 8),
                      Text(
                        'Working Hours',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: _startTime,
                            );
                            if (time != null) {
                              setState(() {
                                _startTime = time;
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Start Time',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _startTime.format(context),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: _endTime,
                            );
                            if (time != null) {
                              setState(() {
                                _endTime = time;
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'End Time',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _endTime.format(context),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Profile Photo Section
            Container(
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
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.camera_alt, color: Color(0xFFE53935)),
                      SizedBox(width: 8),
                      Text(
                        'Profile Photo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      // Photo Preview
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: _selectedProfilePhotoPath != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  File(_selectedProfilePhotoPath!),
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Icon(
                                Icons.person,
                                size: 40,
                                color: Colors.grey,
                              ),
                      ),
                      const SizedBox(width: 16),
                      // Photo Actions
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _pickProfilePhoto,
                              icon: const Icon(Icons.add_a_photo),
                              label: Text(
                                _selectedProfilePhotoPath != null
                                    ? 'Change Photo'
                                    : 'Add Photo',
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFE53935),
                                side:
                                    const BorderSide(color: Color(0xFFE53935)),
                              ),
                            ),
                            if (_selectedProfilePhotoPath != null) ...[
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedProfilePhotoPath = null;
                                  });
                                },
                                child: const Text(
                                  'Remove Photo',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Expertise Selection
            Container(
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
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.star, color: Color(0xFFE53935)),
                      SizedBox(width: 8),
                      Text(
                        'Expertise Areas',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _expertiseOptions.map((expertise) {
                      final isSelected = _selectedExpertise.contains(expertise);
                      return FilterChip(
                        label: Text(expertise),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedExpertise.add(expertise);
                            } else {
                              _selectedExpertise.remove(expertise);
                            }
                          });
                        },
                        selectedColor: const Color(0xFFE53935).withOpacity(0.2),
                        checkmarkColor: const Color(0xFFE53935),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Status Toggles
            Container(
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
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Active Staff Member'),
                    subtitle: const Text('Can work and take bookings'),
                    value: _isActive,
                    activeColor: const Color(0xFFE53935),
                    onChanged: (value) => setState(() => _isActive = value),
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: const Text('Available Now'),
                    subtitle: const Text('Ready to take new appointments'),
                    value: _isAvailable,
                    activeColor: const Color(0xFFE53935),
                    onChanged: (value) => setState(() => _isAvailable = value),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveStaff,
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
                        '💾 Save Staff Member',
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
}
