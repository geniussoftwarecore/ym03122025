import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/mock/mock_inspections_repository.dart';
import '../../../../core/mock/mock_work_orders_repository.dart';
import '../../../../core/providers/locale_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WorkOrdersHomePage extends ConsumerStatefulWidget {
  const WorkOrdersHomePage({super.key});

  @override
  ConsumerState<WorkOrdersHomePage> createState() => _WorkOrdersHomePageState();
}

class _WorkOrdersHomePageState extends ConsumerState<WorkOrdersHomePage> {
  late MockWorkOrdersRepository _repository;
  List<MockWorkOrder> _allWorkOrders = [];
  List<MockWorkOrder> _filteredWorkOrders = [];
  bool _isLoading = true;
  String _selectedStatus = 'all';
  final _searchController = TextEditingController();

  final List<String> _statuses = [
    'all',
    'pending',
    'in_progress',
    'waiting_supervisor',
    'completed',
    'delivered',
  ];

  final Map<String, String> _statusLabels = {
    'all': 'الكل',
    'pending': 'معلق',
    'in_progress': 'قيد التنفيذ',
    'waiting_supervisor': 'بانتظار المشرف',
    'completed': 'مكتمل',
    'delivered': 'مسلم',
  };

  @override
  void initState() {
    super.initState();
    _repository = MockWorkOrdersRepository();
    _loadWorkOrders();
  }

  Future<void> _loadWorkOrders() async {
    setState(() => _isLoading = true);
    try {
      final orders = await _repository.getAllWorkOrders();
      if (mounted) {
        setState(() {
          _allWorkOrders = orders;
          _applyFilters();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل البيانات: $e')),
        );
      }
    }
  }

  void _applyFilters() {
    _filteredWorkOrders = _allWorkOrders;

    if (_selectedStatus != 'all') {
      _filteredWorkOrders =
          _filteredWorkOrders.where((w) => w.status == _selectedStatus).toList();
    }

    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      _filteredWorkOrders = _filteredWorkOrders
          .where(
            (w) =>
                w.workOrderNumber.toLowerCase().contains(query) ||
                w.id.toString().contains(query),
          )
          .toList();
    }
  }

  String _getCustomerName(int customerId) {
    final customer = MockInspectionsRepository.mockCustomers.firstWhere(
      (c) => c.id == customerId,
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
  }

  String _getVehicleInfo(int vehicleId) {
    final vehicle = MockInspectionsRepository.mockVehicles.firstWhere(
      (v) => v.id == vehicleId,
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
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'waiting_supervisor':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'delivered':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    if (_isLoading) {
      return Directionality(
        textDirection: locale.textDirection,
        child: Scaffold(
          appBar: AppBar(title: const Text('أوامر العمل')),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('أوامر العمل'),
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadWorkOrders,
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'ابحث برقم الأمر...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => _applyFilters());
                    },
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _statuses.map((status) {
                        final isSelected = _selectedStatus == status;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(_statusLabels[status] ?? status),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _selectedStatus = status;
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
                ],
              ),
            ),
            Expanded(
              child: _filteredWorkOrders.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 64,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'لا توجد أوامر عمل',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadWorkOrders,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredWorkOrders.length,
                        itemBuilder: (context, index) {
                          final order = _filteredWorkOrders[index];
                          return _buildWorkOrderCard(context, order);
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkOrderCard(BuildContext context, MockWorkOrder order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: () => context.push('/work-orders/details/${order.id}', extra: order),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.workOrderNumber,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabels[order.status] ?? order.status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _getCustomerName(order.customerId),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _getVehicleInfo(order.vehicleId),
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.build, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    '${order.services.length} خدمات',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
              Text(
                '${order.totalPrice.toStringAsFixed(2)} ريال',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              Icon(Icons.arrow_forward, size: 16, color: Colors.grey[600]),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
