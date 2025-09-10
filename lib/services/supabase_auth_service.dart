import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../utils/network_utils.dart';

class AuthService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  // Get current user
  static User? get currentUser => _supabase.auth.currentUser;

  // Get user stream
  static Stream<AuthState> get userStream => _supabase.auth.onAuthStateChange;

  // Test Supabase connection
  static Future<Map<String, dynamic>> testConnection() async {
    try {
      print('🔍 Testing Supabase connection...');
      print('   URL: ${SupabaseConfig.url}');
      print('   Key: ${SupabaseConfig.anonKey.substring(0, 20)}...');

      // Test REST API access with timeout
      final response = await _supabase
          .from('profiles')
          .select('count')
          .limit(1);

      print('✅ Supabase connection successful');
      return {
        'status': 'success',
        'connection': 'working',
        'currentUser': currentUser?.email,
        'userId': currentUser?.id,
      };
    } catch (e) {
      print('❌ Supabase connection failed: $e');

      String errorType = 'unknown';
      String errorMessage = e.toString();

      if (errorMessage.toLowerCase().contains('socketexception') ||
          errorMessage.toLowerCase().contains('failed host lookup')) {
        errorType = 'network';
        errorMessage =
            'Network connectivity issue. Cannot reach Supabase servers.';
      } else if (errorMessage.toLowerCase().contains('timeout')) {
        errorType = 'timeout';
        errorMessage = 'Connection timeout. Server took too long to respond.';
      } else if (errorMessage.toLowerCase().contains('certificate') ||
          errorMessage.toLowerCase().contains('ssl')) {
        errorType = 'ssl';
        errorMessage =
            'SSL/Certificate error. Check device date/time settings.';
      }

      return {
        'status': 'error',
        'error': errorMessage,
        'connection': 'failed',
        'errorType': errorType,
        'originalError': e.toString(),
      };
    }
  }

  // Sign up with email confirmation flow
  static Future<AuthResponse?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      print('🚧 Starting registration for: ${email.trim()}');

      final response = await _supabase.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName.trim()},
      );

      print('🚧 Registration response received');
      print('   User ID: ${response.user?.id}');
      print('   Session: ${response.session?.accessToken != null}');
      print('   Email confirmed: ${response.user?.emailConfirmedAt != null}');

      if (response.user != null) {
        if (response.session != null) {
          // User is immediately confirmed and signed in (email confirmation disabled)
          await _createUserProfile(
            response.user!,
            fullName.trim(),
            email.trim(),
          );
          _showToast('Account created successfully! Welcome!', isError: false);
        } else {
          // User created but needs email confirmation (email confirmation enabled)
          _showToast(
            'Account created! Please check your email to confirm your account before signing in.',
            isError: false,
          );
        }
        return response;
      }

      print('❌ No user returned from registration');
      _showToast('Registration failed. Please try again.', isError: true);
      return null;
    } on AuthException catch (e) {
      print('❌ Auth Exception: ${e.message}');
      _handleAuthError(e);
      return null;
    } catch (e) {
      print('❌ Unexpected registration error: $e');
      _handleNetworkError(e);
      return null;
    }
  }

  // Create user profile in database
  static Future<void> _createUserProfile(
    User user,
    String fullName,
    String email,
  ) async {
    try {
      print('🚧 Creating user profile in database...');
      await _supabase.from('profiles').insert({
        'id': user.id,
        'email': email,
        'full_name': fullName,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
      print('✅ User profile created successfully');
    } catch (e) {
      print('⚠️ Failed to create user profile: $e');

      // Check if it's a database schema error
      if (e.toString().toLowerCase().contains('database') ||
          e.toString().toLowerCase().contains('schema') ||
          e.toString().toLowerCase().contains('table')) {
        print('❌ DATABASE SETUP REQUIRED:');
        print('   The profiles table doesn\'t exist in your Supabase database');
        print('   Please run the SQL setup file to create required tables');
        print(
          '   Go to: https://supabase.com/dashboard/project/szrxgxvypusvkkyykrjz',
        );
      }

      // Don't throw error - auth user still created
    }
  }

  // Sign in with email and password
  static Future<AuthResponse?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      print('🚧 Starting sign in for: ${email.trim()}');

      final response = await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      print('🚧 Sign in response received');
      print('   User ID: ${response.user?.id}');
      print('   Session: ${response.session?.accessToken != null}');
      print('   Email confirmed: ${response.user?.emailConfirmedAt != null}');

      if (response.user != null && response.session != null) {
        print('✅ User signed in successfully');

        // Update last sign in time
        await _updateLastSignIn(response.user!.id);

        _showToast('Welcome back!', isError: false);
        return response;
      } else if (response.user != null && response.session == null) {
        // User exists but email not confirmed
        print('❌ Sign in failed - email not confirmed');
        _showToast(
          'Please confirm your email address before signing in. Check your inbox for the confirmation link.',
          isError: true,
        );
        return null;
      }

      print('❌ Sign in failed - no user or session returned');
      _showToast(
        'Sign in failed. Please check your credentials.',
        isError: true,
      );
      return null;
    } on AuthException catch (e) {
      print('❌ Auth Exception during sign in: ${e.message}');
      _handleAuthError(e);
      return null;
    } catch (e) {
      print('❌ Unexpected sign in error: $e');
      _handleNetworkError(e);
      return null;
    }
  }

  // Update last sign in timestamp
  static Future<void> _updateLastSignIn(String userId) async {
    try {
      await _supabase
          .from('profiles')
          .update({'last_sign_in': DateTime.now().toIso8601String()})
          .eq('id', userId);
      print('✅ Last sign in updated');
    } catch (e) {
      print('⚠️ Failed to update last sign in: $e');

      // Check if it's a database schema error
      if (e.toString().toLowerCase().contains('database') ||
          e.toString().toLowerCase().contains('schema') ||
          e.toString().toLowerCase().contains('table')) {
        print('⚠️ Profiles table not found - continuing without update');
      }

      // Non-critical error, continue
    }
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      print('🚧 Signing out user...');
      await _supabase.auth.signOut();
      print('✅ User signed out successfully');
      _showToast('Signed out successfully', isError: false);
    } catch (e) {
      print('❌ Sign out error: $e');
      _showToast('Error signing out', isError: true);
    }
  }

  // Reset password
  static Future<bool> resetPassword({required String email}) async {
    try {
      print('🚧 Sending password reset email to: ${email.trim()}');
      await _supabase.auth.resetPasswordForEmail(email.trim());
      print('✅ Password reset email sent');
      _showToast(
        'Password reset email sent! Check your inbox.',
        isError: false,
      );
      return true;
    } on AuthException catch (e) {
      print('❌ Password reset error: ${e.message}');
      _handleAuthError(e);
      return false;
    } catch (e) {
      print('❌ Unexpected password reset error: $e');
      _handleNetworkError(e);
      return false;
    }
  }

  // Resend email confirmation
  static Future<bool> resendEmailConfirmation({required String email}) async {
    try {
      print('🚧 Resending email confirmation to: ${email.trim()}');
      await _supabase.auth.resend(type: OtpType.signup, email: email.trim());
      print('✅ Email confirmation resent');
      _showToast('Confirmation email sent! Check your inbox.', isError: false);
      return true;
    } on AuthException catch (e) {
      print('❌ Resend confirmation error: ${e.message}');
      _handleAuthError(e);
      return false;
    } catch (e) {
      print('❌ Unexpected resend confirmation error: $e');
      _handleNetworkError(e);
      return false;
    }
  }

  // Handle network errors with better messages
  static void _handleNetworkError(dynamic error) {
    print('🔍 Handling network error: $error');

    // Use NetworkUtils for better error messages
    final message = NetworkUtils.getNetworkErrorMessage(error);

    // Additional debugging for socket exceptions
    if (error.toString().toLowerCase().contains('failed host lookup')) {
      print('🚨 DNS/Network Error: Cannot resolve Supabase hostname');
      print('   Solutions:');
      final tips = NetworkUtils.getTroubleshootingTips();
      for (int i = 0; i < tips.length && i < 5; i++) {
        print('   ${tips[i]}');
      }
    }

    _showToast(message, isError: true);
  }

  // Handle Supabase Auth errors with better messages
  static void _handleAuthError(AuthException e) {
    String message;
    print('🔍 Handling auth error: ${e.message}');

    // Check for database schema error
    if (e.message.toLowerCase().contains('database error querying schema') ||
        e.message.toLowerCase().contains('unexpected_failure')) {
      message =
          'Database setup required. Please contact support or check your connection.';
      print('❌ DATABASE SCHEMA ERROR: Tables may not be created yet');
      print(
        '   Go to: https://supabase.com/dashboard/project/szrxgxvypusvkkyykrjz',
      );
      print('   Execute the SQL setup file to create required tables');
    } else {
      switch (e.message.toLowerCase()) {
        case 'invalid login credentials':
          message = 'Invalid email or password. Please check your credentials.';
          break;
        case 'email already registered':
        case 'user already registered':
          message = 'This email is already registered. Please sign in instead.';
          break;
        case 'weak password':
          message = 'Password must be at least 6 characters long.';
          break;
        case 'invalid email':
          message = 'Please enter a valid email address.';
          break;
        case 'email rate limit exceeded':
          message = 'Too many attempts. Please try again later.';
          break;
        case 'signup disabled':
          message = 'Account registration is currently disabled.';
          break;
        case 'email not confirmed':
          message = 'Please confirm your email address before signing in.';
          break;
        case 'invalid api key':
          message =
              'Authentication service configuration error. Please contact support.';
          break;
        default:
          message = e.message.isNotEmpty
              ? 'Error: ${e.message}'
              : 'An authentication error occurred';
      }
    }
    _showToast(message, isError: true);
  }

  // Show toast message
  static void _showToast(String message, {required bool isError}) {
    print(isError ? '❌ $message' : '✅ $message');
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: isError
          ? const Color(0xFFE53E3E)
          : const Color(0xFF38A169),
      textColor: const Color(0xFFFFFFFF),
      fontSize: 16.0,
    );
  }

  // Get user data from profiles table
  static Future<Map<String, dynamic>?> getUserData() async {
    try {
      if (currentUser != null) {
        final response = await _supabase
            .from('profiles')
            .select()
            .eq('id', currentUser!.id)
            .single();
        return response;
      }
      return null;
    } catch (e) {
      print('❌ Error fetching user data: $e');
      _showToast('Error fetching user data', isError: true);
      return null;
    }
  }

  // Utility getters
  static bool get isAuthenticated => currentUser != null;
  static String? get userId => currentUser?.id;
  static String? get userEmail => currentUser?.email;
  static bool get isEmailConfirmed => currentUser?.emailConfirmedAt != null;
}
