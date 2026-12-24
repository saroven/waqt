class LocationEntry {
  final String id;
  final String name;
  final String nameBn;
  final String country;
  final String region;
  final double lat;
  final double lon;
  final String tz;
  final double offsetHours;

  const LocationEntry({
    required this.id,
    required this.name,
    required this.nameBn,
    required this.country,
    required this.region,
    required this.lat,
    required this.lon,
    required this.tz,
    required this.offsetHours,
  });

  factory LocationEntry.fromJson(Map<String, dynamic> json) {
    return LocationEntry(
      id: json['id'] as String,
      name: json['name'] as String,
      nameBn: json['nameBn'] as String,
      country: json['country'] as String,
      region: json['region'] as String,
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
      tz: json['tz'] as String,
      offsetHours: (json['offsetHours'] as num).toDouble(),
    );
  }

  String displayName(bool isBangla) => isBangla ? nameBn : name;

  static const LocationEntry defaultDhaka = LocationEntry(
    id: 'bd_dhaka',
    name: 'Dhaka',
    nameBn: 'ঢাকা',
    country: 'Bangladesh',
    region: 'Dhaka',
    lat: 23.8103,
    lon: 90.4125,
    tz: 'Asia/Dhaka',
    offsetHours: 6,
  );
}
