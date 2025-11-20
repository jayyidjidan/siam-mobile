import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'providers/auth_provider.dart';
import 'providers/siswa_provider.dart';
import 'providers/guru_provider.dart';
import 'providers/jadwal_provider.dart';
import 'providers/nilai_provider.dart';
import 'providers/pengumuman_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/guru/guru_dashboard_screen.dart';
import 'screens/siswa/siswa_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final fsService = FirestoreService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authService)..loadCurrentUser(),
        ),
        ChangeNotifierProvider(create: (_) => SiswaProvider(fsService)),
        ChangeNotifierProvider(create: (_) => GuruProvider(fsService)),
        ChangeNotifierProvider(create: (_) => JadwalProvider(fsService)),
        ChangeNotifierProvider(create: (_) => NilaiProvider(fsService)),
        ChangeNotifierProvider(create: (_) => PengumumanProvider(fsService)),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return MaterialApp(
            title: 'SIAK Sekolah',
            theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
            darkTheme: ThemeData.dark(),
            themeMode: ThemeMode.system,
            home: _buildHome(auth),
          );
        },
      ),
    );
  }

  Widget _buildHome(AuthProvider auth) {
    if (auth.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!auth.isLoggedIn) {
      return const LoginScreen();
    }

    final role = auth.user!.role;
    switch (role) {
      case 'admin':
        return const AdminDashboardScreen();
      case 'guru':
        return const GuruDashboardScreen();
      case 'siswa':
        return const SiswaDashboardScreen();
      default:
        return const LoginScreen();
    }
  }
}
