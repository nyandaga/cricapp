import 'package:material_ui/material_ui.dart';

/// Colours a team can pick, besides the one taken from its logo.
const teamColourChoices = [
  0xFF135C30,
  0xFF0F6E6E,
  0xFF253A6C,
  0xFF1565C0,
  0xFF5B2A86,
  0xFF7A1F2B,
  0xFFC9302D,
  0xFFE8682C,
  0xFFE1A035,
  0xFFF1E5CC,
  0xFF1D1D1F,
];

class ColourRow extends StatelessWidget {
  const ColourRow({
    super.key,
    required this.name,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String name;
  final String label;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final choices = {selected, ...teamColourChoices}.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < choices.length; i++)
              InkWell(
                key: Key('$name-$i'),
                customBorder: const CircleBorder(),
                onTap: () => onSelected(choices[i]),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Color(choices[i]),
                  child: choices[i] == selected
                      ? Icon(Icons.check,
                          size: 18,
                          color: ThemeData.estimateBrightnessForColor(
                                      Color(choices[i])) ==
                                  Brightness.dark
                              ? Colors.white
                              : Colors.black)
                      : null,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
