import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import 'glass.dart';
import 'share_card_sheet.dart';

/// Shows one dua, hadith or Name in full.
Future<void> showReadingSheet(
  BuildContext context, {
  required AppState state,
  required String title,
  required String arabic,
  String transliteration = '',
  required String meaning,
  required String reference,
}) {
  return showGlassSheet<void>(
    context: context,
    builder: (ctx) {
      final s = state.s;
      final scheme = Theme.of(ctx).colorScheme;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            Text(
              arabic,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: WaqtTheme.arabicStyle(fontSize: state.duaArabicSize),
            ),
            if (transliteration.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                transliteration,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(meaning, style: const TextStyle(fontSize: 14, height: 1.55)),
            const SizedBox(height: 10),
            Text(
              reference,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.tonalIcon(
              onPressed: () => showShareCardSheet(
                ctx,
                state: state,
                heading: title,
                arabic: arabic,
                transliteration: transliteration,
                meaning: meaning,
                reference: reference,
              ),
              icon: const Icon(Icons.ios_share_rounded, size: 17),
              label: Text(s.shareCard),
            ),
          ],
        ),
      );
    },
  );
}
