import 'package:material_ui/material_ui.dart';

import '../../core/models/islamic_content.dart';
import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';

class SurahReaderScreen extends StatelessWidget {
  final AppState state;

  const SurahReaderScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

    return Scaffold(
      appBar: AppBar(title: Text(s.surahReader)),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        itemCount: state.surahs.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, idx) {
          final surah = state.surahs[idx];
          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => _SurahDetailScreen(
                    state: state,
                    surah: surah,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        s.formatDigits('${surah.number}'),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            surah.name(s.isBn),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${surah.badge(s.isBn)} • ${s.formatDigits('${surah.ayahCount}')} ${s.ayatLabel}',
                            style: TextStyle(fontSize: 12, color: gold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      surah.arabicName,
                      textDirection: TextDirection.rtl,
                      style: WaqtTheme.arabicStyle(
                        fontSize: 18,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SurahDetailScreen extends StatefulWidget {
  final AppState state;
  final SurahEntry surah;

  const _SurahDetailScreen({
    required this.state,
    required this.surah,
  });

  @override
  State<_SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<_SurahDetailScreen> {
  bool _showTranslation = true;

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final sNow = widget.state.s;
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.surah.name(sNow.isBn)),
            actions: [
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: _showTranslation ? 'Hide translation' : 'Show translation',
                onPressed: () =>
                    setState(() => _showTranslation = !_showTranslation),
                icon: Icon(
                  _showTranslation
                      ? Icons.translate_rounded
                      : Icons.subtitles_off_outlined,
                  size: 20,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: '${s.arabicSize} -',
                onPressed: widget.state.duaArabicSize > 18
                    ? () => widget.state
                        .setDuaArabicSize(widget.state.duaArabicSize - 2)
                    : null,
                icon: const Icon(Icons.text_decrease_rounded, size: 19),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: '${s.arabicSize} +',
                onPressed: widget.state.duaArabicSize < 32
                    ? () => widget.state
                        .setDuaArabicSize(widget.state.duaArabicSize + 2)
                    : null,
                icon: const Icon(Icons.text_increase_rounded, size: 19),
              ),
            ],
          ),
          body: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            itemCount: widget.surah.ayahs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, idx) {
              final ayah = widget.surah.ayahs[idx];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            sNow.formatDigits('${ayah.number}'),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        ayah.arabic,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        style: WaqtTheme.arabicStyle(
                          fontSize: widget.state.duaArabicSize,
                          height: 2.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (_showTranslation) ...[
                        const SizedBox(height: 10),
                        Text(
                          ayah.translation(sNow.isBn),
                          style: TextStyle(
                            fontSize: 13.5,
                            color: muted,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
