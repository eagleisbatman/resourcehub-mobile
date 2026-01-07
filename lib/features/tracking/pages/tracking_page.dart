import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/tracking_provider.dart';
import '../../../shared/widgets/bottom_nav_bar.dart';
import '../../../core/api/api_client.dart';

class TrackingPage extends ConsumerStatefulWidget {
  const TrackingPage({super.key});

  @override
  ConsumerState<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends ConsumerState<TrackingPage> {
  late DateTime _selectedDate;
  int _selectedWeek = 1;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  List<int> _getWeeksInMonth() {
    final firstDay = DateTime(_selectedDate.year, _selectedDate.month, 1);
    final lastDay = DateTime(_selectedDate.year, _selectedDate.month + 1, 0);
    final weeks = <int>[];
    for (int i = 1; i <= 5; i++) {
      if (i <= (lastDay.day / 7).ceil() + 1) {
        weeks.add(i);
      }
    }
    return weeks;
  }

  @override
  Widget build(BuildContext context) {
    final weeks = _getWeeksInMonth();
    final allocationsAsync = ref.watch(
      allocationsProvider({
        'year': _selectedDate.year,
        'month': _selectedDate.month,
      }),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tracking'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                setState(() {
                  _selectedDate = picked;
                  _selectedWeek = 1;
                });
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: weeks.map((week) {
                final isSelected = week == _selectedWeek;
                return GestureDetector(
                  onTap: () => setState(() => _selectedWeek = week),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Week $week',
                      style: TextStyle(
                        color: isSelected ? Colors.white : null,
                        fontWeight: isSelected ? FontWeight.bold : null,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: allocationsAsync.when(
              data: (allocations) {
                final weekAllocations = allocations
                    .where((a) => a.week == _selectedWeek)
                    .toList();

                if (weekAllocations.isEmpty) {
                  return const Center(child: Text('No allocations for this week'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: weekAllocations.length,
                  itemBuilder: (context, index) {
                    final allocation = weekAllocations[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(allocation.projectName),
                        subtitle: Text(allocation.roleName),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Planned: ${allocation.plannedHours.toStringAsFixed(1)}h'),
                            Text('Actual: ${allocation.actualHours.toStringAsFixed(1)}h'),
                          ],
                        ),
                        onTap: () {
                          _showEditDialog(context, allocation, ref);
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Text('Error: ${error.toString()}'),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
    );
  }

  void _showEditDialog(BuildContext context, Allocation allocation, WidgetRef ref) {
    final plannedController = TextEditingController(text: allocation.plannedHours.toString());
    final actualController = TextEditingController(text: allocation.actualHours.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit ${allocation.projectName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: plannedController,
              decoration: const InputDecoration(labelText: 'Planned Hours'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: actualController,
              decoration: const InputDecoration(labelText: 'Actual Hours'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final apiClient = ref.read(apiClientProvider);
                await apiClient.patch('/api/allocations/${allocation.id}', data: {
                  'plannedHours': double.tryParse(plannedController.text) ?? 0,
                  'actualHours': double.tryParse(actualController.text) ?? 0,
                });
                ref.invalidate(allocationsProvider({
                  'year': _selectedDate.year,
                  'month': _selectedDate.month,
                }));
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Updated successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: ${e.toString()}')),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
