import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../item/viewmodels/item_viewmodel.dart';
import '../../../preferences/viewmodels/preferences_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to log in again to continue.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Log out')),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AuthViewModel>().logout();
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUser;
    final prefs = context.watch<PreferencesViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color(0xFF00897B),
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: const TextStyle(fontSize: 32, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(user.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                Center(
                  child: Text(user.email, style: const TextStyle(color: Colors.grey)),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Chip(label: Text(user.role.toUpperCase())),
                ),
                const SizedBox(height: 24),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.list_alt_outlined, color: Color(0xFF00897B)),
                    title: const Text('My Listings'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).pushNamed('/my-listings'),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.receipt_long_outlined, color: Color(0xFF00897B)),
                    title: const Text('My Orders'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).pushNamed('/orders'),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.add_box_outlined, color: Color(0xFF00897B)),
                    title: const Text('Sell an Item'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final created = await Navigator.of(context).pushNamed('/add-item');
                      if (created == true && context.mounted) {
                        context.read<ItemViewModel>().loadItems();
                      }
                    },
                  ),
                ),
                Card(
                  child: SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_outlined, color: Color(0xFF00897B)),
                    title: const Text('Dark Mode'),
                    value: prefs.themeMode == ThemeMode.dark,
                    onChanged: (_) => prefs.toggleTheme(),
                  ),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => _confirmLogout(context),
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Log Out', style: TextStyle(color: Colors.red)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ],
            ),
    );
  }
}
