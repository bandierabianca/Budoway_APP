import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

class CustomAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;

  const CustomAppBar({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    // Testo dinamico a destra
    Widget? rightText;
    if (authState.status == AuthStatus.guest) {
      rightText = const Text(
        "Guest",
        style: TextStyle(fontStyle: FontStyle.italic, fontSize: 14),
      );
    } else if (authState.status == AuthStatus.authenticated &&
        authState.userName != null) {
      rightText = Text(
        "Ciao, ${authState.userName!}",
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      );
    }

    return AppBar(
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          Image.asset("assets/images/logo.png", height: 40),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: [
        if (rightText != null)
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(child: rightText),
          ),
        if (actions != null) ...actions!,
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
