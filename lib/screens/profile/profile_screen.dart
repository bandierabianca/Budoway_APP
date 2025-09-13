import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../services/auth_service.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String? _selectedSport;

  final List<String> sports = ["Judo", "Karate", "Kungfu"];

  void _handleProfileAction(String action) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Hai cliccato su $action")));
  }

  Future<void> _logout(WidgetRef ref) async {
    final authService = AuthService();
    final success = await authService.logout();
    if (success) {
      ref.read(authProvider.notifier).logout();
      if (mounted) {
        context.go('/welcome');
      }
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Errore durante il logout")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    // 🔐 Se non loggato → vai a WelcomeScreen
    if (authState.status != AuthStatus.authenticated) {
      Future.microtask(() => context.go('/welcome'));
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: const CustomAppBar(title: "Profilo"),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 📷 Immagine profilo
              const CircleAvatar(
                radius: 50,
                backgroundImage: AssetImage(
                  "assets/images/profile_placeholder.png",
                ),
              ),
              const SizedBox(height: 16),

              // 👤 Nome e Cognome
              Text(
                authState.userName ?? "Nome Cognome",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // 📧 Email
              Text(
                "email@dominio.com", // TODO: recuperare da API utente
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 20),

              // 🥋 Dropdown sport
              DropdownButtonFormField<String>(
                value: _selectedSport,
                items: sports
                    .map(
                      (sport) =>
                          DropdownMenuItem(value: sport, child: Text(sport)),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedSport = value;
                  });
                },
                decoration: InputDecoration(
                  labelText: "Seleziona il tuo sport",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // 🔘 Pulsanti aree profilo
              ElevatedButton(
                onPressed: () => _handleProfileAction("Dati personali"),
                child: const Text("Dati personali"),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _handleProfileAction("Notifiche"),
                child: const Text("Notifiche"),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _handleProfileAction("Lingue"),
                child: const Text("Lingue"),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _handleProfileAction("Cronologia"),
                child: const Text("Cronologia"),
              ),
              const SizedBox(height: 12),

              // 🚪 Logout
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => _logout(ref),
                child: const Text("Esci"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
