import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/storage/cache_service.dart';
import 'dart:io';

class Project {
  final String id;
  final String code;
  final String name;
  final String? description;
  final String statusId;
  final String statusName;
  final String statusColor;
  final List<Map<String, dynamic>> flags;
  final bool isArchived;

  Project({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.statusId,
    required this.statusName,
    required this.statusColor,
    required this.flags,
    required this.isArchived,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      description: json['description'],
      statusId: json['statusId'],
      statusName: json['status']?['name'] ?? '',
      statusColor: json['status']?['color'] ?? '#6B7280',
      flags: List<Map<String, dynamic>>.from(json['flags'] ?? []),
      isArchived: json['isArchived'] ?? false,
    );
  }
}

final projectsListProvider = FutureProvider<List<Project>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final cacheService = ref.watch(cacheServiceProvider);

  try {
    final response = await apiClient.get('/api/projects?archived=false');
    final List<dynamic> data = response.data['data'] ?? [];
    await cacheService.cacheProjects(data);
    return data.map((json) => Project.fromJson(json)).toList();
  } on SocketException {
    final cached = await cacheService.getCachedProjects();
    if (cached != null) {
      return cached.map((json) => Project.fromJson(json)).toList();
    }
    rethrow;
  } catch (e) {
    final cached = await cacheService.getCachedProjects();
    if (cached != null) {
      return cached.map((json) => Project.fromJson(json)).toList();
    }
    rethrow;
  }
});

final projectDetailProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, projectId) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.get('/api/projects/$projectId');
  return response.data['data'];
});
