import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/resources_provider.dart';

class ResourceDetailPage extends ConsumerWidget {
  final String resourceId;

  const ResourceDetailPage({super.key, required this.resourceId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resourceAsync = ref.watch(resourceDetailProvider(resourceId));
    final dashboardAsync = ref.watch(resourceDashboardProvider(resourceId));

    return Scaffold(
      appBar: AppBar(title: const Text('Resource Details')),
      body: resourceAsync.when(
        data: (resource) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 30,
                              child: Text(
                                resource['name']?.substring(0, 1).toUpperCase() ?? 'R',
                                style: const TextStyle(fontSize: 24),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    resource['name'] ?? '',
                                    style: Theme.of(context).textTheme.headlineSmall,
                                  ),
                                  if (resource['email'] != null)
                                    Text(resource['email']),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text('Code: ${resource['code'] ?? ''}'),
                        Text('Role: ${resource['role']?['name'] ?? ''}'),
                        if (resource['specialization'] != null)
                          Text('Specialization: ${resource['specialization']}'),
                        Text('Availability: ${resource['availability'] ?? 100}%'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Workload',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                dashboardAsync.when(
                  data: (dashboard) {
                    final totalPlanned = dashboard['totalPlanned'] ?? 0.0;
                    final totalActual = dashboard['totalActual'] ?? 0.0;
                    final utilization = dashboard['utilization'] ?? 0.0;

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Planned Hours'),
                                Text(
                                  totalPlanned.toStringAsFixed(1),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Actual Hours'),
                                Text(
                                  totalActual.toStringAsFixed(1),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Utilization'),
                                Text(
                                  '${utilization.toStringAsFixed(1)}%',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  loading: () => const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                  error: (error, stack) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text('Error loading workload: ${error.toString()}'),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading resource: ${error.toString()}'),
            ],
          ),
        ),
      ),
    );
  }
}
