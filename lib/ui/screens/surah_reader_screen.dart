import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/islamic_content.dart';
import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import '../tool_registry.dart';
import '../widgets/glass.dart';

class SurahReaderScreen extends StatelessWidget {
  final AppState state;

  const SurahReaderScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final byNumber = {for (final surah in state.surahs) surah.number: surah};
    final bookmarks = state.ayahBookmarks
        .where((b) => byNumber.containsKey(b.surah))
        .toList(growable: false);

    void open(SurahEntry surah, {int? ayah}) => pushScreen(
          context,
          state,
          () => SurahDetailScreen(
            state: state,
            surah: surah,
            initialAyah: ayah,
          ),
        );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(s.surahReader)),
      body: ListView(
        padding: pagePadding(context),
        children: [
          for (final surah in state.surahs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => open(surah),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: scheme.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                s.formatDigits('${surah.number}'),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.primary,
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
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: scheme.secondary,
                                    ),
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
                    if (state.lastReadAyah(surah.number) case final int last) ...[
                      const Divider(),
                      ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.play_circle_outline_rounded,
                          color: scheme.primary,
                        ),
                        title: Text(
                          s.continueFrom(last),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: scheme.primary,
                          ),
                        ),
                        onTap: () => open(surah, ayah: last),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          if (bookmarks.isNotEmpty) ...[
            SectionLabel(s.bookmarks),
            GlassCard(
              child: Column(
                children: [
                  for (final (i, b) in bookmarks.indexed) ...[
                    if (i > 0) const Divider(indent: 56),
                    ListTile(
                      leading: Icon(
                        Icons.bookmark_rounded,
                        color: scheme.secondary,
                      ),
                      title: Text(
                        '${byNumber[b.surah]!.name(s.isBn)} ${s.formatDigits('${b.surah}:${b.ayah}')}',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        byNumber[b.surah]!
                                .ayahs
                                .where((a) => a.number == b.ayah)
                                .firstOrNull
                                ?.translation(s.isBn) ??
                            '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      onTap: () => open(byNumber[b.surah]!, ayah: b.ayah),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class SurahDetailScreen extends StatefulWidget {
  final AppState state;
  final SurahEntry surah;

  /// Opens with this ayah at the top.
  final int? initialAyah;

  const SurahDetailScreen({
    super.key,
    required this.state,
    required this.surah,
    this.initialAyah,
  });

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  final Key _startKey = UniqueKey();
  bool _showTranslation = true;
  late final int _start;

  @override
  void initState() {
    super.initState();
    final i =
        widget.surah.ayahs.indexWhere((a) => a.number == widget.initialAyah);
    _start = i < 0 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final s = state.s;
    final ayahs = widget.surah.ayahs;
    final insets = pagePadding(context);

    Widget card(int i) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _AyahCard(
            state: state,
            surah: widget.surah,
            ayah: ayahs[i],
            showTranslation: _showTranslation,
          ),
        );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: Text(widget.surah.name(s.isBn)),
        actions: [
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: _showTranslation ? s.hideTranslation : s.showTranslation,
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
            onPressed: state.duaArabicSize > 18
                ? () => state.setDuaArabicSize(state.duaArabicSize - 2)
                : null,
            icon: const Icon(Icons.text_decrease_rounded, size: 19),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: '${s.arabicSize} +',
            onPressed: state.duaArabicSize < 32
                ? () => state.setDuaArabicSize(state.duaArabicSize + 2)
                : null,
            icon: const Icon(Icons.text_increase_rounded, size: 19),
          ),
        ],
      ),
      // Ayah heights vary, so there is no offset to jump to. Centring the
      // viewport on the start ayah lets earlier ones grow upwards instead.
      body: Padding(
        padding: EdgeInsets.only(top: _start == 0 ? 0 : insets.top),
        child: CustomScrollView(
          center: _startKey,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(insets.left, 8, insets.right, 0),
              sliver: SliverList.builder(
                itemCount: _start,
                itemBuilder: (_, i) => card(_start - 1 - i),
              ),
            ),
            SliverPadding(
              key: _startKey,
              padding: EdgeInsets.fromLTRB(
                insets.left,
                _start == 0 ? insets.top : 0,
                insets.right,
                insets.bottom,
              ),
              sliver: SliverList.builder(
                itemCount: ayahs.length - _start,
                itemBuilder: (_, i) => card(_start + i),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AyahCard extends StatelessWidget {
  final AppState state;
  final SurahEntry surah;
  final SurahAyah ayah;
  final bool showTranslation;

  const _AyahCard({
    required this.state,
    required this.surah,
    required this.ayah,
    required this.showTranslation,
  });

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final saved = state.isAyahBookmarked(surah.number, ayah.number);
    final isLast = state.lastReadAyah(surah.number) == ayah.number;

    return GlassCard(
      tint: isLast ? scheme.primary : null,
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  s.formatDigits('${ayah.number}'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: scheme.primary,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: s.markLastRead,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  state.setLastReadAyah(surah.number, ayah.number);
                },
                icon: Icon(
                  isLast ? Icons.flag_rounded : Icons.outlined_flag_rounded,
                  size: 20,
                  color: isLast ? scheme.primary : muted,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: s.bookmark,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  state.toggleAyahBookmark(surah.number, ayah.number);
                },
                icon: Icon(
                  saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  size: 20,
                  color: saved ? scheme.secondary : muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              ayah.arabic,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: WaqtTheme.arabicStyle(
                fontSize: state.duaArabicSize,
                height: 2.0,
              ),
            ),
          ),
          if (showTranslation) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                ayah.translation(s.isBn),
                style: TextStyle(fontSize: 13.5, color: muted, height: 1.55),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
