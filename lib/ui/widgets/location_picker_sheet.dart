import 'package:material_ui/material_ui.dart';

import '../../core/models/location_entry.dart';
import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';

Future<void> showLocationPickerSheet(
  BuildContext context,
  AppState state,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _LocationPickerSheet(state: state),
  );
}

class _LocationPickerSheet extends StatefulWidget {
  final AppState state;

  const _LocationPickerSheet({required this.state});

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';
  bool _detectingGps = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _useGps() async {
    if (_detectingGps) return;
    setState(() => _detectingGps = true);
    final s = widget.state.s;
    final matched = await widget.state.detectNearestLocationWithGps();
    if (!mounted) return;
    setState(() => _detectingGps = false);
    if (matched != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${s.gpsUpdatedPrefix} ${matched.displayName(s.isBn)}',
            ),
          ),
        );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(s.gpsFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;
    final q = _query.trim().toLowerCase();

    final filtered = widget.state.locations.where((loc) {
      if (q.isEmpty) return true;
      return loc.name.toLowerCase().contains(q) ||
          loc.nameBn.toLowerCase().contains(q) ||
          loc.country.toLowerCase().contains(q) ||
          loc.region.toLowerCase().contains(q);
    }).toList(growable: false);

    final bdLocations =
        filtered.where((l) => l.country == 'Bangladesh').toList(growable: false);
    final globalLocations =
        filtered.where((l) => l.country != 'Bangladesh').toList(growable: false);

    final items = <Object>[];
    if (bdLocations.isNotEmpty) {
      items.add(s.bangladesh);
      items.addAll(bdLocations);
    }
    if (globalLocations.isNotEmpty) {
      items.add(s.globalCities);
      items.addAll(globalLocations);
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: muted.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.location,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _detectingGps ? null : _useGps,
                      icon: _detectingGps
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location_rounded, size: 18),
                      label: Text(
                        _detectingGps ? s.detectingLocation : s.useGpsLocation,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _controller,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: s.searchLocation,
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _controller.clear();
                                setState(() => _query = '');
                              },
                            ),
                      filled: true,
                      fillColor: isDark
                          ? const Color(0xFF141E1B)
                          : const Color(0xFFF1EFE8),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  if (item is String) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                      child: Text(
                        item.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: muted,
                        ),
                      ),
                    );
                  }
                  final loc = item as LocationEntry;
                  final selected = loc.id == widget.state.location.id;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 2,
                    ),
                    title: Text(
                      loc.displayName(s.isBn),
                      style: TextStyle(
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      loc.country == 'Bangladesh'
                          ? '${loc.region} • ${s.isBn ? loc.name : loc.nameBn}'
                          : '${loc.country} • ${loc.tz}',
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                    trailing: selected
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () {
                      widget.state.setLocation(loc);
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
