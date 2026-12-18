import 'package:flutter/material.dart';

import 'placeholder_screen.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) => const PlaceholderScreen(
        icon: Icons.account_balance_wallet_rounded,
        title: 'Wallet',
        description: 'Coin balance, Flutterwave payments and transaction history will live here.',
      );
}

