import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/projects_provider.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';

class ProjectsPage extends ConsumerWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(projectsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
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
          ref.invalidate(projectsListProvider);
        },
        child: projectsAsync.when(
          data: (projects) {
            if (projects.isEmpty) {
              return const Center(
                child: Text('No projects found'),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _parseColor(project.statusColor),
                      child: Text(
                        project.code.substring(0, 2).toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(project.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Code: ${project.code}'),
                        if (project.description != null)
                          Text(
                            project.description!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        Wrap(
                          spacing: 4,
                          children: [
                            Chip(
                              label: Text(project.statusName),
                              backgroundColor: _parseColor(project.statusColor).withOpacity(0.2),
                              labelStyle: TextStyle(
                                color: _parseColor(project.statusColor),
                                fontSize: 12,
                              ),
                            ),
                            ...project.flags.map((flag) => Chip(
                                  label: Text(flag['name'] ?? ''),
                                  backgroundColor: _parseColor(flag['color'] ?? '#6B7280').withOpacity(0.2),
                                  labelStyle: TextStyle(
                                    color: _parseColor(flag['color'] ?? '#6B7280'),
                                    fontSize: 12,
                                  ),
                                )),
                          ],
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      context.go('/projects/${project.id}');
                    },
                  ),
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
                Text('Error loading projects: ${error.toString()}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.invalidate(projectsListProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 2),
    );
  }

  Color _parseColor(String hexColor) {
    try {
      return Color(int.parse(hexColor.replaceAll('#', '0xFF')));
    } catch (e) {
      return Colors.grey;
    }
  }
}
