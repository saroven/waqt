import '../models/prayer_schedule.dart';

class AppStrings {
  final bool isBn;

  const AppStrings(this.isBn);

  factory AppStrings.of(AppLanguage lang) => AppStrings(lang == AppLanguage.bn);

  String get appName => isBn ? 'ওয়াক্ত' : 'Waqt';

  // Tabs
  String get tabToday => isBn ? 'আজ' : 'Today';
  String get tabDuas => isBn ? 'দোয়া' : 'Duas';
  String get tabTools => isBn ? 'টুলস' : 'Tools';

  // Home / Today
  String get currentWaqt => isBn ? 'বর্তমান ওয়াক্ত' : 'CURRENT WAQT';
  String get nextPrayer => isBn ? 'পরবর্তী নামাজ' : 'NEXT PRAYER';
  String get startsIn => isBn ? 'বাকি' : 'Starts in';
  String get endsIn => isBn ? 'শেষ হতে বাকি' : 'Ends in';
  String get nextLabel => isBn ? 'পরবর্তী' : 'Next';
  String get jamat => isBn ? 'জামাত' : 'Jam\'at';
  String get sehriEnds => isBn ? 'সেহরির শেষ' : 'Sehri Ends';
  String get iftar => isBn ? 'ইফতার' : 'Iftar';
  String get sunrise => isBn ? 'সূর্যোদয়' : 'Sunrise';
  String get duha => isBn ? 'ইশরাক/চাশত' : 'Duha';
  String get tahajjud => isBn ? 'তাহাজ্জুদ' : 'Tahajjud';
  String get todaySchedule => isBn ? 'আজকের সময়সূচি' : 'Today\'s Schedule';
  String get nowActive => isBn ? 'চলছে' : 'Now';
  String get tapToSetJamat => isBn ? 'জামাত সেট করতে ট্যাপ করুন' : 'Tap any row to edit Jam\'at';
  String get editJamatTitle => isBn ? 'জামাতের সময় সেট করুন' : 'Set Local Jam\'at Time';
  String get jamatOffsetLabel => isBn ? 'আজানের কত মিনিট পর জামাত?' : 'Minutes after Azan start';
  String get minutesShort => isBn ? 'মি.' : 'min';
  String get off => isBn ? 'বন্ধ' : 'Off';
  String get save => isBn ? 'সংরক্ষণ' : 'Save';
  String get cancel => isBn ? 'বাতিল' : 'Cancel';
  String get reset => isBn ? 'রিসেট' : 'Reset';
  String get reminderOn => isBn ? 'রিমাইন্ডার চালু' : 'Reminder on';
  String get reminderOff => isBn ? 'রিমাইন্ডার বন্ধ' : 'Reminder off';
  String get otherTimes => isBn ? 'অন্যান্য সময়' : 'Additional Times';
  String get todaysReflection => isBn ? 'আজকের ভাবনা' : 'Today\'s Reflection';
  String get dailyAyah => isBn ? 'কুরআনের আয়াত' : 'Daily Ayah';
  String get dailyDhikr => isBn ? 'দৈনিক জিকির' : 'Daily Dhikr';
  String get countInTasbih => isBn ? 'তসবিহে গণনা করুন' : 'Count in Tasbih';
  String get recommendedCount => isBn ? 'প্রস্তাবিত' : 'Suggested';
  String get previous => isBn ? 'পূর্ববর্তী' : 'Previous';
  String get nextItem => isBn ? 'পরবর্তী' : 'Next';
  String get makruhTimes => isBn ? 'নিষিদ্ধ (মাকরুহ) সময়' : 'Forbidden (Makruh) Times';
  String get makruhNow => isBn ? 'এখন নামাজ নিষিদ্ধ (মাকরুহ) সময়' : 'Makruh time — avoid Nafl prayer';
  String get makruhSunrise => isBn ? 'সূর্যোদয়' : 'Sunrise';
  String get makruhZawal => isBn ? 'জাওয়াল (দুপুর)' : 'Zawal (Zenith)';
  String get makruhSunset => isBn ? 'সূর্যাস্ত' : 'Sunset';
  String get jamatModeOffset => isBn ? 'আজান + মিনিট' : 'After Azan';
  String get jamatModeFixed => isBn ? 'নির্দিষ্ট সময়' : 'Fixed Time';
  String get jamatModeOff => isBn ? 'বন্ধ' : 'Off';
  String get pickFixedTime => isBn ? 'নির্দিষ্ট সময় বাছুন' : 'Pick clock time';
  String get fridayJumuahNote => isBn ? 'শুক্রবারের জুমার জামাতের জন্য সংরক্ষিত হবে' : 'Saved specifically for Friday Jumu\'ah';
  String get startsLabel => isBn ? 'শুরু' : 'Starts';
  String get endsLabel => isBn ? 'শেষ' : 'Ends';
  String get lastThird => isBn ? 'রাতের শেষ তৃতীয়াংশ' : 'Last 3rd';
  String get afterSunrise => isBn ? 'ইশরাক শুরু' : 'After sunrise';
  String get islamicMidnight => isBn ? 'ইসলামি মধ্যরাত (উত্তম শেষ)' : 'Islamic Midnight (preferred end)';
  String get makruhBadgeShort => isBn ? 'মাকরুহ' : 'Makruh';
  String get waqtDetailsTitle => isBn ? 'ওয়াক্তের বিবরণ' : 'Waqt Details';
  String get notifDisabledBanner => isBn
      ? 'নোটিফিকেশন অনুমতি বন্ধ আছে — আজান অ্যালার্ট পেতে চালু করুন।'
      : 'Notifications are off — enable permission to receive prayer alerts.';
  String get enableAction => isBn ? 'চালু' : 'Enable';
  String get jamatPassed => isBn ? 'শেষ' : 'Passed';
  String get jamatWarnBeforeStart => isBn
      ? 'সতর্কতা: এই সময়টি ওয়াক্ত শুরুর আগে।'
      : 'Warning: This time is before the Waqt starts.';
  String get jamatWarnAfterEnd => isBn
      ? 'সতর্কতা: এই সময়টি ওয়াক্ত শেষের পরে।'
      : 'Warning: This time is after the Waqt ends.';
  String get statusActive => isBn ? 'চলমান' : 'Active';

