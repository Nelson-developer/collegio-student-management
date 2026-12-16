import 'package:flutter/material.dart';

import '../main.dart';
import '../utils/error_handler.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final current = TextEditingController(), next = TextEditingController();
  bool changing = false;
  @override
  void dispose() {
    current.dispose();
    next.dispose();
    super.dispose();
  }

  Future<void> changePassword() async {
    if (current.text.isEmpty || next.text.length < 8) {
      ErrorHandler.showError(
        context,
        Exception(
          'Enter current password and a new password of at least 8 characters',
        ),
      );
      return;
    }
    setState(() => changing = true);
    try {
      await appState.api.changePassword(current.text, next.text);
      current.clear();
      next.clear();
      if (mounted) {
        ErrorHandler.showSuccess(context, 'Password changed successfully');
      }
    } catch (e) {
      if (mounted) ErrorHandler.showError(context, e);
    } finally {
      if (mounted) setState(() => changing = false);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: appState,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.account_circle),
            title: Text(appState.user?.name ?? ''),
            subtitle: Text(
              '${appState.user?.email ?? ''} • ${appState.user?.role ?? ''}',
            ),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Dark mode'),
            secondary: const Icon(Icons.dark_mode),
            value: appState.themeMode == ThemeMode.dark,
            onChanged: appState.setDark,
          ),
          const Divider(),
          Text(
            'Change password',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          TextField(
            controller: current,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Current password',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: next,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'New password (8+ characters)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: changing ? null : changePassword,
            child: changing
                ? const CircularProgressIndicator()
                : const Text('CHANGE PASSWORD'),
          ),
          if (appState.user?.role == 'admin') ...[
            const Divider(),
            const Text(
              'Staff accounts are created by the administrator through the secured POST /staff API.',
            ),
          ],
          const Divider(),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Collegio S.A.M.Z.'),
            subtitle: Text('Student Management System'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              await appState.logout();
              if (context.mounted) {
                Navigator.popUntil(context, (r) => r.isFirst);
              }
            },
            icon: const Icon(Icons.logout),
            label: const Text('LOG OUT'),
          ),
        ],
      ),
    ),
  );
}
