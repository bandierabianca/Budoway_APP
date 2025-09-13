import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_app_bar.dart';

enum HomeTab { dojo, eventi, sensei }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  HomeTab _selectedTab = HomeTab.dojo;
  int _bottomNavIndex = 0;

  final List<String> dojoList = ["Dojo A", "Dojo B", "Dojo C", "Dojo D"];

  void _showLogoutDialog(WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Conferma logout"),
        content: const Text("Sei sicuro di voler uscire dall'app?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("Annulla"),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              // Qui poi collegherai l’AuthService.logout()
              ref.read(authProvider.notifier).logout();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Logout effettuato")),
                );
              }
            },
            child: const Text("Conferma"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: "BudoWay",
        actions: [
          if (authState.status == AuthStatus.authenticated)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: "Logout",
              onPressed: () => _showLogoutDialog(ref),
            ),
        ],
      ),
      body: Column(
        children: [
          // 🔍 Search bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Cerca...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // 🔘 Segment buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: SegmentedButton<HomeTab>(
              segments: const [
                ButtonSegment(value: HomeTab.dojo, label: Text("Dojo")),
                ButtonSegment(value: HomeTab.eventi, label: Text("Eventi")),
                ButtonSegment(value: HomeTab.sensei, label: Text("Sensei")),
              ],
              selected: {_selectedTab},
              onSelectionChanged: (selection) {
                setState(() {
                  _selectedTab = selection.first;
                });
              },
            ),
          ),

          const SizedBox(height: 12),

          // 📋 Contenuto dinamico
          Expanded(child: _buildContent(authState.status)),
        ],
      ),

      // ⬇️ Bottom navigation bar
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: _bottomNavIndex,
        onTap: (index) {
          setState(() => _bottomNavIndex = index);

          if (index == 2) {
            // ⭐ Preferiti
            if (authState.status == AuthStatus.authenticated) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Vai ai tuoi preferiti")),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    "Funzione disponibile solo per utenti registrati",
                  ),
                ),
              );
            }
          }

          if (index == 3) {
            // 👤 Profilo/Login
            if (authState.status == AuthStatus.authenticated) {
              context.go('/profile'); // ✅ naviga al profilo
            } else {
              context.go('/welcome'); // ✅ se non loggato → welcome
            }
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "Libro"),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: "Preferiti"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profilo"),
        ],
      ),
    );
  }

  Widget _buildContent(AuthStatus status) {
    switch (_selectedTab) {
      case HomeTab.dojo:
        return ListView.builder(
          itemCount: dojoList.length,
          itemBuilder: (context, index) {
            final dojo = dojoList[index];
            return ListTile(
              title: Text(dojo),
              trailing: status == AuthStatus.authenticated
                  ? IconButton(
                      icon: const Icon(Icons.star_border),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("$dojo aggiunto ai preferiti"),
                          ),
                        );
                      },
                    )
                  : null,
            );
          },
        );

      case HomeTab.eventi:
        return const Center(child: Text("Lista eventi qui"));

      case HomeTab.sensei:
        return const Center(child: Text("Lista sensei qui"));
    }
  }
}
