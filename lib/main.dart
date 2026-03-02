import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'utils/constants.dart';
import 'theme/app_theme.dart';
import 'providers/post_provider.dart';
import 'providers/map_provider.dart';
import 'providers/social_provider.dart';
import 'providers/user_provider.dart';
import 'screens/simple_login_screen.dart';
import 'screens/map_screen.dart';

/// Main entry point for the Social Memories app
void main() {
  runApp(const SocialMemoriesApp());
}

/// Root widget of the application
class SocialMemoriesApp extends StatelessWidget {
  const SocialMemoriesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PostProvider()),
        ChangeNotifierProvider(create: (_) => MapProvider()),
        ChangeNotifierProvider(create: (_) => SocialProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        title: 'Social Memories',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthWrapper(),
      ),
    );
  }
}

/// Wrapper to handle authentication state
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool(AppConstants.isLoggedInKey) ?? false;
      
      if (isLoggedIn) {
        final userName = prefs.getString(AppConstants.userNameKey);
        if (userName != null && userName.isNotEmpty) {
          // Load user data immediately
          final userProvider = Provider.of<UserProvider>(context, listen: false);
          await userProvider.loadUserData();
          
          setState(() {
            _isLoggedIn = true;
            _isLoading = false;
          });
          return;
        }
      }
      
      setState(() {
        _isLoggedIn = false;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoggedIn = false;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF66BB6A),
          ),
        ),
      );
    }

    return _isLoggedIn ? const MapScreen() : const SimpleLoginScreen();
  }
}

/// Main screen wrapper for authenticated users
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MapScreen();
  }
}
