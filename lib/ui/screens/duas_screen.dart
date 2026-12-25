import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/dua_entry.dart';
import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import '../widgets/share_card_sheet.dart';

class DuasScreen extends StatefulWidget {
  final AppState state;

  const DuasScreen({super.key, required this.state});

  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> {
  static const List<String> _categories = [
    'all',
    'favorites',
    'morning_evening',
    'salah',
    'sleep',
    'food_home',
    'health_daily',
    'travel',
    'protection',
  ];

  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'all';
  String _query = '';
  bool _showTransliteration = true;
  final Map<String, int> _recitedCounts = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _copyDua(DuaEntry dua) {
    final s = widget.state.s;
    final note = dua.note(s.isBn);
    final text =
        '${dua.title(s.isBn)}\n\n${dua.arabic}\n\n${dua.translit(s.isBn)}\n\n${dua.meaning(s.isBn)}${note != null ? '\n\n$note' : ''}\n(${dua.reference})';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.copied),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;
    final q = _query.trim().toLowerCase();
    final favs = widget.state.favoriteDuaIds;

    final filtered = widget.state.duas.where((dua) {
      if (_selectedCategory == 'favorites') {
        if (!favs.contains(dua.id)) return false;
      } else if (_selectedCategory != 'all' &&
          dua.category != _selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      return dua.titleEn.toLowerCase().contains(q) ||
          dua.titleBn.toLowerCase().contains(q) ||
          dua.meaningEn.toLowerCase().contains(q) ||
          dua.meaningBn.toLowerCase().contains(q) ||
          dua.transliteration.toLowerCase().contains(q) ||
          dua.transliterationBn.toLowerCase().contains(q) ||
          dua.reference.toLowerCase().contains(q);
    }).toList(growable: false);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 14, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.tabDuas,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Row(
                  children: [
                    FilterChip(
                      label: Text(
                        s.showTranslit,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      selected: _showTransliteration,
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      onSelected: (v) =>
                          setState(() => _showTransliteration = v),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: '${s.arabicSize} -',
                      onPressed: widget.state.duaArabicSize > 18
                          ? () => widget.state.setDuaArabicSize(
                                widget.state.duaArabicSize - 2,
                              )
                          : null,
                      icon: const Icon(Icons.text_decrease_rounded, size: 18),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: '${s.arabicSize} +',
                      onPressed: widget.state.duaArabicSize < 32
                          ? () => widget.state.setDuaArabicSize(
                                widget.state.duaArabicSize + 2,
                              )
                          : null,
                      icon: const Icon(Icons.text_increase_rounded, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: s.searchDuas,
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                filled: true,
                fillColor: isDark ? WaqtColors.darkSurface : Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark ? WaqtColors.darkBorder : WaqtColors.lightBorder,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark ? WaqtColors.darkBorder : WaqtColors.lightBorder,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final selected = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(
                    s.duaCategoryName(cat),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? (isDark ? const Color(0xFF00211A) : Colors.white)
                          : null,
                    ),
                  ),
                  selected: selected,
                  selectedColor: primary,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      s.noDuasFound,
                      style: TextStyle(color: muted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final dua = filtered[index];
                      final doneCount = _recitedCounts[dua.id] ?? 0;
                      final isDone = doneCount >= dua.count;
                      final isFav = favs.contains(dua.id);

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Text(
                                      dua.title(s.isBn),
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () {
                                      HapticFeedback.selectionClick();
                                      widget.state.toggleFavoriteDua(dua.id);
                                    },
                                    icon: Icon(
                                      isFav
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_outline_rounded,
                                      size: 20,
                                      color: isFav ? gold : muted,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      setState(() {
                                        _recitedCounts[dua.id] =
                                            isDone ? 0 : doneCount + 1;
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDone
                                            ? primary.withValues(alpha: 0.16)
                                            : gold.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        isDone
                                            ? '✓ ${s.formatDigits('${dua.count}')}${s.times}'
                                            : '${s.formatDigits('$doneCount/${dua.count}')}${s.times}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isDone ? primary : gold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                dua.arabic,
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.right,
                                style: WaqtTheme.arabicStyle(
                                  fontSize: widget.state.duaArabicSize,
                                  height: 1.9,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (_showTransliteration) ...[
                                const SizedBox(height: 12),
                                Text(
                                  dua.translit(s.isBn),
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontStyle: s.isBn
                                        ? FontStyle.normal
                                        : FontStyle.italic,
                                    color: muted,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Text(
                                dua.meaning(s.isBn),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  height: 1.5,
                                ),
                              ),
                              if (dua.note(s.isBn) != null) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: gold.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    dua.note(s.isBn)!,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: gold,
                                      height: 1.4,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  Text(
                                    dua.reference,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: primary,
                                    ),
                                  ),
                                  Wrap(
                                    spacing: 2,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () => showShareCardSheet(
                                          context,
                                          state: widget.state,
                                          heading: dua.title(s.isBn),
                                          arabic: dua.arabic,
                                          transliteration:
                                              dua.translit(s.isBn),
                                          meaning: dua.meaning(s.isBn),
                                          reference: dua.reference,
                                        ),
                                        icon: const Icon(
                                          Icons.ios_share_rounded,
                                          size: 15,
                                        ),
                                        label: Text(
                                          s.shareCard,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        style: TextButton.styleFrom(
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ),
                                      TextButton.icon(
                                        onPressed: () => _copyDua(dua),
                                        icon: const Icon(
                                          Icons.copy_rounded,
                                          size: 15,
                                        ),
                                        label: Text(
                                          s.copy,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        style: TextButton.styleFrom(
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
