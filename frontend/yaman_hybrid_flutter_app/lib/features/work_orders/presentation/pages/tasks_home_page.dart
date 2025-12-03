import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/mock/mock_inspections_repository.dart';
import '../../../../core/mock/mock_tasks_repository.dart';
import '../../../../core/mock/mock_work_orders_repository.dart';
import '../../../../core/providers/locale_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TasksHomePage extends ConsumerStatefulWidget {
  const TasksHomePage({super.key});

  @override
  ConsumerState<TasksHomePage> createState() => _TasksHomePageState();
}

class _TasksHomePageState extends ConsumerState<TasksHomePage> {
  late MockTasksRepository _tasksRepository;
  List<MockTask> _allTasks = [];
  List<MockTask> _filteredTasks = [];
  bool _isLoading = true;
  String _selectedStatus = 'all';
  final _searchController = TextEditingController();
  final int _currentEngineerId = 1;

  final Map<String, String> _statusLabels = {
    'all': 'الكل',
    'pending': 'قيد الانتظار',
    'in_progress': 'قيد التنفيذ',
    'completed': 'مكتملة',
  };

  @override
  void initState() {
    super.initState();
    _tasksRepository = MockTasksRepository();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    try {
      final tasks = await _tasksRepository.getTasksForEngineer(_currentEngineerId);
      if (mounted) {
        setState(() {
          _allTasks = tasks;
          _applyFilters();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  void _applyFilters() {
    _filteredTasks = _allTasks;

    if (_selectedStatus != 'all') {
      _filteredTasks =
          _filteredTasks.where((t) => t.status == _selectedStatus).toList();
    }

    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      _filteredTasks = _filteredTasks
          .where((t) =>
              t.serviceName.toLowerCase().contains(query) ||
              (t.engineerName?.toLowerCase().contains(query) ?? false))
          .toList();
    }
  }

  String _getCustomerName(int workOrderId) {
    try {
      final workOrder = MockWorkOrdersRepository.mockWorkOrders
          .firstWhere((w) => w.id == workOrderId);
      final customer = MockInspectionsRepository.mockCustomers.firstWhere(
        (c) => c.id == workOrder.customerId,
        orElse: () => MockCustomer(
          id: -1,
          fullName: 'عميل غير معروف',
          phone: '',
          email: '',
          idNumber: '',
          createdAt: DateTime.now(),
        ),
      );
      return customer.fullName;
    } catch (e) {
      return 'غير معروف';
    }
  }

  String _getVehicleInfo(int workOrderId) {
    try {
      final workOrder = MockWorkOrdersRepository.mockWorkOrders
          .firstWhere((w) => w.id == workOrderId);
      final vehicle = MockInspectionsRepository.mockVehicles.firstWhere(
        (v) => v.id == workOrder.vehicleId,
        orElse: () => MockVehicle(
          id: -1,
          customerId: -1,
          brand: 'غير معروف',
          model: 'غير معروف',
          year: '',
          plateNumber: '',
          color: '',
          category: '',
          mileage: 0,
        ),
      );
      return '${vehicle.brand} ${vehicle.model}';
    } catch (e) {
      return 'غير معروفة';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مهامي'),
          elevation: 0,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'بحث عن مهام...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onChanged: (value) {
                  setState(() => _applyFilters());
                },
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _statusLabels.entries.map((entry) {
                  final isSelected = _selectedStatus == entry.key;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(entry.value),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedStatus = entry.key;
                          _applyFilters();
                        });
                      },
                      backgroundColor: Colors.grey[200],
                      selectedColor: Colors.blue,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredTasks.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.assignment_turned_in_outlined,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'لا توجد مهام',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredTasks.length,
                          itemBuilder: (context, index) {
                            final task = _filteredTasks[index];
                            return _buildTaskCard(task);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(MockTask task) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: () {
          context.go('/tasks/details/${task.id}', extra: task);
        },
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: _getStatusColor(task.status).withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            task.status == 'pending'
                ? Icons.schedule
                : task.status == 'in_progress'
                    ? Icons.build
                    : Icons.check_circle,
            color: _getStatusColor(task.status),
          ),
        ),
        title: Text(
          task.serviceName,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'العميل: ${_getCustomerName(task.workOrderId)}',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'المركبة: ${_getVehicleInfo(task.workOrderId)}',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(task.status).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    task.status == 'pending'
                        ? 'قيد الانتظار'
                        : task.status == 'in_progress'
                            ? 'قيد التنفيذ'
                            : 'مكتملة',
                    style: TextStyle(
                      fontSize: 11,
                      color: _getStatusColor(task.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${task.estimatedTimeMinutes} دقيقة',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
