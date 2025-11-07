import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:calfit/services/auth_service.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/widgets/static_background.dart';
import 'package:calfit/core/app_colors.dart';
import 'package:calfit/test_backend_connection.dart';
import 'package:calfit/features/auth/password_reset_screen.dart';
import 'package:calfit/services/profile_service.dart';
// import 'package:google_sign_in/google_sign_in.dart';

final authControllerProvider = StateNotifierProvider<AuthController, AsyncValue<User?>>((ref) {
  return AuthController(ref);
});

class AuthController extends StateNotifier<AsyncValue<User?>> {
  final Ref _ref;
  
  AuthController(this._ref) : super(const AsyncValue.loading()) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    print('🔍 AuthController: Checking authentication status on startup...');
    
    try {
      final authService = _ref.read(authServiceProvider);
      print('🔧 AuthService obtained, checking if logged in...');
      
      final isLoggedIn = await authService.isLoggedIn();
      print('📊 Is logged in: $isLoggedIn');
      
      if (isLoggedIn) {
        print('✅ User is logged in, getting current user...');
        final user = await authService.getCurrentUser();
        if (user != null) {
          print('👤 Current user found: ${user.username}');
          state = AsyncValue.data(user);
        } else {
          print('❌ No current user found despite being logged in');
          state = const AsyncValue.data(null);
        }
      } else {
        print('❌ User is not logged in');
        state = const AsyncValue.data(null);
      }
    } catch (e) {
      print('💥 Exception in _checkAuthStatus: $e');
      state = AsyncValue.error(e, StackTrace.current);
    }
    
