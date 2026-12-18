import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../providers.dart';
import '../theme/hn_theme.dart';
import 'sign_in_screen.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    if (auth.status != AuthStatus.authenticated || auth.user == null) return const SignInScreen();
    final user = auth.user!;
    return Scaffold(
      appBar: AppBar(title: const Text('Account', style: TextStyle(fontWeight: FontWeight.w900))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(child: Padding(padding: const EdgeInsets.all(20), child: Row(children: [
            CircleAvatar(radius: 30, backgroundColor: HnColors.primary.withValues(alpha: .16), child: Text(user.displayName.isEmpty ? 'H' : user.displayName[0].toUpperCase(), style: const TextStyle(fontSize: 22, color: HnColors.primary, fontWeight: FontWeight.w900))),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(user.displayName, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(user.email, style: const TextStyle(color: HnColors.muted))])),
          ]))),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _SummaryCard(label: 'Coins', value: '${user.walletBalance}', icon: Icons.toll_rounded)),
            const SizedBox(width: 12),
            Expanded(child: _SummaryCard(label: 'Audio access', value: user.audioSubscriptionActive ? 'Active' : 'Inactive', icon: Icons.headphones_rounded)),
          ]),
          if (user.isPublisher) ...[
            const SizedBox(height: 16),
            ListTile(tileColor: HnColors.surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)), leading: const Icon(Icons.edit_note_rounded, color: HnColors.primary), title: const Text('Publisher Studio', style: TextStyle(fontWeight: FontWeight.w800)), subtitle: const Text('Books, chapters, earnings and withdrawals'), trailing: const Icon(Icons.chevron_right_rounded)),
          ],
          const SizedBox(height: 24),
          OutlinedButton.icon(onPressed: () => ref.read(authControllerProvider.notifier).signOut(), icon: const Icon(Icons.logout_rounded), label: const Text('Sign out')),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: HnColors.gold), const SizedBox(height: 14), Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)), const SizedBox(height: 3), Text(label, style: const TextStyle(color: HnColors.muted))])));
}