  String makruhLabelFor(PrayerType type) {
    return switch (type) {
      PrayerType.fajr => makruhSunrise,
      PrayerType.dhuhr => makruhZawal,
      PrayerType.asr => makruhSunset,
      _ => '',
    };
  }

  String makruhRelationText(PrayerType type) {
    return switch (type) {
      PrayerType.fajr => isBn
          ? 'ফজর শেষের পর সূর্যোদয়ের সময় (~১৫ মিনিট) যেকোনো নামাজ নিষিদ্ধ।'
          : 'Avoid all prayers during sunrise (~15 min after Fajr ends).',
      PrayerType.dhuhr => isBn
          ? 'যোহর/জুমা শুরুর ঠিক আগে সূর্য মধ্যাকাশে (~৬ মিনিট) নামাজ নিষিদ্ধ।'
          : 'Avoid prayer during Zawal (~6 min right before Dhuhr/Jumu\'ah starts).',
      PrayerType.asr => isBn
          ? 'সূর্যাস্তের আগের ~১৫ মিনিটে নফল নিষিদ্ধ। আসরের ফরজ বাকি থাকলে পড়ে নেবেন।'
          : 'Avoid Nafl during sunset (~15 min before Maghrib). If Fard Asr is still missed, pray it.',
      _ => '',
    };
  }

  String themeLabel(AppThemePreference pref) {
    return switch (pref) {
      AppThemePreference.system => isBn ? 'থিম: সিস্টেম' : 'Theme: System',
      AppThemePreference.amoled => isBn ? 'থিম: ডার্ক' : 'Theme: Dark',
      AppThemePreference.light => isBn ? 'থিম: লাইট' : 'Theme: Light',
    };
  }

  String prayerName(PrayerType type, {bool isFriday = false}) {
    switch (type) {
      case PrayerType.fajr:
        return isBn ? 'ফজর' : 'Fajr';
      case PrayerType.dhuhr:
        if (isFriday) return isBn ? 'জুমআ' : 'Jumu\'ah';
        return isBn ? 'যোহর' : 'Dhuhr';
      case PrayerType.asr:
        return isBn ? 'আসর' : 'Asr';
      case PrayerType.maghrib:
        return isBn ? 'মাগরিব' : 'Maghrib';
      case PrayerType.isha:
        return isBn ? 'ইশা' : 'Isha';
    }
  }

  // Duas
  String get searchDuas => isBn ? 'দোয়া খুঁজুন...' : 'Search Duas...';
  String get noDuasFound => isBn ? 'কোনো দোয়া পাওয়া যায়নি' : 'No matching Duas found';
  String get copied => isBn ? 'কপি হয়েছে' : 'Copied to clipboard';
  String get copy => isBn ? 'কপি' : 'Copy';
  String get recite => isBn ? 'পড়ুন' : 'Recite';
  String get times => isBn ? 'বার' : 'x';
  String get arabicSize => isBn ? 'আরবি ফন্ট' : 'Arabic size';

  String duaCategoryName(String key) {
    switch (key) {
      case 'all':
        return isBn ? 'সব' : 'All';
      case 'favorites':
        return isBn ? 'প্রিয়' : 'Favorites';
      case 'morning_evening':
        return isBn ? 'সকাল-সন্ধ্যা' : 'Morning & Evening';
      case 'salah':
        return isBn ? 'নামাজ ও মসজিদ' : 'Salah & Mosque';
      case 'sleep':
        return isBn ? 'ঘুম' : 'Sleep';
      case 'food_home':
        return isBn ? 'খাবার ও ঘর' : 'Food & Home';
      case 'travel':
        return isBn ? 'সফর' : 'Travel';
      case 'protection':
        return isBn ? 'সুরক্ষা ও ক্ষমা' : 'Protection';
      case 'health_daily':
        return isBn ? 'স্বাস্থ্য ও দৈনন্দিন' : 'Health & Daily';
      default:
        return key;
    }
  }

  // Tools
  String get qiblaCompass => isBn ? 'কিবলা কম্পাস' : 'Qibla Compass';
  String get tasbihCounter => isBn ? 'তসবিহ' : 'Tasbih';
  String get settings => isBn ? 'সেটিংস' : 'Settings';
  String get settingsSubtitle => isBn ? 'জেলা, হিসাব পদ্ধতি, হিজরি ও অ্যালার্ট' : 'Location, method, Hijri & alerts';

  // Qibla
  String get qiblaBearing => isBn ? 'কিবলা কোণ' : 'Qibla Bearing';
  String get aligned => isBn ? 'কিবলামুখী হয়েছেন' : 'Facing Qibla';
  String get turnPhone => isBn ? 'ফোনটি সমতলে ধরে ধীরে ঘোরান' : 'Hold phone flat and rotate slowly';
  String get noSensorTitle => isBn ? 'কম্পাস সেন্সর পাওয়া যায়নি' : 'Compass sensor unavailable';
  String get noSensorBody => isBn
      ? 'এই ডিভাইসে ম্যাগনেটোমিটার নেই। নিচের কিবলা কোণ দেখে উত্তর দিক থেকে মক্কার দিক নির্ণয় করুন।'
      : 'No magnetometer detected. Use the Qibla bearing angle relative to North below.';
  String get calibrateTip => isBn
      ? 'সঠিক মানের জন্য ফোনটি ৮-এর আকৃতিতে ঘোরান।'
      : 'Move your phone in a figure-8 to calibrate if needed.';

  // Tasbih
  String get tapToCount => isBn ? 'গণনা করতে যেকোনো জায়গায় ট্যাপ করুন' : 'Tap anywhere inside the circle';
  String get target => isBn ? 'লক্ষ্য' : 'Target';
  String get cycleComplete => isBn ? 'মাশাআল্লাহ! একটি চক্র সম্পন্ন' : 'MashaAllah! Cycle complete';
  String get lifetimeTotal => isBn ? 'সর্বমোট' : 'Lifetime total';
  String get freeMode => isBn ? 'মুক্ত' : 'Free';

