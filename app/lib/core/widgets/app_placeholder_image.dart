import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Stand-in for ground photos and team logos (the prototype has no network
/// images): a coloured gradient with a cricket icon and the name.
class AppPlaceholderImage extends StatelessWidget {
  const AppPlaceholderImage({
    super.key,
    required this.name,
    this.height = 140,
    this.width = double.infinity,
    this.borderRadius = 16,
    this.showName = true,
    this.iconSize = 40,
  });

  final String name;
  final double height;
  final double width;
  final double borderRadius;
  final bool showName;
  final double iconSize;

  static const _palettes = [
    [AppColors.header, AppColors.primary],
    [AppColors.primary, Color(0xFF338946)],
    [Color(0xFF183E27), AppColors.green],
    [Color(0xFF6B4A1F), Color(0xFFA8844C)],
    [AppColors.blue, Color(0xFF3D5A99)],
    [Color(0xFF7F1D1D), AppColors.red],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _palettes[name.hashCode.abs() % _palettes.length];
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -8,
              bottom: -8,
              child: Icon(Icons.sports_cricket,
                  size: iconSize * 2.2, color: Colors.white.withValues(alpha: 0.12)),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.sports_cricket, size: iconSize, color: Colors.white),
                  if (showName && height >= 100) ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
