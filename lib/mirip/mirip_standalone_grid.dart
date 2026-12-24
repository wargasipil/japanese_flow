import 'package:material_ui/material_ui.dart';

import 'mirip_text_kana.dart';

/// "Tanpa kembaran": the kana without a look-alike, five to a row; a tap
/// opens the kana's sheet.
class MiripStandaloneGrid extends StatelessWidget {
  const MiripStandaloneGrid({
    super.key,
    required this.kana,
    required this.katakana,
  });

  final List<String> kana;
  final bool katakana;

  static const _perRow = 5;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          children: [
            for (var i = 0; i < kana.length; i += _perRow)
              Row(
                children: [
                  for (var j = i; j < i + _perRow; j++)
                    Expanded(
                      child: j < kana.length
                          ? MiripTextKana(kana[j], katakana: katakana)
                          : const SizedBox(),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
