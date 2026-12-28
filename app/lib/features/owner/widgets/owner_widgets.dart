import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/owner_stats.dart';

Color ownerSlotColor(OwnerSlotState s) => switch (s) {
      OwnerSlotState.free => AppColors.green,
      OwnerSlotState.booked => AppColors.blue,
      OwnerSlotState.blocked => AppColors.grey,
      OwnerSlotState.pastFree => AppColors.grey,
    };

String ownerSlotLabel(OwnerSlotState s) => switch (s) {
      OwnerSlotState.free => 'Free',
      OwnerSlotState.booked => 'Booked',
      OwnerSlotState.blocked => 'Blocked',
      OwnerSlotState.pastFree => 'Past',
    };

/// Free / Booked / Blocked legend.
class SlotLegend extends StatelessWidget {
  const SlotLegend({super.key});

  @override
  Widget build(BuildContext context) {
    Widget dot(Color c, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        );
    return Wrap(
      spacing: 16,
      children: [
        dot(AppColors.green, 'Free'),
        dot(AppColors.blue, 'Booked'),
        dot(AppColors.grey, 'Blocked'),
      ],
    );
  }
}

class KpiTile extends StatelessWidget {
  const KpiTile({super.key, required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  style: theme.textTheme.titleLarge?.copyWith(color: AppColors.primary)),
            ),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet with a single rupee amount field. Returns rupees or null.
Future<int?> showAmountSheet(
  BuildContext context, {
  required String title,
  required int initialRupees,
  String? hint,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AmountSheet(title: title, initialRupees: initialRupees, hint: hint),
  );
}

class _AmountSheet extends StatefulWidget {
  const _AmountSheet({required this.title, required this.initialRupees, this.hint});

  final String title;
  final int initialRupees;
  final String? hint;

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
  late final TextEditingController _controller =
      TextEditingController(text: '${widget.initialRupees}');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
            if (widget.hint != null) ...[
              const SizedBox(height: 4),
              Text(widget.hint!, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 16),
            TextField(
              key: const Key('amount-field'),
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(prefixText: '₹ '),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('amount-save'),
              onPressed: () {
                final v = int.tryParse(_controller.text.trim());
                if (v == null || v < 0) return;
                Navigator.of(context).pop(v);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet with free text. Returns the text or null.
Future<String?> showTextSheet(
  BuildContext context, {
  required String title,
  required String initial,
  int maxLines = 1,
  String label = '',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) =>
        _TextSheet(title: title, initial: initial, maxLines: maxLines, label: label),
  );
}

class _TextSheet extends StatefulWidget {
  const _TextSheet({
    required this.title,
    required this.initial,
    required this.maxLines,
    required this.label,
  });

  final String title;
  final String initial;
  final int maxLines;
  final String label;

  @override
  State<_TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends State<_TextSheet> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              key: const Key('text-field'),
              controller: _controller,
              maxLines: widget.maxLines,
              decoration: InputDecoration(labelText: widget.label),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('text-save'),
              onPressed: () {
                final v = _controller.text.trim();
                if (v.isEmpty) return;
                Navigator.of(context).pop(v);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the owner chose for a free session.
class SlotAction {
  const SlotAction(this.choice, this.reason);

  /// 'offline', 'block' or 'day'.
  final String choice;
  final String reason;
}

class SlotActionSheet extends StatefulWidget {
  const SlotActionSheet({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  State<SlotActionSheet> createState() => _SlotActionSheetState();
}

class _SlotActionSheetState extends State<SlotActionSheet> {
  final _reason = TextEditingController(text: 'Maintenance');

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _pick(String choice) {
    final text = _reason.text.trim();
    Navigator.of(context).pop(SlotAction(choice, text.isEmpty ? 'Blocked by owner' : text));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title, style: theme.textTheme.titleLarge),
              Text(widget.subtitle, style: theme.textTheme.bodySmall),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('slot-add-offline'),
                onPressed: () => _pick('offline'),
                icon: const Icon(Icons.add),
                label: const Text('Add offline booking'),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('block-reason'),
                controller: _reason,
                decoration: const InputDecoration(labelText: 'Reason for blocking'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('slot-block'),
                onPressed: () => _pick('block'),
                icon: const Icon(Icons.block),
                label: const Text('Block this session'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('slot-block-day'),
                onPressed: () => _pick('day'),
                icon: const Icon(Icons.event_busy),
                label: const Text('Block the whole day'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
