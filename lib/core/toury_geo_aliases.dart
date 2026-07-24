import 'package:cloud_firestore/cloud_firestore.dart';

/// يحوّل مراجع القرى/المناطق القديمة في السعودية إلى المعرفات الـ canonical.
/// مثال: villages/city_makkah → villages/city_sa_makkah
DocumentReference touryCanonicalVillageRef(DocumentReference village) {
  final id = village.id;
  if (id.startsWith('city_sa_') ||
      id.startsWith('city_kg_') ||
      id.startsWith('city_uz_') ||
      id.startsWith('city_ru_')) {
    return village;
  }
  final legacyCity = RegExp(r'^city_(.+)$').firstMatch(id);
  if (legacyCity != null) {
    final slug = legacyCity.group(1)!;
    // hubs that map 1:1 to region hub slug under city_sa_*
    return FirebaseFirestore.instance
        .collection('villages')
        .doc('city_sa_$slug');
  }
  return village;
}

DocumentReference touryCanonicalRegionRef(DocumentReference region) {
  final id = region.id;
  if (id.startsWith('region_sa_') ||
      id.startsWith('region_kg_') ||
      id.startsWith('region_uz_') ||
      id.startsWith('region_ru_')) {
    return region;
  }
  final legacy = RegExp(r'^region_(.+)$').firstMatch(id);
  if (legacy != null) {
    return FirebaseFirestore.instance
        .collection('cities')
        .doc('region_sa_${legacy.group(1)}');
  }
  return region;
}
