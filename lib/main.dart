import 'package:flutter/material.dart';

import 'app_state.dart';
import 'screens/login_screen.dart';
import 'screens/users_screen.dart';
import 'screens/settings_screen.dart';

final appState = AppState();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await appState.initialize();
  runApp(const CollegioApp());
}

class CollegioApp extends StatelessWidget {
  const CollegioApp({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: appState,
    builder: (context, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Collegio S.A.M.Z.',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: appState.themeMode,
      home: appState.user == null ? const LoginScreen() : const HomeScreen(),
    ),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('COLLEGIO S.A.M.Z.'),
      backgroundColor: Colors.indigo,
      foregroundColor: Colors.white,
      actions: [
        IconButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
          icon: const Icon(Icons.settings),
        ),
      ],
    ),
    body: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, ${appState.user?.name ?? ''}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            'Student Management System • ${appState.user?.role.toUpperCase() ?? ''}',
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: const Icon(Icons.people, size: 38, color: Colors.indigo),
              title: const Text('Students'),
              subtitle: const Text('Register and manage students'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserScreen()),
              ),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.settings,
                size: 38,
                color: Colors.indigo,
              ),
              title: const Text('Settings'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
