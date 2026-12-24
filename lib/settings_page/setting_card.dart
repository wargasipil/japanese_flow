import 'package:material_ui/material_ui.dart';

/// A card with a title over one control (the Tema and Bahasa pages).
class SettingCard extends StatelessWidget {
  const SettingCard({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [Text(title), child],
        ),
      ),
    );
  }
}
