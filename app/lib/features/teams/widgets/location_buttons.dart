import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/open_link.dart';
import '../../../domain/links.dart';
import '../../../domain/team_messages.dart';

/// "Directions" and "Share location" for a venue.
class LocationButtons extends ConsumerWidget {
  const LocationButtons({
    super.key,
    required this.name,
    required this.address,
    required this.mapLink,
    required this.keySuffix,
  });

  final String name;
  final String address;
  final String mapLink;
  final String keySuffix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final directions = directionsUri(
        mapLink: mapLink,
        place: [name, address].where((s) => s.isNotEmpty).join(', '));
    return Wrap(
      spacing: 8,
      children: [
        TextButton.icon(
          key: Key('directions-$keySuffix'),
          onPressed: () => openLink(context, ref, directions,
              fallbackText: directions.toString()),
          icon: const Icon(Icons.directions),
          label: const Text('Directions'),
        ),
        TextButton.icon(
          key: Key('share-location-$keySuffix'),
          onPressed: () {
            final message =
                locationMessage(name, address, directions.toString());
            openLink(context, ref, whatsAppUri(message),
                fallbackText: message);
          },
          icon: const Icon(Icons.share_location),
          label: const Text('Share location'),
        ),
      ],
    );
  }
}
