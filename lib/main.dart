import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/di/injection_container.dart';
import 'features/auth/viewmodels/auth_viewmodel.dart';
import 'features/cart/viewmodels/cart_viewmodel.dart';
import 'features/item/viewmodels/item_viewmodel.dart';
import 'features/order/viewmodels/order_viewmodel.dart';
import 'features/preferences/viewmodels/preferences_viewmodel.dart';
import 'routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDependencies();
  runApp(const ThriftNepalApp());
}

class ThriftNepalApp extends StatelessWidget {
  const ThriftNepalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => sl<AuthViewModel>()),
        ChangeNotifierProvider(create: (_) => sl<ItemViewModel>()),
        ChangeNotifierProvider(create: (_) => sl<OrderViewModel>()),
        ChangeNotifierProvider(create: (_) => sl<CartViewModel>()),
        ChangeNotifierProvider(create: (_) => sl<PreferencesViewModel>()),
      ],
      child: Consumer<PreferencesViewModel>(
        builder: (context, prefs, _) => MaterialApp(
          title: 'Thrift Nepal',
          debugShowCheckedModeBanner: false,
          initialRoute: '/',
          routes: appRoutes,
          themeMode: prefs.themeMode,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00897B)),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF00897B),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
        ),
      ),
    );
  }
}
