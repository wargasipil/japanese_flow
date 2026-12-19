import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'app_shell.dart';
import 'home_path_step.dart';
import 'kana_page.dart';
import 'l10n/app_localizations.dart';

const _ja = Locale('ja');

/// The home page: the brand line, one main action and the learning path.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      children: [
        const _BrandMark(),
        const SizedBox(height: 16),
        Text(
          l.homeTagline,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 28,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l.homeIntro,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 15,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => AppShell.open(context, 'hiragana'),
          icon: const Icon(LucideIcons.play, size: 18),
          label: Text(l.homeStart),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 32),
        Semantics(
          header: true,
          child: Text(
            l.homePath.toUpperCase(),
            semanticsLabel: l.homePath,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              HomePathStep(
                step: 1,
                icon: const KanaIcon('あ'),
                title: l.navHiragana,
                text: l.pathHiraganaText,
                onTap: () => AppShell.open(context, 'hiragana'),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              HomePathStep(
                step: 2,
                icon: const KanaIcon('ア'),
                title: l.navKatakana,
                text: l.pathKatakanaText,
                onTap: () => AppShell.open(context, 'katakana'),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              HomePathStep(
                step: 3,
                icon: const Icon(LucideIcons.messagesSquare),
                title: l.pathWords,
                text: l.pathWordsText,
              ),
              Divider(height: 1, color: colors.outlineVariant),
              HomePathStep(
                step: 4,
                icon: const Icon(LucideIcons.languages),
                title: l.pathKanji,
                text: l.pathKanjiText,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The app icon's idea in small: the fire kanji 火, white on dark indigo.
class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ExcludeSemantics(
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF1E1B4B),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            '火',
            locale: _ja,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              height: 1,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
