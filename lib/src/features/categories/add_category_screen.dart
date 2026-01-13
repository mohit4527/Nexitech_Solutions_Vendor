import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'category_api.dart';

/// Add new category screen
class AddCategoryScreen extends ConsumerStatefulWidget {
  const AddCategoryScreen({super.key});

  @override
  ConsumerState<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends ConsumerState<AddCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<String> _subcategories = [];
  final _subcategoryController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _subcategoryController.dispose();
    super.dispose();
  }

  Future<void> _saveCategory() async {
    print('🎯 [ADD_CATEGORY] 🚀 Starting category save process...');

    if (!_formKey.currentState!.validate()) {
      print('🎯 [ADD_CATEGORY] ❌ Form validation failed');
      return;
    }

    if (_subcategories.isEmpty) {
      print('🎯 [ADD_CATEGORY] ❌ No subcategories added');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Please add at least one subcategory'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    print('🎯 [ADD_CATEGORY] 🔄 Setting loading state to true');

    try {
      print('🎯 [ADD_CATEGORY] 📝 Form Data:');
      print('🎯 [ADD_CATEGORY]   📛 Name: "${_nameController.text.trim()}"');
      print(
          '🎯 [ADD_CATEGORY]   📄 Description: "${_descriptionController.text.trim()}"');
      print(
          '🎯 [ADD_CATEGORY]   🏷️ Subcategories (${_subcategories.length}): $_subcategories');

      final request = CategoryRequest(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        subcategories: _subcategories,
      );

      print('🎯 [ADD_CATEGORY] 📦 CategoryRequest created successfully');
      print('🎯 [ADD_CATEGORY] 🌐 Making API call via CategoriesProvider...');

      final result =
          await ref.read(categoriesProvider.notifier).createCategory(request);

      print('🎯 [ADD_CATEGORY] 📡 API call completed');
      print('🎯 [ADD_CATEGORY] ✅ Success status: ${result.isSuccess}');

      if (mounted) {
        if (result.isSuccess) {
          print('🎯 [ADD_CATEGORY] 🎉 SUCCESS! Category created successfully');
          print('🎯 [ADD_CATEGORY] 📱 Showing success snackbar');
          print('🎯 [ADD_CATEGORY] 🔙 Navigating back to previous screen');

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('🎉 Category created successfully!'),
              backgroundColor: Colors.red,
            ),
          );

          // Navigate to categories screen to show the newly created category
          context.go('/categories');
        } else {
          print('🎯 [ADD_CATEGORY] ❌ FAILURE! Category creation failed');
          print('🎯 [ADD_CATEGORY] 📱 Showing failure snackbar');

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Failed to create category'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('🎯 [ADD_CATEGORY] 🚨 EXCEPTION CAUGHT!');
      print('🎯 [ADD_CATEGORY] ❌ Exception Type: ${e.runtimeType}');
      print('🎯 [ADD_CATEGORY] ❌ Exception Message: $e');
      print('🎯 [ADD_CATEGORY] 📱 Showing error snackbar');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      print('🎯 [ADD_CATEGORY] 🔄 Resetting loading state');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _addSubcategory() {
    final text = _subcategoryController.text.trim();
    if (text.isNotEmpty && !_subcategories.contains(text)) {
      setState(() {
        _subcategories.add(text);
        _subcategoryController.clear();
      });
    }
  }

  void _removeSubcategory(String subcategory) {
    setState(() {
      _subcategories.remove(subcategory);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (bool didPop) {
        if (didPop) {
          print(
              '🔙 [ADD_CATEGORY] Back button pressed, navigating to categories');
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/categories');
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Add Category'),
          backgroundColor: const Color(0xFFE53935),
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              print('🔙 [ADD_CATEGORY] AppBar back button pressed');
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/categories');
              }
            },
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Name field
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Category Name *',
                  hintText: 'e.g., Beauty Services',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter category name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description field
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description *',
                  hintText: 'Professional beauty services',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Subcategories section
              const Text(
                'Subcategories *',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Add subcategory field
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _subcategoryController,
                      decoration: const InputDecoration(
                        hintText: 'e.g., Facial, Makeup',
                        border: OutlineInputBorder(),
                      ),
                      onFieldSubmitted: (_) => _addSubcategory(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _addSubcategory,
                    icon: const Icon(Icons.add),
                    label: const Text('Add'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE53935),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Subcategories list
              if (_subcategories.isNotEmpty) ...[
                const Text(
                  'Added Subcategories:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _subcategories.map((subcategory) {
                    return Chip(
                      label: Text(subcategory),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () => _removeSubcategory(subcategory),
                      backgroundColor: const Color(0xFFE53935).withOpacity(0.1),
                      labelStyle: TextStyle(
                        color: const Color(0xFFE53935),
                      ),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 32),

              // Save button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveCategory,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE53935),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Create Category',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),

              const SizedBox(height: 16),

              // View Categories button
              OutlinedButton.icon(
                onPressed: () => context.push('/categories'),
                icon: const Icon(Icons.category_outlined,
                    color: Color(0xFFE53935)),
                label: const Text(
                  'View All Categories',
                  style: TextStyle(
                    color: Color(0xFFE53935),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Color(0xFFE53935), width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
