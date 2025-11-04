import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:ui';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/services/photo_service.dart';
import 'package:calfit/services/auth_service.dart';
import 'package:calfit/core/date.dart';
import 'package:calfit/core/app_colors.dart';
import 'package:calfit/data/repo/log_repo.dart';
import 'package:calfit/widgets/glass_nav_bar.dart';
import 'package:calfit/widgets/static_background.dart';
import 'package:calfit/features/log/home_controller.dart';
import 'package:calfit/features/search/search_controller.dart';

class SearchFoodScreen extends ConsumerStatefulWidget {
  const SearchFoodScreen({super.key});

  @override
  ConsumerState<SearchFoodScreen> createState() => _SearchFoodScreenState();
}

class _SearchFoodScreenState extends ConsumerState<SearchFoodScreen>
    with TickerProviderStateMixin {
  final _controller = TextEditingController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchControllerProvider);

    return Scaffold(
      body: StaticBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.getBorder(context),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: IconButton(
                        onPressed: () => context.go('/'),
                        icon: Icon(
                          Icons.arrow_back,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Search Food',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: TextField(
                        controller: _controller,
                        style: TextStyle(color: AppColors.getTextPrimary(context)),
                        decoration: InputDecoration(
                          hintText: 'Search by name...',
                          hintStyle: TextStyle(
                            color: AppColors.getTextSecondary(context),
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppColors.getTextSecondary(context),
                          ),
                          suffixIcon: IconButton(
                            onPressed: _doSearch,
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF00C896),
                                    Color(0xFF10B981),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                        onSubmitted: (v) => _doSearch(),
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              if (state.isLoading)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF00C896),
                    ),
                  ),
                ),
              
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: state.when(
                    loading: () => const SizedBox(),
                    error: (e, _) => Center(
                      child: Container(
                        margin: const EdgeInsets.all(20),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          'Error: $e',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
                    data: (data) => ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: data.results.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: _buildCustomAddCard(),
                          );
                        }
                        final item = data.results[index - 1];
                        if (item is FoodProduct) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: _buildProductCard(item),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomAddCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF00C896).withOpacity(0.8),
                const Color(0xFF10B981).withOpacity(0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00C896).withOpacity(0.3),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: InkWell(
            onTap: () => _addCustomDialog(context),
            borderRadius: BorderRadius.circular(20),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Add Custom Item',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Create your own food entry',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white.withOpacity(0.7),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(FoodProduct product) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.getCardBackground(context).withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.getBorder(context),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _addProductDialog(context, product),
        borderRadius: BorderRadius.circular(20),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF10B981),
                    Color(0xFF059669),
                  ],
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.restaurant,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.getTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.brand ?? 'Generic',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                  if (product.caloriesPerServing != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${product.caloriesPerServing!.toStringAsFixed(0)} kcal per serving',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.getTextMuted(context),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: AppColors.getTextSecondary(context),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _doSearch() {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    ref.read(searchControllerProvider.notifier).search(q);
  }

  Future<void> _addCustomDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final calCtrl = TextEditingController();
    MealType meal = MealType.lunch;
    String? photoPath;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Add Custom Item',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Food Name',
                    labelStyle: TextStyle(color: Color(0xFF00D4FF)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: calCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Calories',
                    labelStyle: TextStyle(color: Color(0xFF00D4FF)),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<MealType>(
                  initialValue: meal,
                  dropdownColor: const Color(0xFF2A2A2A),
                  items: MealType.values
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(
                              e.name.toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => meal = v ?? meal),
                  decoration: const InputDecoration(
                    labelText: 'Meal Type',
                    labelStyle: TextStyle(color: Color(0xFF00D4FF)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: () async {
                          final path = await ref.read(photoServiceProvider).pickAndCompress();
                          setState(() => photoPath = path);
                        },
                        child: const Text('Attach Photo'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        photoPath == null ? 'No photo' : 'Photo attached',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          final name = nameCtrl.text.trim();
                          final cal = double.tryParse(calCtrl.text) ?? 0;
                          
                          // Validate input
                          if (name.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter a food name'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          
                          if (cal <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter valid calories (greater than 0)'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          
                          try {
                            await ref
                                .read(searchControllerProvider.notifier)
                                .addCustom(name: name, calories: cal, mealType: meal, photoPath: photoPath);
                            if (context.mounted) {
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('$name added successfully!'),
                                  backgroundColor: const Color(0xFF10B981),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error: ${e.toString()}'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                        child: const Text('Add'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Future<void> _addProductDialog(BuildContext context, FoodProduct p) async {
    final qtyCtrl = TextEditingController(text: '1');
    MealType meal = MealType.lunch;
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  p.name,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Brand: ${p.brand ?? 'Generic'}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Servings',
                    labelStyle: TextStyle(color: Color(0xFF00D4FF)),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<MealType>(
                  initialValue: meal,
                  dropdownColor: const Color(0xFF2A2A2A),
                  items: MealType.values
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(
                              e.name.toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => meal = v ?? meal),
                  decoration: const InputDecoration(
                    labelText: 'Meal Type',
                    labelStyle: TextStyle(color: Color(0xFF00D4FF)),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          final qty = double.tryParse(qtyCtrl.text) ?? 1;
                          final authService = ref.read(authServiceProvider);
                          final userId = await authService.getCurrentUserId() ?? 'demo_user';
                          if (userId.isEmpty) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please log in first')),
                              );
                            }
                            return;
                          }
                          final entry = DailyEntry(
                            userId: userId,
                            date: todayIso(),
                            timestamp: DateTime.now().millisecondsSinceEpoch,
                            foodBarcode: p.barcode,
                            name: p.name,
                            brand: p.brand,
                            qty: qty,
                            grams: null,
                            caloriesTotal: (p.caloriesPerServing ?? 0) * qty,
                            mealType: meal,
                            notes: null,
                            photoPath: null,
                          );
                          await ref.read(logRepositoryProvider).addEntry(entry);
                          // Refresh home screen data
                          ref.invalidate(homeControllerProvider);
                          if (context.mounted) Navigator.of(context).pop();
                        },
                        child: const Text('Add'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}