import 'package:material_ui/material_ui.dart';

import '../../../core/config/business_config.dart';

/// Help & support (shared by player Profile and owner Ground screens).
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Help & support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('We are here to help', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text('Support is available every day, 8 AM to 10 PM.',
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text(BusinessConfig.supportPhone),
                  subtitle: const Text('Call or WhatsApp'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: const Text(BusinessConfig.supportEmail),
                  subtitle: const Text('We reply within a day'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Prototype note: these contact details are placeholders.',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.outline)),
        ],
      ),
    );
  }
}
