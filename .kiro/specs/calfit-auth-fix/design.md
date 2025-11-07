# Authentication System Fix - Design Document

## Overview

The CalFit authentication system requires comprehensive fixes to address login/registration failures, 401 errors, and navigation issues. The design focuses on creating a robust authentication flow with proper state management, error handling, and user experience improvements.

## Architecture

### Authentication Flow Architecture
```
User Input → AuthController → AuthService → Backend API
     ↓              ↓             ↓            ↓
UI Updates ← State Updates ← Token Storage ← JWT Response
```

### State Management Pattern
- **Riverpod StateNotifier**: Manages authentication state across the app
- **SharedPreferences**: Persists authentication tokens locally
- **GoRouter**: Handles navigation and route protection

## Components and Interfaces

### 1. AuthService (lib/services/auth_service.dart)
**Purpose**: Core authentication logic and API communication

**Key Methods**:
- `login(String emailOrUsername, String password)` → User?
- `register(String username, String password, String name, {String? email})` → User?
- `getCurrentUser()` → User?
- `isLoggedIn()` → bool
- `logout()` → void
- `getAccessToken()` → String?

**Improvements Needed**:
- Better error handling with specific error types
- Automatic token refresh mechanism
- Consistent API response parsing
- Network connectivity checks

### 2. AuthController (lib/features/auth/login_screen.dart)
**Purpose**: State management for authentication UI

**State Management**:
- `AsyncValue<User?>` state for loading/error/data states
- Automatic authentication status checking on app start
- Reactive UI updates based on auth state

**Methods**:
- `login(String username, String password)` → bool
- `register(String username, String password, String name, {String? email})` → bool
- `logout()` → void
- `_checkAuthStatus()` → void (private)

### 3. LoginScreen (lib/features/auth/login_screen.dart)
**Purpose**: User interface for authentication

**Features**:
- Toggle between login/register modes
- Form validation with proper error messages
- Loading states and user feedback
- Password visibility toggle
- Forgot password functionality

### 4. Router Configuration (lib/app/router.dart)
**Purpose**: Navigation and route protection

**Current Issues**:
- No authentication guards on protected routes
- Manual redirect logic instead of automatic protection
- Missing authentication state checking

## Data Models

### User Model Structure
```dart
class User {
  final String id;
  final String username;
  final String email;
  final String name;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime lastLoginAt;
}
```

### Authentication Response Models
```dart
class LoginResponse {
  final User user;
  final String token;
  final String message;
}

class AuthError {
  final String type;
  final String message;
  final int? statusCode;
}
```

## Error Handling

### Error Categories
1. **Network Errors**: Connection timeouts, no internet
2. **Validation Errors**: Invalid input format, missing fields
3. **Authentication Errors**: Invalid credentials, expired tokens
4. **Server Errors**: Backend unavailable, internal server errors

### Error Handling Strategy
```dart
enum AuthErrorType {
  networkError,
  invalidCredentials,
  userAlreadyExists,
  serverError,
  validationError,
  tokenExpired
}

class AuthException implements Exception {
  final AuthErrorType type;
  final String message;
  final int? statusCode;
  
  AuthException(this.type, this.message, [this.statusCode]);
}
```

### User-Friendly Error Messages
- **Invalid Credentials**: "Invalid email/username or password"
- **Network Error**: "Connection error. Please check your internet."
- **Server Error**: "Service temporarily unavailable"
- **Duplicate User**: "Email already registered"

## Testing Strategy

### Unit Tests
- AuthService method testing with mock HTTP responses
- AuthController state management testing
- Error handling scenarios
- Token storage and retrieval

### Integration Tests
- Complete login/register flow testing
- Navigation after authentication
- Token persistence across app restarts
- API error response handling

### Widget Tests
- LoginScreen form validation
- UI state changes during loading
- Error message display
- Navigation triggers

## Implementation Details

### Token Management
```dart
class TokenManager {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  
  static Future<void> saveTokens(String accessToken, [String? refreshToken]) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessTokenKey, accessToken);
    if (refreshToken != null) {
      await prefs.setString(_refreshTokenKey, refreshToken);
    }
  }
  
  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }
  
  static Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
  }
}
```

### HTTP Client Configuration
```dart
class AuthenticatedHttpClient {
  static Future<http.Response> authenticatedRequest(
    String method,
    String url,
    {Map<String, dynamic>? body}
  ) async {
    final token = await TokenManager.getAccessToken();
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    
    // Handle different HTTP methods
    // Add automatic token refresh on 401 responses
  }
}
```

### Route Protection
```dart
class AuthGuard {
  static String? redirect(BuildContext context, GoRouterState state) {
    // Check authentication status
    // Redirect to login if not authenticated
    // Allow access to public routes
  }
}
```

### Backend API Alignment
The design ensures compatibility with the existing Node.js backend:

**Registration Endpoint** (`POST /api/auth/register`):
- Expects: `{email, password, username, name}`
- Returns: `{user, token, message, requires_verification}`

**Login Endpoint** (`POST /api/auth/login`):
- Expects: `{email, password}` (email field accepts username too)
- Returns: `{user, token, message}`

**User Info Endpoint** (`GET /api/auth/me`):
- Requires: `Authorization: Bearer <token>` header
- Returns: `{user}` with complete user profile

## Security Considerations

### Token Security
- Store tokens in secure SharedPreferences
- Implement token expiration handling
- Clear tokens on logout
- Use HTTPS for all API communications

### Input Validation
- Client-side validation for immediate feedback
- Server-side validation for security
- Sanitize user inputs
- Prevent injection attacks

### Error Information Disclosure
- Generic error messages for security
- Detailed logging for debugging (development only)
- No sensitive information in error responses

## Performance Optimizations

### Caching Strategy
- Cache user profile data locally
- Implement offline authentication state
- Lazy load user data when needed

### Network Optimization
- Implement request timeouts
- Add retry logic for failed requests
- Use connection pooling for HTTP requests

### UI Performance
- Debounce form validation
- Optimize widget rebuilds with proper state management
- Use loading indicators for better UX