  // Settings
  String get location => isBn ? 'জেলা / শহর' : 'District / City';
  String get searchLocation => isBn ? 'জেলা বা শহর খুঁজুন...' : 'Search district or city...';
  String get bangladesh => isBn ? 'বাংলাদেশ (৬৪ জেলা)' : 'Bangladesh (64 Districts)';
  String get globalCities => isBn ? 'বিশ্বের প্রধান শহর' : 'Global Cities';
  String get calcMethod => isBn ? 'হিসাব পদ্ধতি' : 'Calculation Method';
  String get asrMadhab => isBn ? 'আসরের মাজহাব' : 'Asr Madhab';
  String get hanafi => isBn ? 'হানাফি' : 'Hanafi';
  String get shafi => isBn ? 'শাফেয়ী / অন্যান্য' : 'Shafi / Others';
  String get hijriAdjustment => isBn ? 'হিজরি তারিখ সমন্বয়' : 'Hijri Date Adjustment';
  String get days => isBn ? 'দিন' : 'days';
  String get language => isBn ? 'ভাষা' : 'Language';
  String get theme => isBn ? 'থিম' : 'Theme';
  String get themeSystem => isBn ? 'সিস্টেম' : 'System';
  String get themeLight => isBn ? 'লাইট' : 'Light';
  String get themeAmoled => isBn ? 'ডার্ক' : 'Dark';
  String get sectionPrayer => isBn ? 'নামাজ ও অবস্থান' : 'PRAYER & LOCATION';
  String get sectionReminders => isBn ? 'রিমাইন্ডার ও সাউন্ড' : 'REMINDERS & SOUND';
  String get sectionAppearance => isBn ? 'ভাষা ও থিম' : 'LANGUAGE & THEME';
  String get sectionReliability => isBn ? 'সমস্যা সমাধান' : 'TROUBLESHOOTING';
  String get fixDelayedAzan => isBn ? 'দেরিতে আজান আসার সমাধান' : 'Fix Delayed Azan Alerts';
  String get fixDelayedAzanDesc => isBn
      ? 'Xiaomi, Realme, Oppo বা Samsung ফোনে ব্যাটারি সেভার আজান নোটিফিকেশন আটকে দিতে পারে।'
      : 'On Xiaomi, Realme, Oppo & Samsung phones, battery savers can delay prayer alerts.';
  String get alarmTip1 => isBn
      ? '১. সেটিংস → অ্যাপস → Waqt → ব্যাটারি → "Unrestricted" চালু করুন।'
      : '1. Settings → Apps → Waqt → Battery → select "Unrestricted".';
  String get alarmTip2 => isBn
      ? '২. "Alarms & reminders" (সঠিক সময়ের এলার্ম) অনুমতি দিন।'
      : '2. Allow "Alarms & reminders" exact alarm permission.';
  String get alarmTip3 => isBn
      ? '৩. Xiaomi/Realme ফোনে "Auto-start" চালু রাখুন।'
      : '3. Enable "Auto-start" on Xiaomi / Realme / Vivo devices.';
  String get requestPermission => isBn ? 'নোটিফিকেশন অনুমতি দিন' : 'Enable Notification Permission';
  String get permissionRequested => isBn ? 'অনুমতি যাচাই করা হয়েছে' : 'Permissions refreshed';
  String get notifSettings => isBn ? 'রিমাইন্ডার ও সাউন্ড' : 'Reminders & Sound';
  String get notifSound => isBn ? 'নোটিফিকেশন সাউন্ড' : 'Notification Sound';
  String get soundSystem => isBn ? 'সিস্টেম টোন' : 'System Chime';
  String get soundAzanChime => isBn ? 'তাকবীর টোন' : 'Takbir Chime';
  String get preJamatReminder => isBn ? 'জামাতের আগে রিমাইন্ডার' : 'Pre-Jam\'at Reminder';
  String get sehriIftarAlerts => isBn ? 'সেহরি ও ইফতার অ্যালার্ট' : 'Sehri & Iftar Alerts';
  String get sehriIftarDesc => isBn
      ? 'সেহরি শেষের ১৫ মিনিট আগে এবং ইফতারের সময় রিমাইন্ডার'
      : '15 min before Sehri ends & at Iftar time';
  String get showBanglaDate => isBn ? 'বাংলা তারিখ দেখান' : 'Show Bangla Date';
  String get sendTestNotification => isBn ? 'টেস্ট নোটিফিকেশন' : 'Send Test Alert';
  String get testNotificationSent => isBn ? 'টেস্ট নোটিফিকেশন পাঠানো হয়েছে' : 'Test notification sent';
  String get allowExactAlarms => isBn ? 'সঠিক সময়ের এলার্ম চালু করুন' : 'Allow Exact Alarms';
  String get exactAlarmsActive => isBn ? 'সঠিক সময়ের এলার্ম চালু' : 'Exact alarms active';
  String get exactAlarmsInexact => isBn
      ? 'সঠিক এলার্ম বন্ধ — আনুমানিক সময়ে সতর্কতা আসতে পারে'
      : 'Exact alarms off — alerts may be delayed';
  String scheduledAlertsCount(int count) => isBn
      ? 'নির্ধারিত অ্যালার্ট: ${formatDigits('$count')} টি (৭ দিন)'
      : 'Scheduled: $count alerts (7 days)';
  String get showTranslit => isBn ? 'উচ্চারণ' : 'Translit';

  String methodLabel(WaqtCalcMethod method) {
    switch (method) {
      case WaqtCalcMethod.islamicFoundationBd:
        return isBn ? 'ইসলামিক ফাউন্ডেশন বাংলাদেশ' : 'Islamic Foundation Bangladesh';
      case WaqtCalcMethod.karachi:
        return isBn ? 'করাচি (ইসলামিক সায়েন্সেস)' : 'Karachi (Univ. of Islamic Sciences)';
      case WaqtCalcMethod.mwl:
        return isBn ? 'মুসলিম ওয়ার্ল্ড লিগ (MWL)' : 'Muslim World League (MWL)';
      case WaqtCalcMethod.isna:
        return isBn ? 'ISNA (উত্তর আমেরিকা)' : 'ISNA (North America)';
      case WaqtCalcMethod.ummAlQura:
        return isBn ? 'উম্মুল কুরা (মক্কা)' : 'Umm al-Qura (Makkah)';
      case WaqtCalcMethod.egyptian:
        return isBn ? 'মিশরীয় জেনারেল অথরিটি' : 'Egyptian General Authority';
      case WaqtCalcMethod.singapore:
        return isBn ? 'সিঙ্গাপুর / দক্ষিণ-পূর্ব এশিয়া' : 'Singapore / SE Asia';
    }
  }

