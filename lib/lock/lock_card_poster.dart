import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'lock_card.dart';

const _ja = Locale('ja');

/// Poster + kata: a huge faint kana behind, the kana and romaji at the
/// bottom left, and one example word with its meaning in the app's language
/// (mockup jf_lock_alts_1, style 5).
class PosterLockCard extends StatelessWidget {
  const PosterLockCard({super.key, required this.data, required this.u});

  final LockCardData data;
  final double u;

  @override
  Widget build(BuildContext context) {
    final word = data.word;
    final note = word?.note(data.languageCode);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [LockColors.posterTop, LockColors.posterBottom],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            top: 190 * u,
            left: 80 * u,
            child: Text(
              data.kana,
              locale: _ja,
              softWrap: false,
              maxLines: 1,
              overflow: TextOverflow.visible,
              style: TextStyle(
                color: LockColors.faint,
                fontSize: 460 * u,
                height: 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Positioned(
            left: 30 * u,
            right: 30 * u,
            top: 420 * u,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        data.kana,
                        locale: _ja,
                        maxLines: 1,
                        style: TextStyle(
                          color: LockColors.kana,
                          fontSize: 96 * u,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 14 * u),
                    Text(
                      data.romaji,
                      style: TextStyle(
                        color: LockColors.soft,
                        fontSize: 26 * u,
                        letterSpacing: 2 * u,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18 * u),
                Container(height: 1, color: LockColors.line),
                SizedBox(height: 18 * u),
                if (word != null) ...[
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: word.word,
                          locale: _ja,
                          style: TextStyle(
                            color: LockColors.kana,
                            fontSize: 28 * u,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text: '  ${word.reading}',
                          style: TextStyle(
                            color: LockColors.soft,
                            fontSize: 18 * u,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 6 * u),
                  Text(
                    word.meaning(data.languageCode),
                    style: TextStyle(
                      color: LockColors.accent,
                      fontSize: 18 * u,
                    ),
                  ),
                  if (note != null) ...[
                    SizedBox(height: 6 * u),
                    Text(
                      note,
                      style: TextStyle(
                        color: LockColors.romaji,
                        fontSize: 15 * u,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
