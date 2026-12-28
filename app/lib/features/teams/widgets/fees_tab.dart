import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/open_link.dart';
import '../../../data/models/fee_due.dart';
import '../../../data/models/team.dart';
import '../../../domain/fees.dart';
import '../../../domain/links.dart';
import '../../../domain/team_messages.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';

enum _Filter {
  due('Due'),
  paid('Paid'),
  all('All');

  const _Filter(this.label);
  final String label;
}

class FeesTab extends ConsumerStatefulWidget {
  const FeesTab({super.key, required this.team});

  final Team team;

  @override
  ConsumerState<FeesTab> createState() => _FeesTabState();
}

class _FeesTabState extends ConsumerState<FeesTab> {
  _Filter _filter = _Filter.due;

  @override
  Widget build(BuildContext context) {
    final team = widget.team;
    final canManage = team.canManage(ref.watch(sessionProvider).user?.id);
    return AsyncValueView(
      value: ref.watch(duesProvider(team.id)),
      onRetry: () => ref.invalidate(duesProvider(team.id)),
      data: (dues) {
        final shown = [
          for (final d in dues)
            if (_filter == _Filter.all || d.isPaid == (_filter == _Filter.paid))
              d
        ];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FeeSummary(totals: feeTotals(dues)),
            const SizedBox(height: 8),
            Text(
              team.upiId.isEmpty
                  ? 'No UPI ID yet. Add one under Edit team.'
                  : 'Fees are paid to ${team.upiId}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            if (canManage)
              OutlinedButton.icon(
                key: const Key('raise-fee'),
                onPressed: () => context.push(AppRoutes.feeNew(team.id)),
                icon: const Icon(Icons.currency_rupee),
                label: const Text('Raise a fee'),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final f in _Filter.values)
                  ChoiceChip(
                    key: Key('fee-filter-${f.name}'),
                    label: Text(f.label),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (shown.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Nothing in this list.'),
              ),
            for (final d in shown)
              _DueCard(team: team, due: d, canManage: canManage),
          ],
        );
      },
    );
  }
}

class FeeSummary extends StatelessWidget {
  const FeeSummary({super.key, required this.totals});

  final FeeTotals totals;

  @override
  Widget build(BuildContext context) {
    Widget figure(String label, int paise, Color color) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(formatPaise(paise),
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(color: color)),
            ],
          ),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            figure('Collected', totals.collectedPaise, AppColors.green),
            figure('Outstanding', totals.outstandingPaise, AppColors.red),
          ],
        ),
      ),
    );
  }
}

class _DueCard extends ConsumerWidget {
  const _DueCard(
      {required this.team, required this.due, required this.canManage});

  final Team team;
  final FeeDue due;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isMe = ref.watch(sessionProvider).user?.id == due.playerId;
    final member = team.memberById(due.playerId);
    final phone = member?.phone ?? '';
    final paidOn = due.paidOn;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                      isMe ? '${due.playerName} (you)' : due.playerName,
                      style: theme.textTheme.titleSmall),
                ),
                Text(formatPaise(due.amountPaise),
                    style: theme.textTheme.titleMedium),
              ],
            ),
            Text(
                paidOn == null
                    ? due.description
                    : '${due.description} · Paid ${formatDay(paidOn)}',
                style: theme.textTheme.bodySmall),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                if (paidOn == null && isMe && team.upiId.isNotEmpty)
                  TextButton(
                    key: Key('pay-${due.id}'),
                    onPressed: () => openLink(
                      context,
                      ref,
                      upiPayUri(
                        upiId: team.upiId,
                        payeeName: team.upiPayeeName,
                        amountPaise: due.amountPaise,
                        note: due.description,
                        reference: due.id,
                      ),
                      fallbackText: team.upiId,
                      failure: 'No UPI app found. UPI ID copied.',
                    ),
                    child: const Text('Pay'),
                  ),
                if (paidOn == null && canManage && !isMe && phone.isNotEmpty)
                  TextButton(
                    key: Key('remind-${due.id}'),
                    onPressed: () {
                      final message = feeReminderMessage(team, due);
                      openLink(
                          context, ref, whatsAppUri(message, phone: phone),
                          fallbackText: message);
                    },
                    child: const Text('Remind'),
                  ),
                if (canManage)
                  TextButton(
                    key: Key('${paidOn == null ? 'paid' : 'undo'}-${due.id}'),
                    onPressed: () => ref
                        .read(appActionsProvider)
                        .setDuePaid(due.id, paid: paidOn == null),
                    child: Text(paidOn == null ? 'Mark paid' : 'Undo'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
