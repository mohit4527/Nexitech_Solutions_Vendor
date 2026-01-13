import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'staff_api.dart';
import '../../core/api_client.dart';
import '../auth/auth_providers.dart';

/// Edit existing staff member screen for vendor
class EditStaffScreen extends ConsumerStatefulWidget {
  final String staffId;

  const EditStaffScreen({
    super.key,
    required this.staffId,
  });

  @override
  ConsumerState<EditStaffScreen> createState() => _EditStaffScreenState();
}

class _EditStaffScreenState extends ConsumerState<EditStaffScreen> {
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
  bool _isLoading = false;
  StaffMember? _staff;

  @override
  void initState() {
    super.initState();
    _loadStaffData();
  }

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

  /// Load existing staff data to populate form
  void _loadStaffData() {
    print('📝 [EDIT_STAFF] Loading staff data for ID: ${widget.staffId}');

    // Get staff from provider state
    final staffState = ref.read(staffProvider);
    staffState.whenData((staffList) {
      final staff = staffList.firstWhere(
        (s) => s.id == widget.staffId,
        orElse: () => throw Exception('Staff not found'),
      );

      print('📝 [EDIT_STAFF] Found staff: ${staff.name}');

      setState(() {
        _staff = staff;
        _nameController.text = staff.name;
        _emailController.text = staff.email;
        _mobileController.text = staff.mobile;
        _experienceController.text = staff.experience.toString();
        _salaryController.text = staff.salary.toString();
        _isActive = staff.isActive;

        // Handle expertise/specialties
        _selectedExpertise.clear();
        _selectedExpertise.addAll(staff.expertise);

        // Initialize new fields with default values (since API doesn't return them yet)
        // TODO: Update when API response includes these fields
        _totalServicesController.text = '0'; // Default to 0 services
        _commissionController.text = '50.0'; // Default to 50% commission

        // Keep current join date or set default
        _selectedJoinDate = DateTime.now();

        // Keep current working hours or set defaults
        _startTime = const TimeOfDay(hour: 9, minute: 0);
        _endTime = const TimeOfDay(hour: 18, minute: 0);
      });

      print('📝 [EDIT_STAFF] Form populated successfully');
    });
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
        final salons = responseData['salons'] as List<dynamic>?;

        if (salons != null && salons.isNotEmpty) {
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
              ownedSalonId = salon['_id'] as String?;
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
                '🏢 [SALON_API] ❌ No owned salons found, creating new salon...');
          }
        } else {
          print('🏢 [SALON_API] No salons found, creating new salon...');

          // Create a new salon for this user
          final createResponse = await apiClient.post('/salons', data: {
            'name': 'My Salon',
            'address': 'Default Address',
            'phone': currentUser?.phoneNumber ?? '0000000000',
            'email': currentUser?.email ?? 'salon@example.com',
          });

          if (createResponse.statusCode == 201) {
            final newSalon = createResponse.data as Map<String, dynamic>;
            final newSalonId = newSalon['_id'] as String;
            print('🏢 [SALON_API] Created new salon with ID: $newSalonId');
            return newSalonId;
          }
        }
      }

      print('❌ [SALON_API] Failed to get or create salon');
      return null;
    } catch (e) {
      print('❌ [SALON_API] Error getting salon ID: $e');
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

  /// Update staff member with VIP debugging
  void _updateStaff() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedExpertise.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one expertise')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG] =================== UPDATE UI START ===================');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG] Updating staff member: ${widget.staffId}');
      print('🔥 [VIP_UPDATE_UI_DEBUG] Form data:');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG]   name: "${_nameController.text.trim()}"');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG]   email: "${_emailController.text.trim()}"');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG]   mobile: "${_mobileController.text.trim()}"');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG]   experience: ${_experienceController.text.trim()}');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG]   salary: ${_salaryController.text.trim()}');
      print('🔥 [VIP_UPDATE_UI_DEBUG]   expertise: $_selectedExpertise');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG]   profilePhoto: $_selectedProfilePhotoPath');
      print('🔥 [VIP_UPDATE_UI_DEBUG]   isActive: $_isActive');

      final salonId = await _getSalonId();
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG] Salon ID result: $salonId (type: ${salonId.runtimeType})');

      if (salonId == null) {
        print(
            '🔥 [VIP_UPDATE_UI_DEBUG] ERROR: Salon ID is null! Cannot proceed.');
        throw Exception('Unable to get salon ID. Please try again.');
      }

      print('🔥 [VIP_UPDATE_UI_DEBUG] Creating StaffRequest object with:');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG]   name: "${_nameController.text.trim()}"');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG]   email: "${_emailController.text.trim()}"');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG]   mobile: "${_mobileController.text.trim()}"');
      print('🔥 [VIP_UPDATE_UI_DEBUG]   salonId: "$salonId"');
      print('🔥 [VIP_UPDATE_UI_DEBUG]   expertise: $_selectedExpertise');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG]   experience: ${int.parse(_experienceController.text.trim())}');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG]   salary: ${double.parse(_salaryController.text.trim())}');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG]   profilePhoto: $_selectedProfilePhotoPath');
      print('🔥 [VIP_UPDATE_UI_DEBUG]   isActive: $_isActive');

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

      print(
          '🔥 [VIP_UPDATE_UI_DEBUG] StaffRequest object created successfully!');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG] Calling updateStaffMember API through provider...');

      final success = await ref
          .read(staffProvider.notifier)
          .updateStaffMember(widget.staffId, request);

      print(
          '🔥 [VIP_UPDATE_UI_DEBUG] updateStaffMember returned: $success (type: ${success.runtimeType})');

      if (mounted) {
        if (success) {
          print('🎯 EditStaffScreen: ✅ Staff update successful!');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Staff member updated successfully!'),
              backgroundColor: Colors.red,
            ),
          );

          print('🔥 [VIP_UPDATE_UI_DEBUG] Navigating back to staff list...');
          context.pop(); // Go back to staff list
        } else {
          print('🎯 EditStaffScreen: ❌ Staff update failed');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('❌ Failed to update staff member. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }

      print(
          '🔥 [VIP_UPDATE_UI_DEBUG] =================== UPDATE UI END ===================');
    } catch (e, stackTrace) {
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG] =================== UPDATE UI ERROR ===================');
      print('🔥 [VIP_UPDATE_UI_DEBUG] ❌ ERROR: $e');
      print('🔥 [VIP_UPDATE_UI_DEBUG] ❌ StackTrace: $stackTrace');
      print(
          '🔥 [VIP_UPDATE_UI_DEBUG] =================== UPDATE UI ERROR END ===================');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Edit Staff Member'),
        backgroundColor: const Color(0xFFE53935),
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: _staff == null
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFFE53935)),
                  SizedBox(height: 16),
                  Text('Loading staff data...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE53935), Color(0xFFD32F2F)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFE53935).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.edit,
                            size: 40,
                            color: Colors.white,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Update Staff Details',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Modify the information below',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Staff Form
                    _buildTextField(
                      controller: _nameController,
                      label: 'Full Name',
                      icon: Icons.person,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Name is required';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    _buildTextField(
                      controller: _emailController,
                      label: 'Email Address',
                      icon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Email is required';
                        }
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                            .hasMatch(value)) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    _buildTextField(
                      controller: _mobileController,
                      label: 'Phone Number',
                      icon: Icons.phone,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Phone number is required';
                        }
                        if (value.trim().length < 10) {
                          return 'Enter a valid phone number';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    _buildTextField(
                      controller: _experienceController,
                      label: 'Experience (Years)',
                      icon: Icons.work,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Experience is required';
                        }
                        final exp = int.tryParse(value);
                        if (exp == null || exp < 0) {
                          return 'Enter valid experience in years';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Salary Field
                    _buildTextField(
                      controller: _salaryController,
                      label: 'Monthly Salary (₹)',
                      icon: Icons.currency_rupee,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Salary is required';
                        }
                        final salary = double.tryParse(value);
                        if (salary == null || salary < 0) {
                          return 'Enter valid salary amount';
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
                        leading: const Icon(Icons.calendar_today,
                            color: Color(0xFFE53935)),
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
                      icon: Icons.assignment,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter total services';
                        }
                        if (int.tryParse(value) == null) {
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
                      icon: Icons.percent,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter commission rate';
                        }
                        final commission = double.tryParse(value);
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
                                      border:
                                          Border.all(color: Colors.grey[300]!),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                      border:
                                          Border.all(color: Colors.grey[300]!),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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

                    const SizedBox(height: 20),

                    // Profile Photo Section
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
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
                                    : (_staff?.profilePhotoUrl != null
                                        ? ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            child: Image.network(
                                              _staff!.profilePhotoUrl!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error,
                                                      stackTrace) =>
                                                  const Icon(Icons.person,
                                                      size: 40,
                                                      color: Colors.grey),
                                            ),
                                          )
                                        : const Icon(Icons.person,
                                            size: 40, color: Colors.grey)),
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
                                        _selectedProfilePhotoPath != null ||
                                                _staff?.profilePhotoUrl != null
                                            ? 'Change Photo'
                                            : 'Add Photo',
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor:
                                            const Color(0xFFE53935),
                                        side: const BorderSide(
                                            color: Color(0xFFE53935)),
                                      ),
                                    ),
                                    if (_selectedProfilePhotoPath != null ||
                                        _staff?.profilePhotoUrl != null) ...[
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

                    const SizedBox(height: 20),

                    // Expertise Selection
                    Text(
                      'Expertise (Select multiple)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey[50],
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _expertiseOptions.map((expertise) {
                          final isSelected =
                              _selectedExpertise.contains(expertise);
                          return FilterChip(
                            label: Text(
                              expertise,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.grey[700],
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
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
                            selectedColor: const Color(0xFFE53935),
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: isSelected
                                  ? const Color(0xFFE53935)
                                  : Colors.grey[300]!,
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Available Toggle
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey[50],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.accessibility,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Available for bookings',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                          Switch(
                            value: _isActive,
                            onChanged: (value) =>
                                setState(() => _isActive = value),
                            activeColor: const Color(0xFFE53935),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Update Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _updateStaff,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE53935),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                        shadowColor: const Color(0xFFE53935).withOpacity(0.3),
                      ),
                      child: _isLoading
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text('Updating Staff...'),
                              ],
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.update),
                                SizedBox(width: 8),
                                Text(
                                  'Update Staff Member',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFE53935)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE53935)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE53935), width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}
