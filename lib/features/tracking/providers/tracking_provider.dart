import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';

class Allocation {
  final String id;
  final String projectId;
  final String projectName;
  final String roleId;
  final String roleName;
  final int year;
  final int month;
  final int week;
  final double plannedHours;
  final double actualHours;
  final List<String> resourceIds;

  Allocation({
    required this.id,
    required this.projectId,
    required this.projectName,
    required this.roleId,
    required this.roleName,
    required this.year,
    required this.month,
    required this.week,
    required this.plannedHours,
    required this.actualHours,
    required this.resourceIds,
  });

  factory Allocation.fromJson(Map<String, dynamic> json) {
    return Allocation(
      id: json['id'],
      projectId: json['projectId'],
      projectName: json['project']?['name'] ?? '',
      roleId: json['roleId'],
      roleName: json['role']?['name'] ?? '',
      year: json['year'],
      month: json['month'],
      week: json['week'],
      plannedHours: (json['plannedHours'] ?? 0).toDouble(),
      actualHours: (json['actualHours'] ?? 0).toDouble(),
      resourceIds: List<String>.from(json['resourceIds'] ?? []),
    );
  }
}

final allocationsProvider = FutureProvider.family<List<Allocation>, Map<String, int>>((ref, params) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.get(
    '/api/allocations',
    queryParameters: {
      'year': params['year'],
      'month': params['month'],
    },
  );
  final List<dynamic> data = response.data['data'] ?? [];
  return data.map((json) => Allocation.fromJson(json)).toList();
});

final projectsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.get('/api/projects?archived=false');
  return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
});

final rolesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.get('/api/config/roles');
  return List<Map<String, dynamic>>.from(response.data['data'] ?? []);
});

