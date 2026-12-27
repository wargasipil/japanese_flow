import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'n5_progress.dart';
import 'n5_settings.dart';

const _ja = Locale('ja');

/// The three card choices of the deck page: Tulisan di depan (Kana /
/// Kanji), Arah (Jepang -> Arti / Arti -> Jepang), Urutan (Belum dulu /
/// Acak). Each is remembered.
class N5OptionsCard extends StatelessWidget {
  const N5OptionsCard({super.key, required this.settings});

  final N5Settings settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Choice<N5Front>(
              id: 'n5-front',
              label: l.n5Front,
              value: settings.front,
              onChanged: (v) => settings.front = v,
              options: [
                (N5Front.kana, 'かな', l.n5FrontKana),
                (N5Front.kanji, '漢字', l.n5FrontKanji),
              ],
            ),
            const SizedBox(height: 14),
            _Choice<N5Direction>(
              id: 'n5-direction',
              label: l.n5Direction,
              value: settings.direction,
              onChanged: (v) => settings.direction = v,
              options: [
                (N5Direction.toMeaning, null, l.n5DirToMeaning),
                (N5Direction.toJapanese, null, l.n5DirToJapanese),
              ],
            ),
            const SizedBox(height: 14),
            _Choice<N5Order>(
              id: 'n5-order',
              label: l.n5Order,
              value: settings.order,
              onChanged: (v) => settings.order = v,
              options: [
                (N5Order.notYetFirst, null, l.n5OrderNotYetFirst),
                (N5Order.shuffle, null, l.n5OrderShuffle),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Choice<T extends Enum> extends StatelessWidget {
  const _Choice({
    super.key,
    required this.id,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.options,
  });

  final String id;
  final String label;
  final T value;
  final ValueChanged<T> onChanged;

  /// (value, Japanese prefix or null, label).
  final List<(T, String?, String)> options;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        SegmentedButton<T>(
          key: ValueKey(id),
          expandedInsets: EdgeInsets.zero,
          showSelectedIcon: false,
          segments: [
            for (final (v, ja, text) in options)
              ButtonSegment(
                value: v,
                label: Text.rich(
                  key: ValueKey('$id-${v.name}'),
                  TextSpan(
                    children: [
                      if (ja != null)
                        TextSpan(
                          text: '$ja  ',
                          locale: _ja,
                          style: const TextStyle(fontSize: 12),
                        ),
                      TextSpan(text: text),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          selected: {value},
          onSelectionChanged: (s) => onChanged(s.single),
        ),
      ],
    );
  }
}
