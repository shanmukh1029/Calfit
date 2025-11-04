import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:url_launcher/url_launcher.dart';

class DeepLinkHandler {
  static AppLinks? _appLinks;
  static StreamSubscription<Uri>? _linkSubscription;
  
  static Future<void> initialize() async {
    _appLinks = AppLinks();
    
    // Handle deep links when app is already running
    _linkSubscription = _appLinks!.uriLinkStream.listen(
      (Uri uri) {
        print('🔗 Received deep link: $uri');
        _handleIncomingLink(uri);
      },
      onError: (err) {
        print('❌ Deep link error: $err');
      },
    );
    
    // Handle deep link when app is launched from terminated state
    try {
      final Uri? initialUri = await _appLinks!.getInitialLink();
      if (initialUri != null) {
        print('🔗 Initial deep link: $initialUri');
        _handleIncomingLink(initialUri);
      }
    } catch (e) {
      print('❌ Error getting initial link: $e');
    }
    
    print('🔗 Deep link handler initialized');
  }
  
  static void _handleIncomingLink(Uri uri) {
    print('🔗 Processing link: ${uri.toString()}');
    print('🔗 Scheme: ${uri.scheme}, Host: ${uri.host}, Path: ${uri.path}');
    print('🔗 Query: ${uri.query}, Fragment: ${uri.fragment}');
    
    // Check if this is an auth callback
    if (uri.scheme == 'calfit') {
      if (uri.host == 'auth-callback' || uri.path.contains('auth-callback')) {
        _handleAuthCallback(uri);
      } else if (uri.fragment.isNotEmpty) {
        // Handle fragment-based auth callbacks
        try {
          final fragmentUri = Uri.parse('${uri.scheme}://${uri.host}${uri.path}?${uri.fragment}');
          _handleAuthCallback(fragmentUri);
        } catch (e) {
          print('❌ Error parsing fragment URI: $e');
          // Fallback: try the original URI
          _handleAuthCallback(uri);
        }
      } else {
        // Any calfit:// link should be treated as potential auth callback
        _handleAuthCallback(uri);
      }
    }
  }
  
  static Future<void> _handleAuthCallback(Uri uri) async {
    try {
      print('🔐 Handling auth callback: ${uri.toString()}');
      
      // Check for verification success/error parameters
      final queryParams = uri.queryParameters;
      
      if (queryParams.containsKey('verified') && queryParams['verified'] == 'true') {
        print('✅ Email verification completed successfully!');
        print('👤 User ID: ${queryParams['user_id']}');
        
        // You can add navigation logic here to go to the main app screen
        // For example: Navigator.pushReplacementNamed(context, '/home');
        
      } else if (queryParams.containsKey('error')) {
        print('❌ Verification error: ${queryParams['error']}');
        print('📝 Message: ${queryParams['message']}');
        
        // Handle verification error - show error message to user
        
      } else {
        // Handle other deep link types
        print('🔗 Other deep link received: ${uri.toString()}');
      }
    } catch (e) {
      print('❌ Error handling auth callback: $e');
    }
  }
  
  static Future<void> openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
  
  static void dispose() {
    _linkSubscription?.cancel();
  }
}