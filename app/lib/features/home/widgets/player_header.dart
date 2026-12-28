import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/picture.dart';
import '../../../data/models/player_profile.dart';
import '../../../data/models/team.dart';

/// Photo and details on the primary team's colours.
class PlayerHeader extends StatelessWidget {
  const PlayerHeader({super.key, required this.profile, this.team});

  final PlayerProfile profile;
  final Team? team;

  @override
  Widget build(BuildContext context) {
    final colour = Color(team?.colour ?? Team.defaultColour);
    final accent = Color(team?.accent ?? Team.defaultAccent);
    final on = ThemeData.estimateBrightnessForColor(colour) == Brightness.dark
        ? Colors.white
        : Colors.black;
    final text = Theme.of(context).textTheme;
    final small = text.bodySmall?.copyWith(color: on);
    return Container(
      key: const Key('player-header'),
      decoration: BoxDecoration(
        color: colour,
        border: Border(bottom: BorderSide(color: accent, width: 5)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            child: RoundPicture(
                path: profile.photoPath, fallback: profile.name, radius: 40),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name,
                    key: const Key('player-name'),
                    style: text.titleLarge
                        ?.copyWith(color: on, fontWeight: FontWeight.w800)),
                Text(
                    [
                      if (profile.age != null) '${profile.age} years',
                      profile.role.label,
                    ].join(' · '),
                    style: small),
                Text(
                    [
                      profile.battingStyle,
                      if (profile.bowlingStyle.isNotEmpty) profile.bowlingStyle,
                    ].join(' · '),
                    style: small),
                if (team != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        if (team!.logoPath != null) ...[
                          RoundPicture(
                              path: team!.logoPath,
                              fallback: team!.name,
                              radius: 10),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(team!.name,
                              style: small?.copyWith(
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            key: const Key('edit-profile'),
            tooltip: 'Edit my details',
            color: on,
            onPressed: () => context.go(AppRoutes.homeDetails),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
    );
  }
}
