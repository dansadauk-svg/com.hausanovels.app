import 'package:flutter/material.dart';

import 'placeholder_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) => const PlaceholderScreen(
        icon: Icons.person_rounded,
        title: 'Account',
        description: 'PIN login, profile, subscriptions and publisher tools will appear here.',
      );
}

