import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/app_user.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/booking_draft_provider.dart';
import '../../../providers/session_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).user;
    final theme = Theme.of(context);
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.primary,
                child: Text(user.name.characters.first,
                    style: const TextStyle(fontSize: 28, color: Colors.white)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: theme.textTheme.titleLarge),
                    Text('+91 ${user.phone}', style: theme.textTheme.bodyMedium),
                    Text(user.role == UserRole.owner ? 'Ground owner' : 'Player',
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  key: const Key('profile-details'),
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('My details'),
                  subtitle: const Text('Photo, age, role, primary team'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.profileEdit),
                ),
                const Divider(height: 1),
                ListTile(
                  key: const Key('profile-preferences'),
                  leading: const Icon(Icons.tune),
                  title: const Text('Preferences'),
                  subtitle: const Text('Ball type, time, budget, areas'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.preferences),
                ),
                const Divider(height: 1),
                ListTile(
                  key: const Key('profile-help'),
                  leading: const Icon(Icons.help_outline),
                  title: const Text('Help & support'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.help),
                ),
                if (user.role == UserRole.owner) ...[
                  const Divider(height: 1),
                  ListTile(
                    key: const Key('profile-switch-owner'),
                    leading: const Icon(Icons.storefront_outlined),
                    title: const Text('Switch to Owner mode'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        ref.read(sessionProvider.notifier).setMode(AppMode.owner),
                  ),
                ],
              ],
            ),
          ),
          const SectionHeader('Demo tools (prototype)'),
          Card(
            child: ListTile(
              key: const Key('demo-switch-owner'),
              leading: const Icon(Icons.swap_horiz),
              title: const Text('Switch to Owner mode'),
              subtitle: const Text('Try the ground owner app as Greenfield'),
              onTap: () =>
                  ref.read(sessionProvider.notifier).setMode(AppMode.owner),
            ),
          ),
          Card(
            child: ListTile(
              key: const Key('reset-data'),
              leading: const Icon(Icons.restart_alt),
              title: const Text('Reset demo data'),
              subtitle: const Text('Erase everything saved on this phone'),
              onTap: () => _confirmReset(context, ref),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            key: const Key('logout'),
            onPressed: () {
              ref.invalidate(bookingDraftProvider);
              ref.read(sessionProvider.notifier).logout();
            },
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text('CricNation prototype v1.0',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.outline)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
            'Your details, teams, matches, scores and bookings on this phone '
            'are erased. This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Keep')),
          TextButton(
              key: const Key('confirm-reset'),
              onPressed: () => Navigator.of(ctx).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.red),
              child: const Text('Erase')),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    await ref.read(appActionsProvider).resetData();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demo data restored.')));
    }
  }
}
