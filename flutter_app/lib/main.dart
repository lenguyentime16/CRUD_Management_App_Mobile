import 'package:flutter/material.dart';
import 'package:crud_mobile/screens/splash_screen.dart';
import 'package:crud_mobile/screens/login_screen.dart';
import 'package:crud_mobile/screens/signup_screen.dart';
import 'package:crud_mobile/screens/home_screen.dart';
import 'package:crud_mobile/screens/add_edit_user_screen.dart';
import 'package:crud_mobile/screens/user_detail_screen.dart';
import 'package:crud_mobile/screens/settings_screen.dart';
import 'package:crud_mobile/screens/products_list_screen.dart';
import 'package:crud_mobile/screens/add_edit_product_screen.dart';
import 'package:crud_mobile/screens/product_detail_screen.dart';
import 'package:crud_mobile/models/user.dart';
import 'package:crud_mobile/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignUpScreen(),
        '/home': (context) => const HomeScreen(),
        '/add-edit-user': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as String?;
          return AddEditUserScreen(userId: args);
        },
        '/user-detail': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as String;
          return UserDetailScreen(userId: args);
        },
        '/settings': (context) {
          final user = ModalRoute.of(context)?.settings.arguments as User;
          return SettingsScreen(user: user);
        },
        '/products': (context) => const ProductsListScreen(),
        '/product-detail': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as String;
          return ProductDetailScreen(productId: args);
        },
        '/add-edit-product': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as String?;
          return AddEditProductScreen(productId: args);
        },
      },
    );
  }
}