    print('🔍 Auth status check completed');
  }

  Future<bool> login(String username, String password) async {
    print('🎮 AuthController.login() called');
    print('👤 Username: $username');
    
    try {
      print('⏳ Setting state to loading...');
      state = const AsyncValue.loading();
      
      final authService = _ref.read(authServiceProvider);
      print('🔧 AuthService obtained, calling login...');
      
      // Use username as email for login (the backend expects email)
      final user = await authService.login(username, password);
      
      if (user != null) {
        print('✅ AuthController: Login successful, updating state with user');
        state = AsyncValue.data(user);
        return true;
      } else {
        print('❌ AuthController: Login failed, user is null');
        state = const AsyncValue.data(null);
        return false;
      }
    } catch (e) {
      print('💥 AuthController: Login exception: $e');
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  Future<bool> register(String username, String password, String name, {String? email}) async {
    print('📝 AuthController.register() called');
    print('👤 Username: $username');
    print('📧 Email: ${email ?? "none"}');
    print('🏷️ Name: $name');
    
    try {
      print('⏳ Setting state to loading...');
      state = const AsyncValue.loading();
      
      final authService = _ref.read(authServiceProvider);
      print('🔧 AuthService obtained, calling register...');
      
      final user = await authService.register(username, password, name, email: email);
      
      if (user != null) {
        print('✅ AuthController: Registration successful, updating state with user');
        state = AsyncValue.data(user);
        return true;
      } else {
        print('❌ AuthController: Registration failed, user is null');
        state = const AsyncValue.data(null);
        return false;
      }
    } catch (e) {
      print('💥 AuthController: Registration exception: $e');
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  Future<void> logout() async {
    final authService = _ref.read(authServiceProvider);
    await authService.logout();
    state = const AsyncValue.data(null);
  }
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  
  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StaticBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo/Title
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF00C896),
                              Color(0xFF10B981),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00C896).withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.fitness_center,
                          color: Colors.white,
                          size: 60,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      Text(
                        'CalFit',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Track your calories with style',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.getTextSecondary(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      // Form
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              if (!_isLogin) ...[
                                TextFormField(
                                  controller: _nameController,
                                  style: TextStyle(color: AppColors.getTextPrimary(context)),
                                  decoration: InputDecoration(
                                    labelText: 'Full Name',
                                    labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                                    prefixIcon: const Icon(Icons.person, color: AppColors.accent),
                                  ),
                                  validator: (value) {
                                    if (!_isLogin && (value == null || value.trim().isEmpty)) {
                                      return 'Please enter your name';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  style: TextStyle(color: AppColors.getTextPrimary(context)),
                                  decoration: InputDecoration(
                                    labelText: 'Email ',
                                    labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                                    prefixIcon: const Icon(Icons.email, color: AppColors.accent),
                                  ),
                                  validator: (value) {
                                    if (value != null && value.isNotEmpty && !value.contains('@')) {
                                      return 'Please enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                              ],
                              
                              TextFormField(
                                controller: _usernameController,
                                style: TextStyle(color: AppColors.getTextPrimary(context)),
                                decoration: InputDecoration(
                                  labelText: 'Email or Username',
                                  labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                                  prefixIcon: const Icon(Icons.account_circle, color: AppColors.accent),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Please enter your email or username';
                                  }
                                  if (value.length < 3) {
                                    return 'Email or username must be at least 3 characters';
                                  }
                                  return null;
                                },
                              ),
                              
                              // Forgot Password Link (only show in login mode)
                              if (_isLogin) ...[
                                const SizedBox(height: 4),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => const PasswordResetScreen(),
                                        ),
                                      );
                                    },
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Forgot Password?',
                                      style: TextStyle(
                                        color: AppColors.accent,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                              ] else ...[
                                const SizedBox(height: 12),
                              ],
                              
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                style: TextStyle(color: AppColors.getTextPrimary(context)),
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  labelStyle: TextStyle(color: AppColors.getTextSecondary(context)),
                                  prefixIcon: const Icon(Icons.lock, color: AppColors.accent),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword ? Icons.visibility : Icons.visibility_off,
                                      color: AppColors.getTextSecondary(context),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your password';
                                  }
                                  if (value.length < 6) {
                                    return 'Password must be at least 6 characters';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),
                              
                              // Submit Button
                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: FilledButton(
                                  onPressed: _isLoading ? null : _handleSubmit,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.accent,
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  child: _isLoading
                                      ? const CircularProgressIndicator(
                                          color: Colors.black,
                                        )
                                      : Text(
                                          _isLogin ? 'Sign In' : 'Sign Up',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              
                              // Toggle Login/Register
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _isLogin = !_isLogin;
                                  });
                                },
                                child: Text(
                                  _isLogin
                                      ? "Don't have an account? Sign Up"
                                      : "Already have an account? Sign In",
                                  style: TextStyle(
                                    color: AppColors.getTextPrimary(context),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      // Backend Connection Test Button
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const BackendConnectionTest(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.wifi_tethering, color: AppColors.accent),
                        label: Text(
                          'Test Backend Connection',
                          style: TextStyle(
                            color: AppColors.getTextPrimary(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.accent),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                      
                      // Note: OAuth buttons removed - will be added back when backend supports them
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    print('🚀 FORM SUBMISSION STARTED');
    print('📋 Form mode: ${_isLogin ? "LOGIN" : "REGISTER"}');
    
    if (!_formKey.currentState!.validate()) {
      print('❌ Form validation failed');
      return;
    }
    
    print('✅ Form validation passed');
    print('📝 Form data:');
    print('   Username/Email: ${_usernameController.text.trim()}');
    if (!_isLogin) {
      print('   Name: ${_nameController.text.trim()}');
      print('   Email: ${_emailController.text.trim()}');
    }
    
    setState(() => _isLoading = true);
    print('⏳ UI loading state set to true');
    
    try {
      bool success;
      if (_isLogin) {
        print('🔐 Calling login...');
        success = await ref.read(authControllerProvider.notifier).login(
          _usernameController.text.trim(),
          _passwordController.text,
        );
      } else {
        print('📝 Calling register...');
        success = await ref.read(authControllerProvider.notifier).register(
          _usernameController.text.trim(),
          _passwordController.text,
          _nameController.text.trim(),
          email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        );
      }
      
      print('📊 Operation result: $success');
      
      if (success && mounted) {
        print('✅ Success! Navigating to home screen...');
        print('🧭 Current route before navigation: ${GoRouter.of(context).routerDelegate.currentConfiguration.fullPath}');
        
        // Navigate to home screen using GoRouter
        if (mounted) {
          try {
            context.go('/');
            print('🏠 Navigation to home completed successfully');
            print('🧭 Current route after navigation: ${GoRouter.of(context).routerDelegate.currentConfiguration.fullPath}');
          } catch (e) {
            print('💥 Navigation error: $e');
          }
        }
      } else if (mounted) {
        print('❌ Operation failed, showing error message');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isLogin 
              ? 'Login failed. Please check your username and password.' 
              : 'Registration failed. Username might already be taken.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('💥 Exception in _handleSubmit: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        print('⏳ UI loading state set to false');
      }
    }
    print('🏁 FORM SUBMISSION ENDED');
  }
}
