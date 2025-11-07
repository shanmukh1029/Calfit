import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:calfit/widgets/static_background.dart';
import 'package:calfit/core/app_colors.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/services/food_entry_service.dart';
import 'package:calfit/features/log/home_controller.dart';

class AddFoodScreen extends ConsumerStatefulWidget {
  final String? selectedDate;
  final MealType? selectedMealType;

  const AddFoodScreen({
    super.key,
    this.selectedDate,
    this.selectedMealType,
  });

  @override
  ConsumerState<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends ConsumerState<AddFoodScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _qtyController = TextEditingController(text: '1');
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  final _notesController = TextEditingController();

  late String _selectedDate;
  MealType _selectedMealType = MealType.breakfast;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Always use today's date - ignore any passed selectedDate
    _selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _selectedMealType = widget.selectedMealType ?? MealType.breakfast;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _qtyController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Food'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.getTextPrimary(context),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            print('🔙 Back button pressed');
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go('/');
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _handleSave,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.accent,
                    ),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
        ],
      ),
      body: StaticBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date and Meal Type Selection
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: AppColors.getCardShadow(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'When did you eat this?',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withOpacity(0.1),
                                  border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.today, color: AppColors.accent, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Today - ${DateFormat('MMM dd, yyyy').format(DateTime.now())}',
                                      style: TextStyle(
                                        color: AppColors.getTextPrimary(context),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<MealType>(
                                value: _selectedMealType,
                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(color: AppColors.accent),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(color: AppColors.accent),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                ),
                                dropdownColor: AppColors.getSurface(context),
                                style: TextStyle(color: AppColors.getTextPrimary(context)),
                                items: MealType.values.map((meal) {
                                  return DropdownMenuItem(
                                    value: meal,
                                    child: Text(
                                      meal.name.toUpperCase(),
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      _selectedMealType = value;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Food Information
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: AppColors.getCardShadow(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Food Information',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Food Name (Required)
                        TextFormField(
                          controller: _nameController,
                          style: TextStyle(color: AppColors.getTextPrimary(context)),
                          decoration: InputDecoration(
                            labelText: 'Food Name *',
                            labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                            hintText: 'e.g., Chicken Breast, Apple, Rice',
                            hintStyle: TextStyle(color: AppColors.getTextSecondary(context).withOpacity(0.7)),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            prefixIcon: const Icon(Icons.restaurant, color: AppColors.accent),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter the food name';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Brand (Optional)
                        TextFormField(
                          controller: _brandController,
                          style: TextStyle(color: AppColors.getTextPrimary(context)),
                          decoration: InputDecoration(
                            labelText: 'Brand (Optional)',
                            labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                            hintText: 'e.g., McDonald\'s, Coca-Cola',
                            hintStyle: TextStyle(color: AppColors.getTextSecondary(context).withOpacity(0.7)),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            prefixIcon: const Icon(Icons.business, color: AppColors.accent),
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Quantity and Calories Row
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _qtyController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: AppColors.getTextPrimary(context)),
                                decoration: InputDecoration(
                                  labelText: 'Quantity *',
                                  labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                                  hintText: '1',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                  prefixIcon: const Icon(Icons.numbers, color: AppColors.accent),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  final qty = double.tryParse(value);
                                  if (qty == null || qty <= 0) {
                                    return 'Invalid quantity';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _caloriesController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: AppColors.getTextPrimary(context)),
                                decoration: InputDecoration(
                                  labelText: 'Calories *',
                                  labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                                  hintText: '250',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                  prefixIcon: const Icon(Icons.local_fire_department, color: AppColors.accent),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  final calories = double.tryParse(value);
                                  if (calories == null || calories < 0) {
                                    return 'Invalid calories';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Macronutrients (Optional)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: AppColors.getCardShadow(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Macronutrients (Optional)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _proteinController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: AppColors.getTextPrimary(context)),
                                decoration: InputDecoration(
                                  labelText: 'Protein (g)',
                                  labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _carbsController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: AppColors.getTextPrimary(context)),
                                decoration: InputDecoration(
                                  labelText: 'Carbs (g)',
                                  labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _fatController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: AppColors.getTextPrimary(context)),
                                decoration: InputDecoration(
                                  labelText: 'Fat (g)',
                                  labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Notes (Optional)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: AppColors.getCardShadow(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notes (Optional)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        TextFormField(
                          controller: _notesController,
                          maxLines: 3,
                          style: TextStyle(color: AppColors.getTextPrimary(context)),
                          decoration: InputDecoration(
                            labelText: 'Additional Notes',
                            labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                            hintText: 'Any additional information about this food...',
                            hintStyle: TextStyle(color: AppColors.getTextSecondary(context).withOpacity(0.7)),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            alignLabelWithHint: true,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      onPressed: _isLoading ? null : _handleSave,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.black)
                          : const Text(
                              'Add Food Entry',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }



  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final foodEntryService = ref.read(foodEntryServiceProvider);

      final entry = await foodEntryService.createFoodEntry(
        date: _selectedDate,
        name: _nameController.text.trim(),
        qty: double.parse(_qtyController.text),
        caloriesTotal: double.parse(_caloriesController.text),
        mealType: _selectedMealType,
        brand: _brandController.text.trim().isEmpty ? null : _brandController.text.trim(),
        proteinG: _proteinController.text.trim().isEmpty ? null : double.tryParse(_proteinController.text),
        carbsG: _carbsController.text.trim().isEmpty ? null : double.tryParse(_carbsController.text),
        fatG: _fatController.text.trim().isEmpty ? null : double.tryParse(_fatController.text),
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        source: RecognitionSource.manual,
      );

      if (entry != null && mounted) {
        // Refresh the home screen data
        ref.read(homeControllerProvider.notifier).refresh();
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${entry.name} added successfully!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );

        // Navigate back to home
        context.pop();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to add food entry. Please try again.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}