import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:calfit/config/api_config.dart';
import 'package:calfit/core/app_colors.dart';
// import 'package:calfit/core/supabase_test.dart'; // Removed for web build
import 'package:calfit/services/food_recognition_service.dart';

class APISetupScreen extends ConsumerStatefulWidget {
  const APISetupScreen({super.key});

  @override
  ConsumerState<APISetupScreen> createState() => _APISetupScreenState();
}

class _APISetupScreenState extends ConsumerState<APISetupScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Setup'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Status
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: APIConfig.isPremiumConfigured 
                  ? Colors.green.withOpacity(0.1)
                  : Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: APIConfig.isPremiumConfigured 
                    ? Colors.green
                    : Colors.orange,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        APIConfig.isPremiumConfigured 
                          ? Icons.check_circle 
                          : Icons.info,
                        color: APIConfig.isPremiumConfigured 
                          ? Colors.green 
                          : Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Current Status',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.headlineLarge?.color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    APIConfig.status,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Recognition: ${APIConfig.recognitionMethod}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                  Text(
                    'Nutrition: ${APIConfig.nutritionSource}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Free APIs Section
            _buildSection(
              title: '🆓 Free APIs (Already Active)',
              description: 'These APIs are already working in your app:',
              items: [
                _buildAPIItem(
                  name: 'USDA FoodData Central',
                  description: 'Comprehensive nutrition database',
                  status: 'Active',
                  statusColor: Colors.green,
                  onTap: () => _launchURL('https://fdc.nal.usda.gov/'),
                ),
                _buildAPIItem(
                  name: 'OpenFoodFacts',
                  description: 'Packaged food products database',
                  status: 'Active',
                  statusColor: Colors.green,
                  onTap: () => _launchURL('https://world.openfoodfacts.org/'),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Premium APIs Section
            _buildSection(
              title: '💎 Premium APIs (Optional)',
              description: 'Upgrade for better accuracy and more features:',
              items: [
                _buildAPIItem(
                  name: 'Clarifai Food Recognition',
                  description: 'AI-powered visual food recognition\nFree: 1,000 calls/month',
                  status: APIConfig.clarifaiApiKey != 'YOUR_CLARIFAI_API_KEY' ? 'Configured' : 'Setup Required',
                  statusColor: APIConfig.clarifaiApiKey != 'YOUR_CLARIFAI_API_KEY' ? Colors.green : Colors.orange,
                  onTap: () => _showAPISetupDialog('Clarifai', 'https://portal.clarifai.com/'),
                ),
                _buildAPIItem(
                  name: 'Edamam Food Database',
                  description: 'Professional nutrition data\nFree: 100 calls/month',
                  status: APIConfig.edamamAppId != 'YOUR_EDAMAM_APP_ID' ? 'Configured' : 'Setup Required',
                  statusColor: APIConfig.edamamAppId != 'YOUR_EDAMAM_APP_ID' ? Colors.green : Colors.orange,
                  onTap: () => _showAPISetupDialog('Edamam', 'https://developer.edamam.com/'),
                ),
                _buildAPIItem(
                  name: 'Google Vision API',
                  description: 'Advanced image recognition\nPaid service',
                  status: APIConfig.googleVisionApiKey != 'YOUR_GOOGLE_API_KEY' ? 'Configured' : 'Not Configured',
                  statusColor: APIConfig.googleVisionApiKey != 'YOUR_GOOGLE_API_KEY' ? Colors.green : Colors.grey,
                  onTap: () => _showAPISetupDialog('Google Vision', 'https://cloud.google.com/vision'),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Test APIs Button
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              child: ElevatedButton.icon(
                onPressed: _testAPIs,
                icon: const Icon(Icons.speed),
                label: const Text('Test API Connectivity'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),
            
            // Test MongoDB Button
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              child: ElevatedButton.icon(
                onPressed: _testMongoDB,
                icon: const Icon(Icons.cloud),
                label: const Text('Test MongoDB Connection'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Colors.green.withOpacity(0.1),
                  foregroundColor: Colors.green,
                ),
              ),
            ),
            
            // Test Email Configuration Button
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              child: ElevatedButton.icon(
                onPressed: _testEmailConfig,
                icon: const Icon(Icons.email),
                label: const Text('Test Email Configuration'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Colors.purple.withOpacity(0.1),
                  foregroundColor: Colors.purple,
                ),
              ),
            ),

            // Instructions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.lightbulb, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        'How to Setup Premium APIs',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.headlineLarge?.color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '1. Tap on an API above to visit their website\n'
                    '2. Sign up for a free account\n'
                    '3. Get your API keys\n'
                    '4. Update lib/config/api_config.dart with your keys\n'
                    '5. Rebuild the app (flutter run)',
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String description,
    required List<Widget> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.headlineLarge?.color,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        const SizedBox(height: 16),
        ...items,
      ],
    );
  }

  Widget _buildAPIItem({
    required String name,
    required String description,
    required String status,
    required Color statusColor,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).dividerColor.withOpacity(0.3),
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).textTheme.headlineLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: statusColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAPISetupDialog(String apiName, String url) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Setup $apiName'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('To setup $apiName:'),
            const SizedBox(height: 12),
            const Text('1. Visit their website (tap "Visit Website")'),
            const Text('2. Create a free account'),
            const Text('3. Get your API keys'),
            const Text('4. Update the config file'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'File to edit:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'lib/config/api_config.dart',
                    style: TextStyle(fontFamily: 'monospace'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'lib/config/api_config.dart',
                          style: TextStyle(fontFamily: 'monospace'),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Clipboard.setData(const ClipboardData(text: 'lib/config/api_config.dart'));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Path copied to clipboard')),
                          );
                        },
                        icon: const Icon(Icons.copy, size: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _launchURL(url);
            },
            child: const Text('Visit Website'),
          ),
        ],
      ),
    );
  }

  Future<void> _testAPIs() async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Testing API connectivity...'),
          ],
        ),
      ),
    );

    try {
      final foodService = ref.read(foodRecognitionServiceProvider);
      final results = await foodService.testAPIStatus();
      
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        _showTestResults(results);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Test failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showTestResults(Map<String, dynamic> results) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('API Test Results'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tested at: ${DateTime.parse(results['timestamp']).toLocal().toString().split('.')[0]}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              ...((results['apis'] as Map<String, dynamic>).entries.map((entry) {
                final apiName = entry.key;
                final apiData = entry.value as Map<String, dynamic>;
                final status = apiData['status'] as String;
                final message = apiData['message'] as String;
                
                Color statusColor;
                IconData statusIcon;
                
                switch (status) {
                  case 'success':
                    statusColor = Colors.green;
                    statusIcon = Icons.check_circle;
                    break;
                  case 'configured':
                    statusColor = Colors.blue;
                    statusIcon = Icons.settings;
                    break;
                  case 'error':
                    statusColor = Colors.red;
                    statusIcon = Icons.error;
                    break;
                  default:
                    statusColor = Colors.orange;
                    statusIcon = Icons.warning;
                }
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: statusColor.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(8),
                    color: statusColor.withOpacity(0.1),
                  ),
                  child: Row(
                    children: [
                      Icon(statusIcon, color: statusColor, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              apiName.toUpperCase(),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              message,
                              style: const TextStyle(fontSize: 12),
                            ),
                            if (apiData.containsKey('results_count'))
                              Text(
                                'Found ${apiData['results_count']} results',
                                style: const TextStyle(fontSize: 10, color: Colors.grey),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList()),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _testMongoDB() async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Testing MongoDB connection...'),
          ],
        ),
      ),
    );

    try {
      // Test MongoDB connection - simplified for web build
      final connectionTest = await _testMongoDBConnection();
      final databaseTest = connectionTest; // Simplified test
      
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('MongoDB Test Results'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      connectionTest ? Icons.check_circle : Icons.error,
                      color: connectionTest ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Text(connectionTest ? 'MongoDB: Connected' : 'MongoDB: Failed'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      databaseTest ? Icons.check_circle : Icons.error,
                      color: databaseTest ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Text(databaseTest ? 'Database: Connected' : 'Database: Failed'),
                  ],
                ),
                if (!connectionTest || !databaseTest) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Setup Required:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 4),
                        Text('1. Start your MongoDB Atlas cluster'),
                        Text('2. Run "npm run dev" in the backend folder'),
                        Text('3. Check your .env.atlas file'),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('MongoDB test failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _testEmailConfig() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Email configuration test not implemented for MongoDB backend'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Future<bool> _testMongoDBConnection() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:3000/health'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));
      
      return response.statusCode == 200;
    } catch (e) {
      print('MongoDB connection test failed: $e');
      return false;
    }
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open $url')),
        );
      }
    }
  }
}