import 'package:flutter/material.dart';
import 'package:dormlink/theme.dart';
import 'package:dormlink/screens/main_screen.dart';
import 'package:dormlink/screens/signup_screen.dart'; // Import this
import 'package:dormlink/services/auth_service.dart'; // Import this
import 'package:dormlink/utils/database_seeder.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  // CHANGED: Username -> Email for Firebase
  final _emailController = TextEditingController(); 
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService(); // Add Service

  bool _obscurePassword = true;
  bool _isLoading = false;
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  // ✅ UPDATED: Real Login Logic
  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      // Call Firebase Auth
      await _authService.login(
        _emailController.text.trim(), 
        _passwordController.text.trim()
      );
      
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const MainScreen(),
            transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()), 
            backgroundColor: Colors.red
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... (Keep your existing Scaffold/Gradient code same as before) ...
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [KFUPMColors.green, KFUPMColors.forest],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppSpacing.paddingLg,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildHeader(textTheme),
                      const SizedBox(height: 40),
                      _buildLoginCard(colorScheme, textTheme),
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

  Widget _buildHeader(TextTheme textTheme) => Column(
    children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.hotel_rounded, size: 56, color: Colors.white),
      ),
      const SizedBox(height: 20),
      Text(
        'DormLink',
        style: textTheme.headlineLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      Text(
        'Find Your Perfect Roommate',
        style: textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
      ),
    ],
  );

  Widget _buildLoginCard(ColorScheme colorScheme, TextTheme textTheme) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.xl),
    ),
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Welcome Back 👋',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Sign in to continue',
            style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          
          // ✅ UPDATED: Email Field
          TextFormField(
            controller: _emailController, // Changed from username
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Email', // Changed label
              hintText: 'Enter your email',
              prefixIcon: Icon(Icons.email_outlined, color: colorScheme.primary),
            ),
            validator: (value) => value == null || !value.contains('@') ? 'Please enter a valid email' : null,
            textInputAction: TextInputAction.next,
          ),
          
          const SizedBox(height: 16),
          
          // Password Field (Same as before)
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Enter your password',
              prefixIcon: Icon(Icons.lock_outline_rounded, color: colorScheme.primary),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: colorScheme.onSurfaceVariant,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleLogin(),
          ),
          
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                // Optional: Add forgot password logic here using _authService.resetPassword
              },
              child: const Text('Forgot Password?'),
            ),
          ),
          const SizedBox(height: 20),
          
          // Login Button
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleLogin,
              child: _isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.login_rounded, color: Colors.white),
                        SizedBox(width: 8),
                        Text('Login', style: TextStyle(color: Colors.white)),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 20),
          
          // ✅ UPDATED: Sign Up Link
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Don't have an account?", style: textTheme.bodyMedium),
              TextButton(
                onPressed: () {
                  // Navigate to Sign Up Screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SignUpScreen()),
                  );
                },
                child: const Text('Sign Up'),
              ),
            ],
          ),
          
          // KEEPING THE MOCK DATA BUTTON (Development Only)
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () async {
              await DatabaseSeeder().seedData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Mock Data Added to Firebase!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            icon: const Icon(Icons.cloud_upload, color: Colors.white),
            label: const Text("Generate Mock Data", style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    ),
  );
}