  String formatDigits(String input) {
    if (!isBn) return input;
    const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    var result = input;
    for (var i = 0; i < 10; i++) {
      result = result.replaceAll(en[i], bn[i]);
    }
    return result;
  }

  String formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final isPm = dt.hour >= 12;
    final period = isBn ? (isPm ? 'অপরাহ্ণ' : 'পূর্বাহ্ণ') : (isPm ? 'PM' : 'AM');
    return '${formatDigits('$hour12:$min')} $period';
  }

  String formatTimeShort(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    return formatDigits('$hour12:$min');
  }

  /// Formats a start–end time range with explicit AM/PM (collapsing duplicate period in EN).
  String formatTimeRange(DateTime start, DateTime end) {
    final samePeriod = (start.hour >= 12) == (end.hour >= 12);
    if (samePeriod) {
      return '${formatTimeShort(start)}–${formatTime(end)}';
    }
    return '${formatTime(start)} – ${formatTime(end)}';
  }

  String formatDuration(Duration d) {
    final clamped = d.isNegative ? Duration.zero : d;
    final h = clamped.inHours;
    final m = clamped.inMinutes.remainder(60);
    final s = clamped.inSeconds.remainder(60);
    final raw =
        '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    return formatDigits(raw);
  }

  String formatHijri(int day, int month, int year) {
    const enMonths = [
      'Muharram',
      'Safar',
      'Rabi al-Awwal',
      'Rabi al-Thani',
      'Jumada al-Ula',
      'Jumada al-Thani',
      'Rajab',
      'Sha\'ban',
      'Ramadan',
      'Shawwal',
      'Dhu al-Qi\'dah',
      'Dhu al-Hijjah',
    ];
    const bnMonths = [
      'মুহাররম',
      'সফর',
      'রবিউল আউয়াল',
      'রবিউস সানি',
      'জমাদিউল আউয়াল',
      'জমাদিউস সানি',
      'রজব',
      'শাবান',
      'রমজান',
      'শাওয়াল',
      'জিলকদ',
      'জিলহজ',
    ];
    final idx = (month - 1).clamp(0, 11);
    final mName = isBn ? bnMonths[idx] : enMonths[idx];
    return '${formatDigits('$day')} $mName ${formatDigits('$year')}';
  }

  String formatBanglaDate(int day, int month, int year) {
    const enMonths = [
      'Boishakh', 'Joishtho', 'Asharh', 'Srabon', 'Bhadro', 'Ashwin',
      'Kartik', 'Agrahayan', 'Poush', 'Magh', 'Falgun', 'Chaitra',
    ];
    const bnMonths = [
      'বৈশাখ', 'জ্যৈষ্ঠ', 'আষাঢ়', 'শ্রাবণ', 'ভাদ্র', 'আশ্বিন',
      'কার্তিক', 'অগ্রহায়ণ', 'পৌষ', 'মাঘ', 'ফাল্গুন', 'চৈত্র',
    ];
    final idx = (month - 1).clamp(0, 11);
    final mName = isBn ? bnMonths[idx] : enMonths[idx];
    return '${formatDigits('$day')} $mName ${formatDigits('$year')}';
  }

  String formatGregorian(DateTime dt) {
    const enDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const bnDays = ['সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র', 'শনি', 'রবি'];
    const enMonths = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    const bnMonths = [
      'জানু', 'ফেব্রু', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
      'জুলাই', 'আগস্ট', 'সেপ্টে', 'অক্টো', 'নভে', 'ডিসে',
    ];
    final dName = isBn ? bnDays[dt.weekday - 1] : enDays[dt.weekday - 1];
    final mName = isBn ? bnMonths[dt.month - 1] : enMonths[dt.month - 1];
    return '$dName, ${formatDigits('${dt.day}')} $mName ${formatDigits('${dt.year}')}';
  }

  // Qibla status & calibration
  String get qiblaSensorActive => isBn ? 'সেন্সর সক্রিয়' : 'Sensor active';
  String get qiblaSensorWaiting => isBn ? 'সেন্সর যাচাই হচ্ছে...' : 'Checking sensor...';
  String get qiblaAccuracyHigh => isBn ? 'নির্ভুলতা: উচ্চ' : 'Accuracy: High';
  String get qiblaAccuracyMedium => isBn ? 'নির্ভুলতা: মাঝারি' : 'Accuracy: Medium';
  String get qiblaAccuracyLow => isBn ? 'নির্ভুলতা: কম (ক্যালিব্রেট করুন)' : 'Accuracy: Low (Calibrate)';
  String get qiblaCalibrationTitle => isBn ? 'কম্পাস ক্যালিব্রেশন নির্দেশিকা' : 'Compass Calibration Guide';
  String get qiblaCalibrationStep1 => isBn
      ? '১. ফোনটি হাতে ধরে বাতাসে ৮ (আট) আকৃতিতে ৩–৪ বার ঘোরান।'
      : '1. Move your phone in a smooth figure-8 pattern 3–4 times.';
  String get qiblaCalibrationStep2 => isBn
      ? '২. ম্যাগনেট, ধাতব বস্তু, ল্যাপটপ বা স্পিকার থেকে দূরে রাখুন।'
      : '2. Keep away from magnets, metal objects, laptops, or speakers.';
  String get qiblaCalibrationStep3 => isBn
      ? '৩. নির্ভুল দিকের জন্য ফোনটি মাটির সমান্তরালে (সমতলে) ধরুন।'
      : '3. Hold the phone flat and level with the ground.';
  String get qiblaTurnLeft => isBn ? 'বামে ঘোরান' : 'Turn left';
  String get qiblaTurnRight => isBn ? 'ডানে ঘোরান' : 'Turn right';
  String get qiblaCalibrateBtn => isBn ? 'ক্যালিব্রেট' : 'Calibrate';
  String get qiblaGotIt => isBn ? 'বুঝেছি' : 'Got it';
  String get qiblaDegreeAway => isBn ? 'বাকি' : 'away';

  // Per-prayer sound modes
  String get alertSoundLabel => isBn ? 'অ্যালার্ট সাউন্ড' : 'Alert Sound';
  String soundLabel(NotificationSoundMode mode) {
    return switch (mode) {
      NotificationSoundMode.silent => isBn ? 'নীরব' : 'Silent',
      NotificationSoundMode.system => isBn ? 'সিস্টেম' : 'System',
      NotificationSoundMode.azanChime => isBn ? 'তাকবীর' : 'Takbir',
      NotificationSoundMode.shortAzan => isBn ? 'সংক্ষিপ্ত আজান' : 'Short Azan',
    };
  }

  // Widget theme & ongoing notification
  String get widgetThemeLabel => isBn ? 'হোম উইজেট থিম' : 'Home Widget Theme';
  String widgetThemeName(WidgetThemeMode mode) {
    return switch (mode) {
      WidgetThemeMode.emerald => isBn ? 'এমেরাল্ড' : 'Emerald',
      WidgetThemeMode.light => isBn ? 'লাইট' : 'Light',
      WidgetThemeMode.dark => isBn ? 'ডার্ক' : 'Dark',
    };
  }

  String get ongoingWaqtLabel => isBn ? 'স্থায়ী ওয়াক্ত নোটিফিকেশন' : 'Ongoing Waqt Notification';
  String get ongoingWaqtDesc => isBn
      ? 'নোটিফিকেশন বারে বর্তমান ওয়াক্ত ও পরবর্তী নামাজ দেখান'
      : 'Pin current Waqt & next prayer in status bar';

  // GPS auto-location
  String get useGpsLocation => isBn ? 'GPS দিয়ে অবস্থান খুঁজুন' : 'Use GPS Location';
  String get detectingLocation => isBn ? 'অবস্থান নির্ণয় হচ্ছে...' : 'Detecting location...';
  String get gpsUpdatedPrefix => isBn ? 'নিকটস্থ শহর:' : 'Nearest city:';
  String get gpsFailed => isBn
      ? 'GPS অবস্থান পাওয়া যায়নি — তালিকা থেকে শহর বাছুন।'
      : 'Could not detect GPS location — pick a city below.';

  // Ramadan & Fasting Tracker
  String get ramadanTracker => isBn ? 'রমজান ও রোজা' : 'Ramadan & Fasting';
  String get ramadanTrackerSub => isBn ? 'কাউন্টডাউন, সেহরি-ইফতার ও রোজার লগ' : 'Countdown, calendar & fasting log';
  String get daysToRamadan => isBn ? 'রমজান শুরু হতে বাকি' : 'Days until Ramadan';
  String get ramadanDayLabel => isBn ? 'রমজানের দিন' : 'Ramadan Day';
  String get fastedLabel => isBn ? 'রোজা রেখেছেন' : 'Fasted';
  String get dayCol => isBn ? 'দিন' : 'Day';
  String get dateCol => isBn ? 'তারিখ' : 'Date';

  // Salah & Qaza Tracker
  String get salahTracker => isBn ? 'নামাজ ও কাজা' : 'Salah & Qaza';
  String get salahTrackerSub => isBn ? 'দৈনিক ৫ ওয়াক্ত ও সাপ্তাহিক সারাংশ' : 'Daily checklist & weekly summary';
  String get weeklyConsistency => isBn ? 'গত ৭ দিনের ধারাবাহিকতা' : 'Last 7 days consistency';
  String get statusNone => isBn ? '—' : '—';
  String get statusOffered => isBn ? 'আদায়' : 'Offered';
  String get statusJamat => isBn ? 'জামাত' : 'Jam\'at';
  String get statusMissed => isBn ? 'মিস' : 'Missed';
  String get qazaCounterTitle => isBn ? 'কাজা হিসাব' : 'Qaza Counter';
  String get offerOneQaza => isBn ? '১ কাজা আদায়' : 'Pray 1';

  // Monthly Timetable
  String get monthlyTimetable => isBn ? 'মাসিক সময়সূচি' : 'Monthly Timetable';
  String get monthlyTimetableSub => isBn ? 'পূর্ণ মাসের তালিকা ও এক্সপোর্ট' : 'Full month table & export';
  String get exportCsv => isBn ? 'এক্সপোর্ট' : 'Export';
  String get exportedCopied => isBn ? 'মাসিক সময়সূচি কপি হয়েছে' : 'Monthly timetable copied to clipboard';

  // Share as Image Card
  String get shareCard => isBn ? 'কার্ড শেয়ার' : 'Share Card';
  String get shareImage => isBn ? 'ছবি শেয়ার করুন' : 'Share Image';
  String get shareCardTitle => isBn ? 'শেয়ার প্রিভিউ' : 'Share Preview';
  String get shareFailed => isBn ? 'শেয়ার করা যায়নি — টেক্সট কপি হয়েছে' : 'Could not share image — text copied';

  // Asma-ul-Husna (99 Names)
  String get asmaTitle => isBn ? 'আসমাউল হুসনা' : '99 Names of Allah';
  String get asmaSub => isBn ? 'আল্লাহর ৯৯টি গুণবাচক নাম ও অর্থ' : 'Arabic names with meanings';
  String get searchNames => isBn ? 'নাম বা অর্থ খুঁজুন...' : 'Search name or meaning...';

  // Jumu'ah Checklist
  String get jumuahChecklistTitle => isBn ? 'জুমার সুন্নাহ চেকলিস্ট' : 'Jumu\'ah Sunnah Checklist';
  String get jumuahGhusl => isBn ? 'গোসল ও পবিত্রতা অর্জন' : 'Take Ghusl & freshen up';
  String get jumuahKahf => isBn ? 'সূরা আল-কাহফ তিলাওয়াত' : 'Recite Surah Al-Kahf';
  String get jumuahDurood => isBn ? 'বেশি বেশি দরুদ শরিফ পাঠ' : 'Send abundant Durood Sharif';
  String get jumuahEarly => isBn ? 'আগেভাগে মসজিদে যাওয়া' : 'Arrive early to the mosque';
  String get jumuahMiswak => isBn ? 'সুগন্ধি ও মিসওয়াক ব্যবহার' : 'Use miswak & perfume (Attar)';

  // Surah Reader
  String get surahReader => isBn ? 'সূরা পাঠক' : 'Essential Surahs';
  String get surahReaderSub => isBn ? 'কাহফ, ইয়াসিন ও মুলক (বাংলা ও ইংরেজি)' : 'Al-Kahf, Yaseen & Al-Mulk';
  String get ayatLabel => isBn ? 'আয়াত' : 'Ayat';

  // Quran Khatam / Daily Goal
  String get quranGoalTitle => isBn ? 'কুরআন তিলাওয়াত লক্ষ্য' : 'Quran Reading Goal';
  String get quranGoalSub => isBn ? 'দৈনিক পৃষ্ঠা ও খতম অগ্রগতি' : 'Daily pages & Khatam progress';
  String get totalPagesRead => isBn ? 'মোট পড়া হয়েছে' : 'Total Pages Read';
  String get dailyGoalLabel => isBn ? 'দৈনিক লক্ষ্য (পৃষ্ঠা)' : 'Daily Goal (pages)';
  String get todayProgressLabel => isBn ? 'আজকের অগ্রগতি' : 'Today\'s Progress';
  String get juzLabel => isBn ? 'পারা' : 'Juz';
  String get pagesLabel => isBn ? 'পৃষ্ঠা' : 'pages';
  String get addOnePage => isBn ? '+১ পৃষ্ঠা' : '+1 page';
  String get addFourPages => isBn ? '+৪ পৃষ্ঠা' : '+4 pages';
  String get goalComplete => isBn ? 'মাশাআল্লাহ! আজকের লক্ষ্য পূর্ণ' : 'MashaAllah! Today\'s goal done';
  String get markGoalReset => isBn ? 'অগ্রগতি রিসেট' : 'Reset progress';

  // Daily Aml (5-circle tracker)
  String get amlHeader => isBn ? 'আজকের আমল' : 'Today\'s Aml';
  String get amlHeadline =>
      isBn ? 'হোক অল্প আমল, কিন্তু নিয়মিত' : 'Small deeds, done consistently';
  String get amlSubtitle => isBn
      ? 'আল্লাহর সাথে সম্পর্ক হোক আরেকটু গভীর।'
      : 'Grow a little closer to Allah each day.';
  String amlName(AmlCategory cat) {
    return switch (cat) {
      AmlCategory.quran => isBn ? 'কুরআন' : 'Quran',
      AmlCategory.hadith => isBn ? 'হাদিস' : 'Hadith',
      AmlCategory.durood => isBn ? 'দরুদ' : 'Durood',
      AmlCategory.istighfar => isBn ? 'ইস্তেগফার' : 'Istighfar',
      AmlCategory.zikr => isBn ? 'যিকির' : 'Zikr',
    };
  }

  String amlCta(AmlCategory? next) {
    if (next == null) {
      return isBn
          ? 'মাশাআল্লাহ! আজকের সব আমল সম্পন্ন'
          : 'MashaAllah! All 5 completed';
    }
    return switch (next) {
      AmlCategory.quran => isBn ? 'কুরআন দিয়ে শুরু করি' : 'Start with Quran',
      AmlCategory.hadith => isBn ? 'আজকের হাদিস পড়ি' : 'Read Today\'s Hadith',
      AmlCategory.durood => isBn ? 'দরুদ দিয়ে চালিয়ে যাই' : 'Continue with Durood',
      AmlCategory.istighfar => isBn ? 'ইস্তেগফার পড়ি' : 'Continue with Istighfar',
      AmlCategory.zikr => isBn ? 'যিকির দিয়ে শেষ করি' : 'Finish with Zikr',
    };
  }

  String get todayHadithLabel => isBn ? 'আজকের হাদিস' : 'Today\'s Hadith';
  String get markAsRead => isBn ? 'পড়েছি' : 'Mark as Read';
  String get alreadyRead => isBn ? 'পড়া হয়েছে' : 'Completed';
  String get amlTargetsTitle => isBn ? 'আমলের লক্ষ্য ও অগ্রগতি' : 'Aml Targets & Progress';
  String get amlStreakLabel => isBn ? 'দিন ধারাবাহিক' : 'day streak';
  String todayAmlSubtitle(AmlCategory cat) =>
      isBn ? 'আজকের ${amlName(cat)}' : "Today's ${amlName(cat)}";
  String get amlStreakNote => isBn
      ? 'অন্তত ১টি আমল পূর্ণ হলেই দিনটি ধারাবাহিকতায় গণনা হয়।'
      : 'Any day with at least 1 completed aml counts toward your streak.';
  String get resetTodayAml => isBn ? 'আজকের হিসাব রিসেট' : 'Reset Today';
  String get resetTodayAmlConfirmTitle =>
      isBn ? 'আজকের আমল রিসেট করবেন?' : "Reset today's Aml?";
  String get resetTodayAmlConfirmBody => isBn
      ? 'আজকের ৫টি আমলের গণনা শূন্য হবে। আগের দিনের ইতিহাস ও মোট কুরআন খতম অগ্রগতি নিরাপদ থাকবে।'
      : "This clears today's 5 Aml counters. Previous days and overall Quran Khatam progress stay safe.";
  String resetAmlCatConfirmBody(AmlCategory cat) => isBn
      ? 'আজকের ${amlName(cat)} গণনা শূন্য করবেন?'
      : "Reset today's ${amlName(cat)} count to zero?";
  String get resetQuranConfirmTitle =>
      isBn ? 'কুরআন অগ্রগতি রিসেট করবেন?' : 'Reset Quran progress?';
  String get resetQuranConfirmBody => isBn
      ? 'এতে আপনার মোট পঠিত পৃষ্ঠা এবং আজকের লক্ষ্য গণনা শূন্য হয়ে যাবে।'
      : "This will reset your total pages read and today's goal count to zero.";
  String setTargetTitle(AmlCategory cat) =>
      isBn ? '${amlName(cat)} লক্ষ্য নির্ধারণ' : 'Set ${amlName(cat)} target';

  String get sectionAbout => isBn ? 'পরিচিতি' : 'ABOUT';
  String get developerLabel => isBn ? 'ডেভেলপার' : 'Developer';
  String get developerSocial => isBn ? 'ফেসবুক' : 'Facebook';
  String get linkCopiedFallback => isBn ? 'লিংক কপি হয়েছে' : 'Profile link copied';
  String get aboutVersion => isBn ? 'সংস্করণ ০.৬.১' : 'Version 0.6.1';

  // Navigation & search
  String get tabInsights => isBn ? 'অগ্রগতি' : 'Insights';
  String get search => isBn ? 'খুঁজুন' : 'Search';
  String get searchEverything =>
      isBn ? 'দোয়া, আয়াত, নাম বা টুল খুঁজুন...' : 'Search duas, ayahs, names, tools...';
  String get searchHint => isBn
      ? 'দোয়া, সূরার আয়াত, হাদিস, আল্লাহর নাম ও টুলস — সব এক জায়গায় খুঁজুন।'
      : 'Find duas, surah ayahs, hadith, the 99 Names and tools in one place.';
  String get noResults => isBn ? 'কিছু পাওয়া যায়নি' : 'No results found';
  String get groupReadLearn => isBn ? 'পড়ুন ও শিখুন' : 'Read & learn';
  String get groupWorship => isBn ? 'ইবাদত' : 'Worship';
  String get groupPlan => isBn ? 'পরিকল্পনা' : 'Plan';
  String get groupApp => isBn ? 'অ্যাপ' : 'App';
  String get ayahsGroup => isBn ? 'আয়াত' : 'Ayahs';
  String get hadithGroup => isBn ? 'হাদিস' : 'Hadith';

  // Quick prayer log
  String get quickLogTitle => isBn ? 'আজকের নামাজ' : 'Today\'s Salah';
  String get quickLogHint => isBn
      ? 'ট্যাপ করুন: আদায় → জামাত → মুছুন'
      : 'Tap to log: Offered → Jam\'at → Clear';
  String get notDueYet => isBn ? 'এখনো ওয়াক্ত হয়নি' : 'Not time yet';

  // Insights
  String get insightsTitle => isBn ? 'আপনার অগ্রগতি' : 'Your Insights';
  String get insightsEmpty => isBn
      ? 'আজকের ট্যাব থেকে নামাজ লগ করুন — এখানে আপনার ধারাবাহিকতা ও অগ্রগতি দেখা যাবে।'
      : 'Log your prayers from the Today tab and your streaks and trends will appear here.';
  String get currentStreak => isBn ? 'চলমান ধারা' : 'Current streak';
  String get bestStreak => isBn ? 'সেরা ধারা' : 'Best streak';
  String get streakRule =>
      isBn ? 'যেদিন ৫ ওয়াক্ত আদায় হয়েছে, সেদিন গণনা হয়।' : 'A day counts when all 5 prayers are logged.';
  String get completion => isBn ? 'আদায়ের হার' : 'Prayed';
  String get inJamat => isBn ? 'জামাতে' : 'In Jam\'at';
  String get last35Days => isBn ? 'গত ৩৫ দিন' : 'Last 35 days';
  String get byPrayer => isBn ? 'ওয়াক্ত অনুযায়ী' : 'By prayer';
  String get less => isBn ? 'কম' : 'Less';
  String get more => isBn ? 'বেশি' : 'More';
  String get achievements => isBn ? 'অর্জন' : 'Achievements';
  String get openSalahLog => isBn ? 'পূর্ণ লগ' : 'Full log';
  String heatmapDay(String date, int prayed) => isBn
      ? '$date: ৫ ওয়াক্তের মধ্যে ${formatDigits('$prayed')}'
      : '$date: $prayed of 5';
  String achievementName(String id) => switch (id) {
        'streak7' => isBn ? '৭ দিন পূর্ণ' : '7 full days',
        'streak30' => isBn ? '৩০ দিন পূর্ণ' : '30 full days',
        'jamat40' => isBn ? '৪০ ওয়াক্ত জামাতে' : '40 in Jam\'at',
        'prayed100' => isBn ? '১০০ ওয়াক্ত নামাজ' : '100 prayers',
        'tasbih1000' => isBn ? '১,০০০ তসবিহ' : '1,000 Tasbih',
        'khatam' => isBn ? 'কুরআন খতম' : 'Quran Khatam',
        _ => id,
      };

  // Hijri calendar
  String get hijriCalendar => isBn ? 'হিজরি ক্যালেন্ডার' : 'Hijri Calendar';
  String get hijriCalendarSub =>
      isBn ? 'বিশেষ দিন ও আইয়ামে বীজ' : 'Key dates & white-day fasts';
  String get upcomingEvents => isBn ? 'আসন্ন দিনগুলো' : 'Upcoming';
  String get whiteDays => isBn ? 'আইয়ামে বীজ (নফল রোজা)' : 'White days (optional fast)';
  String get specialDay => isBn ? 'বিশেষ দিন' : 'Key date';
  String get moonNote => isBn
      ? 'রাতগুলো (শবে মেরাজ, বরাত, কদর) আগের সন্ধ্যা থেকে শুরু হয়। তারিখগুলো হিসাব করা। চাঁদ দেখার ওপর ১ দিন কমবেশি হতে পারে — সেটিংসে সমন্বয় করুন।'
      : 'Blessed nights (Shab) begin the evening before the date shown. Dates are calculated and can differ by a day from local moon sighting. Adjust in Settings.';
  String daysAway(int n) => n == 0
      ? tabToday
      : n == 1
          ? (isBn ? 'আগামীকাল' : 'Tomorrow')
          : (isBn ? '${formatDigits('$n')} দিন বাকি' : 'in $n days');
  List<String> get weekdayInitials => isBn
      ? const ['রবি', 'সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র', 'শনি']
      : const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  String hijriMonthYear(int month, int year) =>
      formatHijri(1, month, year).split(' ').skip(1).join(' ');

  // Zakat
  String get zakatTitle => isBn ? 'যাকাত ক্যালকুলেটর' : 'Zakat Calculator';
  String get zakatSub =>
      isBn ? 'নিসাব ও ২.৫% হিসাব' : 'Nisab check & 2.5% due';
  String get zakatDue => isBn ? 'প্রদেয় যাকাত' : 'Zakat due';
  String get zakatNet => isBn ? 'নিট সম্পদ' : 'Net assets';
  String get nisab => isBn ? 'নিসাব' : 'Nisab';
  String get nisabNeedPrice => isBn
      ? 'নিসাব জানতে নির্বাচিত ধাতুর বর্তমান দাম লিখুন'
      : 'Enter today\'s price of the chosen metal to find the Nisab';
  String get belowNisab =>
      isBn ? 'সম্পদ নিসাবের নিচে — যাকাত ফরজ নয়' : 'Below Nisab — no Zakat due';
  String get aboveNisab =>
      isBn ? 'নিসাব পূর্ণ হয়েছে' : 'Nisab reached';
  String get zakatMissingPrice => isBn
      ? 'সোনা/রুপার দাম লেখা হয়নি, তাই হিসাবে ধরা হয়নি।'
      : 'Gold or silver without a price is not counted yet.';
  String get nisabBasis => isBn ? 'নিসাবের ভিত্তি' : 'Nisab based on';
  String get gold => isBn ? 'সোনা' : 'Gold';
  String get silver => isBn ? 'রুপা' : 'Silver';
  String get weightUnit => isBn ? 'ওজনের একক' : 'Weight unit';
  String get bhori => isBn ? 'ভরি' : 'Bhori';
  String get gram => isBn ? 'গ্রাম' : 'Gram';
  String get assets => isBn ? 'সম্পদ' : 'Assets';
  String get zakatCash => isBn ? 'নগদ ও ব্যাংক' : 'Cash & bank';
  String get zakatBusiness => isBn ? 'ব্যবসার পণ্য' : 'Business goods';
  String get zakatReceivables => isBn ? 'পাওনা টাকা' : 'Money owed to you';
  String get zakatDebts => isBn ? 'পরিশোধযোগ্য ঋণ' : 'Debts due now';
  String weightOf(String metal, String unit) => '$metal ($unit)';
  String pricePer(String unit) => isBn ? 'প্রতি $unit দাম' : 'Price per $unit';
  String get zakatNote => isBn
      ? 'এটি একটি সহায়ক হিসাব। সম্পদ এক চান্দ্র বছর থাকতে হবে। বিশেষ ক্ষেত্রে আলেমের পরামর্শ নিন।'
      : 'A guide only. Wealth must be held for one lunar year. Ask a scholar about special cases.';
  String get clearAll => isBn ? 'সব মুছুন' : 'Clear all';

  /// Whole-number money with separators: lakh/crore grouping in Bangla.
  String formatMoney(double v) {
    final digits = v.round().toString();
    if (digits.length <= 3) return formatDigits(digits);
    final tail = digits.substring(digits.length - 3);
    var head = digits.substring(0, digits.length - 3);
    final size = isBn ? 2 : 3;
    final groups = <String>[];
    while (head.length > size) {
      groups.insert(0, head.substring(head.length - size));
      head = head.substring(0, head.length - size);
    }
    return formatDigits([head, ...groups, tail].join(','));
  }

  // Surah bookmarks
  String get bookmark => isBn ? 'বুকমার্ক' : 'Bookmark';
  String get bookmarks => isBn ? 'বুকমার্ক' : 'Bookmarks';
  String get markLastRead => isBn ? 'এ পর্যন্ত পড়েছি' : 'Mark as last read';
  String get showTranslation => isBn ? 'অনুবাদ দেখান' : 'Show translation';
  String get hideTranslation => isBn ? 'অনুবাদ লুকান' : 'Hide translation';
  String continueFrom(int ayah) => isBn
      ? 'আয়াত ${formatDigits('$ayah')} থেকে পড়ুন'
      : 'Continue from ayah $ayah';

  // Appearance
  String get accentLabel => isBn ? 'অ্যাপের রঙ' : 'Accent colour';
  String accentName(AccentPalette p) => switch (p) {
        AccentPalette.emerald => isBn ? 'পান্না' : 'Emerald',
        AccentPalette.sapphire => isBn ? 'নীলা' : 'Sapphire',
        AccentPalette.amethyst => isBn ? 'বেগুনি' : 'Amethyst',
        AccentPalette.rosewood => isBn ? 'গোলাপি' : 'Rosewood',
      };
  String get glassEffects => isBn ? 'গ্লাস ইফেক্ট' : 'Glass effects';
  String get glassEffectsDesc => isBn
      ? 'ফোন ধীর মনে হলে বা ব্যাটারি বাঁচাতে বন্ধ করুন'
      : 'Turn off for a solid look, slower phones or battery saving';

  // Backup
  String get sectionBackup => isBn ? 'ব্যাকআপ' : 'BACKUP';
  String get backupExport => isBn ? 'ব্যাকআপ শেয়ার করুন' : 'Share a backup';
  String get backupExportSub => isBn
      ? 'সেটিংস, নামাজের লগ, রোজা ও বুকমার্ক — একটি ফাইলে'
      : 'Settings, prayer log, fasts and bookmarks in one file';
  String get backupImport => isBn ? 'ব্যাকআপ ফিরিয়ে আনুন' : 'Restore a backup';
  String get backupImportSub =>
      isBn ? 'ব্যাকআপ ফাইলের লেখা পেস্ট করুন' : 'Paste the text of a backup file';
  String get backupPasteHint => isBn ? 'এখানে পেস্ট করুন' : 'Paste backup here';
  String get paste => isBn ? 'পেস্ট' : 'Paste';
  String get restore => isBn ? 'ফিরিয়ে আনুন' : 'Restore';
  String get backupReplaceWarning => isBn
      ? 'এতে এই ফোনে থাকা Waqt-এর বর্তমান তথ্য বদলে যাবে।'
      : 'This replaces the Waqt data currently on this phone.';
  String get backupRestored => isBn ? 'ব্যাকআপ ফিরিয়ে আনা হয়েছে' : 'Backup restored';
  String get backupInvalid =>
      isBn ? 'এটি সঠিক Waqt ব্যাকআপ নয়' : 'That is not a valid Waqt backup';
  String get backupCopied => isBn
      ? 'শেয়ার করা যায়নি — ব্যাকআপ কপি হয়েছে'
      : 'Could not share — backup copied instead';
}
