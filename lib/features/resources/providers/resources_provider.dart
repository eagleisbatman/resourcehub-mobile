import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../../core/storage/cache_service.dart';
import 'dart:io';

class Resource {
  final String id;
  final String code;
  final String name;
  final String? email;
  final String roleId;
  final String roleName;
  final String? specialization;
  final int availability;
  final bool isActive;

  Resource({
    required this.id,
    required this.code,
    required this.name,
    this.email,
    required this.roleId,
    required this.roleName,
    this.specialization,
    required this.availability,
    required this.isActive,
  });

  factory Resource.fromJson(Map<String, dynamic> json) {
    return Resource(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      email: json['email'],
      roleId: json['roleId'],
      roleName: json['role']?['name'] ?? '',
      specialization: json['specialization'],
      availability: json['availability'] ?? 100,
      isActive: json['isActive'] ?? true,
    );
  }
}

final resourcesListProvider = FutureProvider<List<Resource>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final cacheService = ref.watch(cacheServiceProvider);

  try {
    final response = await apiClient.get('/api/resources?active=true');
    final List<dynamic> data = response.data['data'] ?? [];
    await cacheService.cacheResources(data);
    return data.map((json) => Resource.fromJson(json)).toList();
  } on SocketException {
    final cached = await cacheService.getCachedResources();
    if (cached != null) {
      return cached.map((json) => Resource.fromJson(json)).toList();
    }
    rethrow;
  } catch (e) {
    final cached = await cacheService.getCachedResources();
    if (cached != null) {
      return cached.map((json) => Resource.fromJson(json)).toList();
    }
    rethrow;
  }
});

final resourceDetailProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, resourceId) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.get('/api/resources/$resourceId');
  return response.data['data'];
});

final resourceDashboardProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, resourceId) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.get('/api/dashboard/resource/$resourceId');
  return response.data['data'];
});
