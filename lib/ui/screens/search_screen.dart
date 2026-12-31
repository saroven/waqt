import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../tool_registry.dart';
import '../widgets/glass.dart';
import '../widgets/reading_sheet.dart';
import 'surah_reader_screen.dart';

Future<void> openSearch(BuildContext context, AppState state) =>
    pushScreen(context, state, () => SearchScreen(state: state));

class _Hit {
  final IconData icon;
  final String title;
  final String subtitle;
  final void Function(BuildContext context) open;

  const _Hit(this.icon, this.title, this.subtitle, this.open);
}

/// Offline search across everything bundled with the app.
class SearchScreen extends StatefulWidget {
  final AppState state;

  const SearchScreen({super.key, required this.state});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const int _maxPerGroup = 12;
  String _query = '';

  List<(String, List<_Hit>)> _search() {
    final state = widget.state;
    final s = state.s;
    final q = _query.trim().toLowerCase();
    bool match(List<String> fields) =>
        fields.any((f) => f.toLowerCase().contains(q));

    final tools = [
      for (final t in buildTools(s))
        if (match([t.title, t.subtitle]))
          _Hit(t.icon, t.title, t.subtitle, (c) => t.open(c, state)),
    ];
    // Without a query, offer the tools as shortcuts.
    if (q.isEmpty) return [(s.tabTools, tools)];

    final duas = [
      for (final d in state.duas)
        if (match([
          d.titleEn,
          d.titleBn,
          d.meaningEn,
          d.meaningBn,
          d.transliteration,
          d.transliterationBn,
          d.reference,
        ]))
          _Hit(
            Icons.menu_book_rounded,
            d.title(s.isBn),
            d.meaning(s.isBn),
            (c) => showReadingSheet(
              c,
              state: state,
              title: d.title(s.isBn),
              arabic: d.arabic,
              transliteration: d.translit(s.isBn),
              meaning: d.meaning(s.isBn),
              reference: d.reference,
            ),
          ),
    ];
    final names = [
      for (final n in state.asmaList)
        if (match([
          n.transliteration,
          n.transliterationBn,
          n.meaningEn,
          n.meaningBn,
          n.arabic,
        ]))
          _Hit(
            Icons.auto_awesome_rounded,
            '${n.name(s.isBn)}  ${n.arabic}',
            n.meaning(s.isBn),
            (c) => showReadingSheet(
              c,
              state: state,
              title: n.name(s.isBn),
              arabic: n.arabic,
              meaning: n.meaning(s.isBn),
              reference: '${s.asmaTitle} • ${s.formatDigits('${n.number}')}',
            ),
          ),
    ];
    final ayahs = [
      for (final surah in state.surahs)
        for (final a in surah.ayahs)
          if (match([
            '${surah.nameEn} ${surah.number}:${a.number}',
            a.english,
            a.bangla,
          ]))
            _Hit(
              Icons.format_quote_rounded,
              '${surah.name(s.isBn)} ${s.formatDigits('${surah.number}:${a.number}')}',
              a.translation(s.isBn),
              (c) => pushScreen(
                c,
                state,
                () => SurahDetailScreen(
                  state: state,
                  surah: surah,
                  initialAyah: a.number,
                ),
              ),
            ),
    ];
    final hadith = [
      for (final h in state.dailyHadiths)
        if (match([
          h.titleEn,
          h.titleBn,
          h.meaningEn,
          h.meaningBn,
          h.reference,
        ]))
          _Hit(
            Icons.auto_stories_outlined,
            h.title(s.isBn),
            h.meaning(s.isBn),
            (c) => showReadingSheet(
              c,
              state: state,
              title: h.title(s.isBn),
              arabic: h.arabic,
              meaning: h.meaning(s.isBn),
              reference: h.reference,
            ),
          ),
    ];
    return [
      (s.tabTools, tools),
      (s.tabDuas, duas),
      (s.asmaTitle, names),
      (s.hadithGroup, hadith),
      (s.ayahsGroup, ayahs),
    ].where((g) => g.$2.isNotEmpty).toList();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final groups = _search();

    return Scaffold(
      appBar: GlassAppBar(title: Text(s.search)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: GlassSearchField(
              hint: s.searchEverything,
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                MediaQuery.paddingOf(context).bottom + 24,
              ),
              children: [
                if (_query.trim().isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
                    child: Text(
                      s.searchHint,
                      style: TextStyle(fontSize: 13, color: muted, height: 1.45),
                    ),
                  ),
                if (groups.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 64),
                    child: Center(
                      child: Text(s.noResults, style: TextStyle(color: muted)),
                    ),
                  ),
                for (final (label, hits) in groups) ...[
                  SectionLabel(
                    label,
                    trailing: Text(
                      s.formatDigits('${hits.length}'),
                      style: TextStyle(fontSize: 12.5, color: muted),
                    ),
                  ),
                  GlassCard(
                    child: Column(
                      children: [
                        for (final (i, h) in hits.take(_maxPerGroup).indexed) ...[
                          if (i > 0) const Divider(indent: 64),
                          ListTile(
                            leading: IconBadge(
                              icon: h.icon,
                              color: scheme.primary,
                              size: 36,
                            ),
                            title: Text(
                              h.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              h.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: muted),
                            ),
                            onTap: () => h.open(context),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
