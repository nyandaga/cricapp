import 'package:material_ui/material_ui.dart';

/// Temporary screen used while a route is not yet implemented.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen(this.title, {super.key, this.details});

  final String title;
  final String? details;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            details == null ? title : '$title\n$details',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
