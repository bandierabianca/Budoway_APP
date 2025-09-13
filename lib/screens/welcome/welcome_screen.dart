import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  String selectedMartialArt = "Judo";

  final List<String> martialArts = ["Judo", "Karate", "Kungfu"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/images/logo.png', width: 240, height: 240),
              const SizedBox(height: 16),
              /* const Text(
                "MyBudoWay",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ), */
              const SizedBox(height: 24),
              DropdownButton<String>(
                value: selectedMartialArt,
                items: martialArts
                    .map(
                      (art) => DropdownMenuItem(value: art, child: Text(art)),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedMartialArt = value!;
                  });
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                child: const Text("Entra come guest"),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.go('/login'),
                child: const Text("Login"),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () => context.go('/register'),
                child: const Text(
                  "Se non sei registrato Clicca Qui",
                  style: TextStyle(
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
