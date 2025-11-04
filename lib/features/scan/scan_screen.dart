import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:ui';
import 'package:calfit/core/date.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/data/repo/food_repo.dart';
import 'package:calfit/data/repo/log_repo.dart';
import 'package:calfit/services/auth_service.dart';
import 'package:calfit/widgets/glass_nav_bar.dart';
import 'package:calfit/widgets/static_background.dart';
import 'package:calfit/features/log/home_controller.dart';

class ScanAndAddScreen extends ConsumerStatefulWidget {
  const ScanAndAddScreen({super.key});

  @override
  ConsumerState<ScanAndAddScreen> createState() => _ScanAndAddScreenState();
}

class _ScanAndAddScreenState extends ConsumerState<ScanAndAddScreen> {
  bool _handled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StaticBackground(
        child: Stack(
          children: [
            MobileScanner(
        onDetect: (capture) async {
          if (_handled) return;
          final barcode = capture.barcodes.first.rawValue;
          if (barcode == null) return;
          _handled = true;
          
          // Show loading indicator
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Looking up barcode: $barcode'),
                duration: const Duration(seconds: 2),
              ),
            );
          }
          
          final foodRepo = ref.read(foodRepositoryProvider);
          final product = await foodRepo.getProduct(barcode);
          if (!mounted) return;
          if (product == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Product not found for barcode: $barcode'),
                duration: const Duration(seconds: 3),
              ),
            );
            // Reset _handled so user can try again
            _handled = false;
            return;
          }
          final qty = await _askQty(context, product);
          if (qty == null) {
            return; // User cancelled, stay on scan screen
          }
          final authService = ref.read(authServiceProvider);
          final userId = await authService.getCurrentUserId() ?? 'demo_user';
          if (userId.isEmpty) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please log in first')),
            );
            context.go('/');
            return;
          }
          final entry = DailyEntry(
            userId: userId,
            date: todayIso(),
            timestamp: DateTime.now().millisecondsSinceEpoch,
            foodBarcode: product.barcode,
            name: product.name,
            brand: product.brand,
            qty: qty,
            grams: null,
            caloriesTotal: (product.caloriesPerServing ?? 0) * (qty / 1.0),
            mealType: MealType.lunch,
            notes: null,
            photoPath: null,
          );
          await ref.read(logRepositoryProvider).addEntry(entry);
          // Refresh home screen data
          ref.invalidate(homeControllerProvider);
          if (!mounted) return;
          context.go('/');
        },
            ),
            // Glass overlay header
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top + 20,
                      left: 20,
                      right: 20,
                      bottom: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.white.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: IconButton(
                            onPressed: () => context.go('/'),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Scan Barcode',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Glass overlay instructions
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      border: Border(
                        top: BorderSide(
                          color: Colors.white.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Text(
                      'Point your camera at a barcode to scan',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.8),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const GlassNavBar(currentIndex: 1),
    );
  }

  Future<double?> _askQty(BuildContext context, FoodProduct product) async {
    final controller = TextEditingController(text: '1');
    return showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.name),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Servings'),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context)
                .pop(double.tryParse(controller.text) ?? 1.0),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
