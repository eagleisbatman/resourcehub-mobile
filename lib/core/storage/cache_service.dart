import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';

class CacheService {
  static const String _dashboardBox = 'dashboard_cache';
  static const String _projectsBox = 'projects_cache';
  static const String _resourcesBox = 'resources_cache';
  static const String _allocationsBox = 'allocations_cache';

  static const Duration dashboardCacheDuration = Duration(minutes: 5);
  static const Duration listCacheDuration = Duration(minutes: 10);

  Future<void> init() async {
    await Hive.openBox(_dashboardBox);
    await Hive.openBox(_projectsBox);
    await Hive.openBox(_resourcesBox);
    await Hive.openBox(_allocationsBox);
  }

  Future<void> cacheDashboard(Map<String, dynamic> data) async {
    final box = Hive.box(_dashboardBox);
    await box.put('data', jsonEncode(data));
    await box.put('timestamp', DateTime.now().millisecondsSinceEpoch);
  }

  Future<Map<String, dynamic>?> getCachedDashboard() async {
    final box = Hive.box(_dashboardBox);
    final timestamp = box.get('timestamp') as int?;
    if (timestamp == null) return null;

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    if (DateTime.now().difference(cacheTime) > dashboardCacheDuration) {
      return null;
    }

    final data = box.get('data') as String?;
    if (data == null) return null;

    return jsonDecode(data) as Map<String, dynamic>;
  }

  Future<void> cacheProjects(List<dynamic> data) async {
    final box = Hive.box(_projectsBox);
    await box.put('data', jsonEncode(data));
    await box.put('timestamp', DateTime.now().millisecondsSinceEpoch);
  }

  Future<List<dynamic>?> getCachedProjects() async {
    final box = Hive.box(_projectsBox);
    final timestamp = box.get('timestamp') as int?;
    if (timestamp == null) return null;

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    if (DateTime.now().difference(cacheTime) > listCacheDuration) {
      return null;
    }

    final data = box.get('data') as String?;
    if (data == null) return null;

    return jsonDecode(data) as List<dynamic>;
  }

  Future<void> cacheResources(List<dynamic> data) async {
    final box = Hive.box(_resourcesBox);
    await box.put('data', jsonEncode(data));
    await box.put('timestamp', DateTime.now().millisecondsSinceEpoch);
  }

  Future<List<dynamic>?> getCachedResources() async {
    final box = Hive.box(_resourcesBox);
    final timestamp = box.get('timestamp') as int?;
    if (timestamp == null) return null;

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    if (DateTime.now().difference(cacheTime) > listCacheDuration) {
      return null;
    }

    final data = box.get('data') as String?;
    if (data == null) return null;

    return jsonDecode(data) as List<dynamic>;
  }

  Future<void> cacheAllocations(String key, List<dynamic> data) async {
    final box = Hive.box(_allocationsBox);
    await box.put(key, jsonEncode(data));
    await box.put('${key}_timestamp', DateTime.now().millisecondsSinceEpoch);
  }

  Future<List<dynamic>?> getCachedAllocations(String key) async {
    final box = Hive.box(_allocationsBox);
    final timestamp = box.get('${key}_timestamp') as int?;
    if (timestamp == null) return null;

    final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    if (DateTime.now().difference(cacheTime) > listCacheDuration) {
      return null;
    }

    final data = box.get(key) as String?;
    if (data == null) return null;

    return jsonDecode(data) as List<dynamic>;
  }

  Future<void> clearCache() async {
    await Hive.box(_dashboardBox).clear();
    await Hive.box(_projectsBox).clear();
    await Hive.box(_resourcesBox).clear();
    await Hive.box(_allocationsBox).clear();
  }
}

final cacheServiceProvider = Provider<CacheService>((ref) {
  return CacheService();
});

