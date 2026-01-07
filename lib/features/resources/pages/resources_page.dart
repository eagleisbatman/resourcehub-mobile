import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/resources_provider.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';

class ResourcesPage extends ConsumerWidget {
  const ResourcesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resourcesAsync = ref.watch(resourcesListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resources'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(resourcesListProvider);
        },
        child: resourcesAsync.when(
          data: (resources) {
            if (resources.isEmpty) {
              return const Center(
                child: Text('No resources found'),
              );
            }

            final groupedByRole = <String, List<Resource>>{};
            for (var resource in resources) {
              groupedByRole.putIfAbsent(resource.roleName, () => []).add(resource);
            }

            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: groupedByRole.length,
              itemBuilder: (context, index) {
                final roleName = groupedByRole.keys.elementAt(index);
                final roleResources = groupedByRole[roleName]!;

                return ExpansionTile(
                  title: Text(roleName),
                  subtitle: Text('${roleResources.length} resources'),
                  children: roleResources.map((resource) {
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          resource.name.substring(0, 1).toUpperCase(),
                        ),
                      ),
                      title: Text(resource.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (resource.email != null) Text(resource.email!),
                          if (resource.specialization != null)
                            Text('Specialization: ${resource.specialization}'),
                          Text('Availability: ${resource.availability}%'),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        context.go('/resources/${resource.id}');
                      },
                    );
                  }).toList(),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error loading resources: ${error.toString()}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.invalidate(resourcesListProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 3),
    );
  }
}
