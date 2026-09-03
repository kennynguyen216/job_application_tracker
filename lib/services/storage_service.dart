import 'package:hive_flutter/hive_flutter.dart';

import '../models/job_application.dart';

class StorageService {
  static const boxName = 'job_applications';
  static const dataKey = 'applications';

  Future<void> initialize() => Hive.initFlutter();

  Future<Box<dynamic>> _box() => Hive.openBox<dynamic>(boxName);

  Future<List<JobApplication>> loadApplications() async {
    final box = await _box();
    final saved = box.get(dataKey, defaultValue: <dynamic>[]) as List<dynamic>;
    return saved
        .map((item) => JobApplication.fromMap(item as Map<dynamic, dynamic>))
        .toList();
  }

  Future<void> saveApplications(List<JobApplication> applications) async {
    final box = await _box();
    await box.put(dataKey, applications.map((item) => item.toMap()).toList());
  }
}
