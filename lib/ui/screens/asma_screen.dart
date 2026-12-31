import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import '../widgets/glass.dart';

class AsmaScreen extends StatefulWidget {
  final AppState state;

  const AsmaScreen({super.key, required this.state});

  @override
  State<AsmaScreen> createState() => _AsmaScreenState();
}

class _AsmaScreenState extends State<AsmaScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;
    final q = _query.trim().toLowerCase();

    final list = widget.state.asmaList.where((item) {
      if (q.isEmpty) return true;
      return item.transliteration.toLowerCase().contains(q) ||
          item.transliterationBn.toLowerCase().contains(q) ||
          item.meaningEn.toLowerCase().contains(q) ||
          item.meaningBn.toLowerCase().contains(q) ||
          item.arabic.contains(q);
    }).toList(growable: false);

    return Scaffold(
      appBar: GlassAppBar(title: Text(s.asmaTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: GlassSearchField(
              hint: s.searchNames,
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                MediaQuery.paddingOf(context).bottom + 24,
              ),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, idx) {
                final item = list[idx];
                return GlassCard(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(
                          text:
                              '${item.arabic} — ${item.name(s.isBn)} (${item.meaning(s.isBn)})',
                        ),
                      );
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(s.copied),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              s.formatDigits('${item.number}'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name(s.isBn),
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.meaning(s.isBn),
                                  style: TextStyle(fontSize: 12, color: muted),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            item.arabic,
                            textDirection: TextDirection.rtl,
                            style: WaqtTheme.arabicStyle(
                              fontSize: 21,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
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
