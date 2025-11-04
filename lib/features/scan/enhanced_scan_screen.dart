import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:ui';
import 'dart:io';
import 'package:calfit/core/date.dart';
import 'package:calfit/core/app_colors.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/data/repo/food_repo.dart';
import 'package:calfit/data/repo/log_repo.dart';
import 'package:calfit/services/auth_service.dart';
import 'package:calfit/services/food_recognition_service.dart';
import 'package:calfit/services/photo_management_service.dart';
import 'package:calfit/widgets/glass_nav_bar.dart';
import 'package:calfit/widgets/static_background.dart';
import 'package:calfit/features/log/home_controller.dart';

enum CameraMode {
  food('Food', Icons.camera_alt, 'Take a photo of your food'),
  barcode('Barcode', Icons.qr_code_scanner, 'Scan a product barcode'),
  label('Label', Icons.receipt, 'Scan nutrition facts label');

  const CameraMode(this.title, this.icon, this.description);
  final String title;
  final IconData icon;
  final String description;
}

class EnhancedScanScreen extends ConsumerStatefulWidget {
  const EnhancedScanScreen({super.key});

  @override
  ConsumerState<EnhancedScanScreen> createState() => _EnhancedScanScreenState();
}

class _EnhancedScanScreenState extends ConsumerState<EnhancedScanScreen> {
  CameraMode _currentMode = CameraMode.food;
  bool _isProcessing = false;
  bool _handled = false;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StaticBackground(
        child: Stack(
          children: [
            // Camera view or photo capture interface
            if (_currentMode == CameraMode.food)
              _buildFoodCameraInterface()
            else
              _buildBarcodeScannerInterface(),
            
            // Glass overlay header with mode selector
            _buildHeader(),
            
            // Glass overlay instructions
            _buildInstructions(),
            
            // Processing overlay
            if (_isProcessing) _buildProcessingOverlay(),
          ],
        ),
      ),
      bottomNavigationBar: const GlassNavBar(currentIndex: 1),
    );
  }

  Widget _buildFoodCameraInterface() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.accent, width: 3),
                boxShadow: AppColors.cardShadow,
              ),
              child: const Icon(
                Icons.camera_alt,
                size: 80,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: _isProcessing ? null : _captureFood,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take Photo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black87,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: _isProcessing ? null : _pickFromGallery,
              icon: const Icon(Icons.photo_library),
              label: const Text('Choose from Gallery'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarcodeScannerInterface() {
    return MobileScanner(
      onDetect: (capture) async {
        if (_handled || _isProcessing) return;
        final barcode = capture.barcodes.first.rawValue;
        if (barcode == null) return;
        
        setState(() {
          _handled = true;
          _isProcessing = true;
        });
        
        await _processBarcode(barcode);
      },
    );
  }

  Widget _buildHeader() {
    return Positioned(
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
            child: Column(
              children: [
                Row(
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
                        'Smart Scanner',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Mode selector
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    children: CameraMode.values.map((mode) {
                      final isSelected = mode == _currentMode;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => _switchMode(mode),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected 
                                ? AppColors.accent
                                : Colors.white,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  mode.icon,
                                  color: isSelected 
                                    ? Colors.white 
                                    : Colors.black87,
                                  size: 20,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  mode.title,
                                  style: TextStyle(
                                    color: isSelected 
                                      ? Colors.white 
                                      : Colors.black87,
                                    fontSize: 12,
                                    fontWeight: isSelected 
                                      ? FontWeight.bold 
                                      : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Positioned(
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
              _currentMode.description,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.8),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProcessingOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.7),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  color: AppColors.accent,
                ),
                const SizedBox(height: 20),
                Text(
                  _currentMode == CameraMode.food 
                    ? 'Analyzing your food...'
                    : 'Looking up product...',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _switchMode(CameraMode mode) {
    if (_isProcessing) return;
    setState(() {
      _currentMode = mode;
      _handled = false;
    });
  }

  Future<void> _captureFood() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      
      if (image != null) {
        await _processFoodImage(File(image.path));
      }
    } catch (e) {
      _showError('Failed to capture photo: $e');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      
      if (image != null) {
        await _processFoodImage(File(image.path));
      }
    } catch (e) {
      _showError('Failed to pick image: $e');
    }
  }

  Future<void> _processFoodImage(File imageFile) async {
    setState(() => _isProcessing = true);
    
    try {
      print('🔍 Starting food recognition analysis...');
      final foodRecognitionService = ref.read(foodRecognitionServiceProvider);
      final results = await foodRecognitionService.recognizeFood(imageFile);
      
      print('✅ Food recognition completed! Found ${results.length} results');
      for (final result in results) {
        print('🍎 ${result.foodName}: ${result.estimatedCalories.toInt()} cal, '
              'P:${result.estimatedProteinG.toInt()}g, C:${result.estimatedCarbsG.toInt()}g, '
              'F:${result.estimatedFatG.toInt()}g (${(result.confidence * 100).toInt()}% confidence)');
      }
      
      if (!mounted) return;
      
      if (results.isEmpty) {
        _showError('No food detected in the image. Please try again.');
        return;
      }
      
      // Show recognition results to user
      final selectedResult = await _showFoodRecognitionResults(results);
      if (selectedResult != null) {
        print('👤 User selected: ${selectedResult.foodName}');
        await _addFoodEntry(selectedResult, imageFile);
      }
      
    } catch (e) {
      print('❌ Food recognition error: $e');
      _showError('Failed to analyze food: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _processBarcode(String barcode) async {
    try {
      final foodRepo = ref.read(foodRepositoryProvider);
      final product = await foodRepo.getProduct(barcode);
      
      if (!mounted) return;
      
      if (product == null) {
        _showError('Product not found for barcode: $barcode');
        return;
      }
      
      final qty = await _askQty(context, product);
      if (qty == null) return;
      
      await _addBarcodeEntry(product, qty);
      
    } catch (e) {
      _showError('Failed to process barcode: $e');
    } finally {
      setState(() {
        _isProcessing = false;
        _handled = false;
      });
    }
  }

  Future<FoodRecognitionResult?> _showFoodRecognitionResults(
    List<FoodRecognitionResult> results,
  ) async {
    return showDialog<FoodRecognitionResult>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Food Recognition Results'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: results.length,
            itemBuilder: (context, index) {
              final result = results[index];
              return Card(
                child: ListTile(
                  title: Text(result.foodName),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Confidence: ${(result.confidence * 100).toInt()}%',
                        style: TextStyle(
                          color: result.confidence > 0.8 
                            ? Colors.green 
                            : result.confidence > 0.6 
                              ? Colors.orange 
                              : Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '🔥 ${result.estimatedCalories.toInt()} calories',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text('🥩 ${result.estimatedProteinG.toStringAsFixed(1)}g'),
                          const SizedBox(width: 12),
                          Text('🍞 ${result.estimatedCarbsG.toStringAsFixed(1)}g'),
                          const SizedBox(width: 12),
                          Text('🥑 ${result.estimatedFatG.toStringAsFixed(1)}g'),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Serving: ${result.estimatedServingSize} ${result.servingUnit}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () => Navigator.of(context).pop(result),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _showManualFoodSearch();
            },
            child: const Text('Not Found?'),
          ),
        ],
      ),
    );
  }

  Future<void> _addFoodEntry(FoodRecognitionResult result, File imageFile) async {
    try {
      print('💾 Adding food entry: ${result.foodName}');
      final authService = ref.read(authServiceProvider);
      final userId = await authService.getCurrentUserId() ?? 'demo_user';
      
      // Save photo
      final photoService = ref.read(photoManagementServiceProvider);
      final savedPhoto = await photoService.savePhoto(
        userId: userId,
        imageFile: imageFile,
        type: PhotoType.foodRecognition,
      );
      print('📸 Photo saved: ${savedPhoto.filePath}');
      
      // Create daily entry
      final foodRecognitionService = ref.read(foodRecognitionServiceProvider);
      final entry = foodRecognitionService.createDailyEntryFromRecognition(
        result,
        userId,
        _getCurrentMealType(),
        savedPhoto.filePath,
      );
      
      print('📝 Created entry: ${entry.name} - ${entry.caloriesTotal.toInt()} cal, '
            'P:${entry.proteinG?.toInt()}g, C:${entry.carbsG?.toInt()}g, F:${entry.fatG?.toInt()}g');
      
      // Save to database
      await ref.read(logRepositoryProvider).addEntry(entry);
      print('✅ Entry saved to database');
      
      // Refresh home screen
      ref.invalidate(homeControllerProvider);
      print('🔄 Home screen refreshed');
      
      if (!mounted) return;
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added ${result.foodName} to your log!'),
          backgroundColor: Colors.green,
        ),
      );
      
      // Navigate back to home
      context.go('/');
      
    } catch (e) {
      print('❌ Failed to add food entry: $e');
      _showError('Failed to add food entry: $e');
    }
  }

  Future<void> _addBarcodeEntry(FoodProduct product, double qty) async {
    try {
      final authService = ref.read(authServiceProvider);
      final userId = await authService.getCurrentUserId() ?? 'demo_user';
      
      final entry = DailyEntry(
        userId: userId,
        date: todayIso(),
        timestamp: DateTime.now().millisecondsSinceEpoch,
        foodBarcode: product.barcode,
        name: product.name,
        brand: product.brand,
        qty: qty,
        grams: null,
        caloriesTotal: (product.caloriesPerServing ?? 0) * qty,
        mealType: _getCurrentMealType(),
        notes: null,
        photoPath: null,
        source: RecognitionSource.barcode,
      );
      
      await ref.read(logRepositoryProvider).addEntry(entry);
      ref.invalidate(homeControllerProvider);
      
      if (!mounted) return;
      context.go('/');
      
    } catch (e) {
      _showError('Failed to add barcode entry: $e');
    }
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

  MealType _getCurrentMealType() {
    final hour = DateTime.now().hour;
    if (hour < 11) return MealType.breakfast;
    if (hour < 16) return MealType.lunch;
    if (hour < 20) return MealType.dinner;
    return MealType.snack;
  }

  Future<void> _showManualFoodSearch() async {
    final controller = TextEditingController();
    
    final result = await showDialog<FoodRecognitionResult>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Food Manually'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter the food name to search:'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'e.g., noodles, chicken, apple...',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final query = controller.text.trim();
              if (query.isEmpty) return;
              
              Navigator.of(context).pop();
              await _performManualSearch(query);
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  Future<void> _performManualSearch(String query) async {
    setState(() => _isProcessing = true);
    
    try {
      print('🔍 Manual search for: $query');
      final foodRecognitionService = ref.read(foodRecognitionServiceProvider);
      final results = await foodRecognitionService.searchFood(query);
      
      if (!mounted) return;
      
      if (results.isEmpty) {
        _showError('No foods found matching "$query". Try a different search term.');
        return;
      }
      
      print('✅ Manual search found ${results.length} results');
      
      // Show search results
      final selectedResult = await _showFoodRecognitionResults(results);
      if (selectedResult != null) {
        print('👤 User selected from search: ${selectedResult.foodName}');
        // Create a dummy image file for manual entries
        await _addManualFoodEntry(selectedResult);
      }
      
    } catch (e) {
      print('❌ Manual search error: $e');
      _showError('Search failed: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _addManualFoodEntry(FoodRecognitionResult result) async {
    try {
      print('💾 Adding manual food entry: ${result.foodName}');
      final authService = ref.read(authServiceProvider);
      final userId = await authService.getCurrentUserId() ?? 'demo_user';
      
      // Create daily entry without photo for manual entries
      final foodRecognitionService = ref.read(foodRecognitionServiceProvider);
      final entry = foodRecognitionService.createDailyEntryFromRecognition(
        result,
        userId,
        _getCurrentMealType(),
        '', // No photo for manual entries
      );
      
      // Update source to manual
      final manualEntry = DailyEntry(
        id: entry.id,
        userId: entry.userId,
        date: entry.date,
        timestamp: entry.timestamp,
        foodBarcode: entry.foodBarcode,
        name: entry.name,
        brand: entry.brand,
        qty: entry.qty,
        grams: entry.grams,
        caloriesTotal: entry.caloriesTotal,
        proteinG: entry.proteinG,
        carbsG: entry.carbsG,
        fatG: entry.fatG,
        fiberG: entry.fiberG,
        sugarG: entry.sugarG,
        sodiumMg: entry.sodiumMg,
        mealType: entry.mealType,
        notes: entry.notes,
        photoPath: null,
        source: RecognitionSource.manual,
        confidence: entry.confidence,
      );
      
      print('📝 Created manual entry: ${manualEntry.name} - ${manualEntry.caloriesTotal.toInt()} cal');
      
      // Save to database
      await ref.read(logRepositoryProvider).addEntry(manualEntry);
      print('✅ Manual entry saved to database');
      
      // Refresh home screen
      ref.invalidate(homeControllerProvider);
      print('🔄 Home screen refreshed');
      
      if (!mounted) return;
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added ${result.foodName} to your log!'),
          backgroundColor: Colors.green,
        ),
      );
      
      // Navigate back to home
      context.go('/');
      
    } catch (e) {
      print('❌ Failed to add manual food entry: $e');
      _showError('Failed to add food entry: $e');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}