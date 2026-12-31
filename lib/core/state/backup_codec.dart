import 'dart:convert';

/// Reads and writes the portable backup format.
///
/// Decoding is strict about types: a wrong type written to preferences would
/// throw on every later launch, so one bad value rejects the whole backup.
class BackupCodec {
  static const int schema = 1;

  static const Map<String, Type> _keys = {
    'language': String,
    'location_id': String,
    'quran_today_key': String,
    'zakat_inputs': String,
    'theme_pref': int,
    'accent': int,
    'calc_method': int,
    'madhab': int,
    'hijri_offset': int,
    'notif_sound': int,
    'pre_jamat_min': int,
    'widget_theme': int,
    'tasbih_count': int,
    'tasbih_target': int,
    'tasbih_total': int,
    'quran_pages_read': int,
    'quran_daily_goal': int,
    'quran_today_pages': int,
    'glass_effects': bool,
    'show_bangla_date': bool,
    'sehri_iftar_alerts': bool,
    'ongoing_waqt_notif': bool,
    'dua_arabic_size': double,
    'fav_duas': List,
    'fasting_dates': List,
    'jumuah_done': List,
    'ayah_bookmarks': List,
  };

  static const Map<String, Type> _prefixes = {
    'jamat_': int,
    'jumuah_': int,
    'sound_': int,
    'qaza_': int,
    'salah_': int,
    'aml_target_': int,
    'aml_c_': int,
    'surah_last_': int,
    'rem_': bool,
  };

  static Type? _typeOf(String key) {
    final exact = _keys[key];
    if (exact != null) return exact;
    for (final e in _prefixes.entries) {
      if (key.startsWith(e.key)) return e.value;
    }
    return null;
  }

  /// False for device-specific flags, such as whether a permission was asked.
  static bool isUserData(String key) => _typeOf(key) != null;

  static String encode(Map<String, Object?> prefs) =>
      const JsonEncoder.withIndent(' ').convert({
        'app': 'waqt',
        'schema': schema,
        'data': {
          for (final e in prefs.entries)
            if (isUserData(e.key)) e.key: e.value,
        },
      });

  /// Returns null unless [text] is a complete, well-typed backup. Keys this
  /// version does not know are skipped.
  static Map<String, Object>? decode(String text) {
    try {
      final root = jsonDecode(text.trim());
      if (root is! Map || root['app'] != 'waqt') return null;
      final version = root['schema'];
      if (version is! int || version > schema) return null;
      final raw = root['data'];
      if (raw is! Map) return null;

      final out = <String, Object>{};
      for (final MapEntry(:key, :value) in raw.entries) {
        final type = _typeOf(key as String);
        if (type == null) continue;
        final Object? parsed = switch (type) {
          const (int) => value is int ? value : null,
          const (bool) => value is bool ? value : null,
          const (double) => value is num ? value.toDouble() : null,
          const (String) => value is String ? value : null,
          _ => value is List && value.every((e) => e is String)
              ? value.cast<String>().toList()
              : null,
        };
        if (parsed == null) return null;
        out[key] = parsed;
      }
      return out;
    } catch (_) {
      return null;
    }
  }
}
