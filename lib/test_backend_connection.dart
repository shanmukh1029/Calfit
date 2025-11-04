import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class BackendConnectionTest extends StatefulWidget {
  const BackendConnectionTest({super.key});

  @override
  State<BackendConnectionTest> createState() => _BackendConnectionTestState();
}

class _BackendConnectionTestState extends State<BackendConnectionTest> {
  String _connectionStatus = 'Not tested';
  bool _isLoading = false;

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _connectionStatus = 'Testing...';
    });

    try {
      // Test health endpoint
      final response = await http.get(
        Uri.parse('http://localhost:3000/health'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _connectionStatus = '✅ Connected! Status: ${data['status']}\nEnvironment: ${data['environment']}\nTime: ${data['timestamp']}';
        });
      } else {
        setState(() {
          _connectionStatus = '❌ Connection failed: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _connectionStatus = '❌ Connection error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testRegistration() async {
    setState(() {
      _isLoading = true;
      _connectionStatus = 'Testing registration...';
    });

    try {
      final response = await http.post(
        Uri.parse('http://172.20.10.3:3000/api/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': 'test@example.com',
          'password': 'testpassword123',
          'username': 'testuser',
          'name': 'Test User',
        }),
      ).timeout(const Duration(seconds: 10));

      final data = json.decode(response.body);
      
      if (response.statusCode == 201) {
        setState(() {
          _connectionStatus = '✅ Registration endpoint works!\nResponse: ${data['message']}\nRequires verification: ${data['requires_verification']}';
        });
      } else {
        setState(() {
          _connectionStatus = '⚠️ Registration response: ${response.statusCode}\nMessage: ${data['message'] ?? 'Unknown error'}';
        });
      }
    } catch (e) {
      setState(() {
        _connectionStatus = '❌ Registration test error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backend Connection Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Test Backend Connection',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            ElevatedButton(
              onPressed: _isLoading ? null : _testConnection,
              child: const Text('Test Health Endpoint'),
            ),
            
            const SizedBox(height: 10),
            
            ElevatedButton(
              onPressed: _isLoading ? null : _testRegistration,
              child: const Text('Test Registration Endpoint'),
            ),
            
            const SizedBox(height: 20),
            
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Connection Status:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (_isLoading)
                    const Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 10),
                        Text('Testing...'),
                      ],
                    )
                  else
                    Text(
                      _connectionStatus,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            const Text(
              'Backend Info:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('URL: http://172.20.10.3:3000'),
            const Text('Status: Should be running on port 3000'),
            const Text('Health Check: GET /health'),
            const Text('Auth Endpoints: POST /api/auth/*'),
          ],
        ),
      ),
    );
  }
}