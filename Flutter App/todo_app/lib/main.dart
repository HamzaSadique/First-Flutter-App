import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/todo_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/theme.dart';

void main() {
  // runApp starts the Flutter app
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider allows multiple providers for state management
    return MultiProvider(
      providers: [
        // AuthProvider - manages user authentication state
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // TodoProvider - manages todos CRUD operations
        ChangeNotifierProvider(create: (_) => TodoProvider()),
      ],
      child: MaterialApp(
        title: 'Todo App',
        debugShowCheckedModeBanner: false, // Removes debug banner
        theme: AppTheme.lightTheme, // Custom theme
        home: const SplashScreen(), // First screen to show
      ),
    );
  }
}