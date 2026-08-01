import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _decide());
  }

  Future<void> _decide() async {
    final auth = context.read<AuthViewModel>();
    await auth.checkAuthStatus();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(
      auth.isAuthenticated ? '/home' : '/login',
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.storefront_rounded, size: 72, color: Color(0xFF00897B)),
            SizedBox(height: 16),
            Text(
              'Thrift Nepal',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF00897B)),
            ),
            SizedBox(height: 24),
            CircularProgressIndicator(color: Color(0xFF00897B)),
          ],
        ),
      ),
    );
  }
}
