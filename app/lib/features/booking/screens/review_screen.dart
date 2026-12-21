import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/dates.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/rating_stars.dart';
import '../../../data/repositories/exceptions.dart';
import '../../../providers/actions_provider.dart';
import '../../../providers/data_providers.dart';
import '../../../providers/session_provider.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  int _rating = 0;
  final _comment = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      setState(() => _error = 'Please choose a star rating');
      return;
    }
    final user = ref.read(sessionProvider).user!;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(appActionsProvider).addReview(
            bookingId: widget.bookingId,
            userId: user.id,
            userName: user.name,
            rating: _rating,
            comment: _comment.text.trim(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Thanks for your review!')));
      context.pop();
    } on RuleViolationException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = ref.watch(bookingProvider(widget.bookingId));
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Rate ground')),
      body: AsyncValueView(
        value: booking,
        onRetry: () => ref.invalidate(bookingProvider(widget.bookingId)),
        data: (b) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(b.groundName, style: theme.textTheme.titleLarge),
            Text('${formatDay(b.date)} · ${b.sessionName}', style: theme.textTheme.bodySmall),
            const SizedBox(height: 24),
            Text('How was your experience?', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            RatingInput(value: _rating, onChanged: (v) => setState(() => _rating = v)),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(_error!, style: TextStyle(color: theme.colorScheme.secondary)),
              ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('review-comment'),
              controller: _comment,
              maxLines: 4,
              maxLength: 300,
              decoration: const InputDecoration(
                hintText: 'Pitch, outfield, facilities… (optional)',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('submit-review'),
              onPressed: _busy ? null : _submit,
              child: const Text('Submit review'),
            ),
          ],
        ),
      ),
    );
  }
}
