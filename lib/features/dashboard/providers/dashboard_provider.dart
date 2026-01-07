import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/storage/cache_service.dart';
import 'dart:io';

class DashboardData {
  final int totalProjects;
  final int activeProjects;
  final int totalResources;
  final int activeResources;
  final int totalAllocations;
  final double monthlyUtilization;
  final double totalPlannedHours;
  final double totalActualHours;

  DashboardData({
    required this.totalProjects,
    required this.activeProjects,
    required this.totalResources,
    required this.activeResources,
    required this.totalAllocations,
    required this.monthlyUtilization,
    required this.totalPlannedHours,
    required this.totalActualHours,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      totalProjects: json['totalProjects'] ?? 0,
      activeProjects: json['activeProjects'] ?? 0,
      totalResources: json['totalResources'] ?? 0,
      activeResources: json['activeResources'] ?? 0,
      totalAllocations: json['totalAllocations'] ?? 0,
      monthlyUtilization: (json['monthlyUtilization'] ?? 0).toDouble(),
      totalPlannedHours: (json['totalPlannedHours'] ?? 0).toDouble(),
      totalActualHours: (json['totalActualHours'] ?? 0).toDouble(),
    );
  }
}

final dashboardProvider = FutureProvider<DashboardData>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final cacheService = ref.watch(cacheServiceProvider);

  try {
    final response = await apiClient.get('/api/dashboard/overview');
    final data = response.data['data'] as Map<String, dynamic>;
    await cacheService.cacheDashboard(data);
    return DashboardData.fromJson(data);
  } on SocketException {
    final cached = await cacheService.getCachedDashboard();
    if (cached != null) {
      return DashboardData.fromJson(cached);
    }
    rethrow;
  } catch (e) {
    final cached = await cacheService.getCachedDashboard();
    if (cached != null) {
      return DashboardData.fromJson(cached);
    }
    rethrow;
  }
});
