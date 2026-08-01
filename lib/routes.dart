import 'package:flutter/material.dart';
import 'features/auth/views/pages/login_page.dart';
import 'features/auth/views/pages/register_page.dart';
import 'features/auth/views/pages/splash_page.dart';
import 'features/cart/views/pages/cart_page.dart';
import 'features/item/views/pages/add_edit_item_page.dart';
import 'features/item/views/pages/my_listings_page.dart';
import 'features/order/views/pages/my_orders_page.dart';
import 'main_navigation.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/': (context) => const SplashPage(),
  '/login': (context) => const LoginPage(),
  '/register': (context) => const RegisterPage(),
  '/home': (context) => const MainNavigation(),
  '/cart': (context) => const CartPage(),
  '/orders': (context) => const MyOrdersPage(),
  '/my-listings': (context) => const MyListingsPage(),
  '/add-item': (context) => const AddEditItemPage(),
};
