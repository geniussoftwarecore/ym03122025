import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/mock/mock_inspections_repository.dart';
import '../../../../core/mock/mock_work_orders_repository.dart';
import '../../../../core/mock/mock_chat_repository.dart';
import '../../../../core/providers/locale_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../ai_assistant/presentation/pages/ai_work_order_assistant_page.dart';

class WorkOrderDetailsPage extends ConsumerStatefulWidget {
  final String id;
  final MockWorkOrder? workOrder;

  const WorkOrderDetailsPage({
    required this.id,
    this.workOrder,
    super.key,
  });

  @override
  ConsumerState<WorkOrderDetailsPage> createState() => _WorkOrderDetailsPageState();
}

class _WorkOrderDetailsPageState extends ConsumerState<WorkOrderDetailsPage> {
  late MockWorkOrdersRepository _repository;
  MockWorkOrder? _workOrder;
  bool _isLoading = true;
  final _notesController = TextEditingController();

  final Map<String, String> _statusLabels = {
    'pending': 'معلق',
    'in_progress': 'قيد التنفيذ',
    'waiting_supervisor': 'بانتظار المشرف',
    'ready_for_delivery': 'جاهز للتسليم',
    'completed': 'مكتمل',
    'delivered': 'مسلم',
  };

  @override
  void initState() {
    super.initState();
    _repository = MockWorkOrdersRepository();
    _initializeData();
  }

  void _initializeData() {
    if (widget.workOrder != null) {
      _workOrder = widget.workOrder;
      _notesController.text = _workOrder?.notes ?? '';
      setState(() => _isLoading = false);
    } else {
      _loadWorkOrder();
    }
  }

  Future<void> _loadWorkOrder() async {
    try {
      setState(() => _isLoading = true);
      final workOrderId = int.tryParse(widget.id) ?? 0;
      final order = await _repository.getWorkOrderById(workOrderId);

      if (mounted) {
        setState(() {
          _workOrder = order;
          _notesController.text = order?.notes ?? '';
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

  Future<void> _updateServiceStatus(int serviceId, String newStatus) async {
    if (_workOrder == null) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await _repository.updateServiceStatus(_workOrder!.id, serviceId, newStatus);

      if (mounted) {
        Navigator.pop(context);
      }
      await _loadWorkOrder();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تحديث حالة الخدمة بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _updateWorkOrderStatus(String newStatus) async {
    if (_workOrder == null) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await _repository.updateWorkOrderStatus(_workOrder!.id, newStatus);
      await _repository.updateWorkOrderNotes(_workOrder!.id, _notesController.text);

      if (mounted) {
        Navigator.pop(context);
      }
      await _loadWorkOrder();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تحديث حالة أمر العمل بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _addServiceImage(int serviceId, bool isBeforeImage) async {
    if (_workOrder == null) return;

    try {
      final imagePath = 'صورة_${DateTime.now().millisecondsSinceEpoch}.jpg';

      if (isBeforeImage) {
        await _repository.addBeforeImage(_workOrder!.id, serviceId, imagePath);
      } else {
        await _repository.addAfterImage(_workOrder!.id, serviceId, imagePath);
      }

      await _loadWorkOrder();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إضافة الصورة بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
        );
      }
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

  String _getCustomerPhone(int customerId) {
    final customer = MockInspectionsRepository.mockCustomers.firstWhere(
      (c) => c.id == customerId,
      orElse: () => MockCustomer(
        id: -1,
        fullName: '',
        phone: 'غير متاح',
        email: '',
        idNumber: '',
        createdAt: DateTime.now(),
      ),
    );
    return customer.phone;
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
      case 'ready_for_delivery':
        return Colors.amber;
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

    if (_isLoading || _workOrder == null) {
      return Directionality(
        textDirection: locale.textDirection,
        child: Scaffold(
          appBar: AppBar(title: const Text('تفاصيل أمر العمل')),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تفاصيل أمر العمل'),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWorkOrderHeader(),
              const SizedBox(height: 24),
              _buildCustomerVehicleInfo(),
              const SizedBox(height: 24),
              _buildServicesSection(),
              const SizedBox(height: 24),
              _buildNotesSection(),
              const SizedBox(height: 24),
              _buildActionButtons(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorkOrderHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _workOrder!.workOrderNumber,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'تاريخ الإنشاء: ${DateFormat('dd/MM/yyyy').format(_workOrder!.createdAt)}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: _getStatusColor(_workOrder!.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabels[_workOrder!.status] ?? _workOrder!.status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    Text('الإجمالي', style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(height: 4),
                    Text(
                      '${_workOrder!.totalPrice.toStringAsFixed(2)} ريال',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text('الخدمات', style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(height: 4),
                    Text(
                      '${_workOrder!.services.length}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerVehicleInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'بيانات العميل والمركبة',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'العميل',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getCustomerName(_workOrder!.customerId),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _getCustomerPhone(_workOrder!.customerId),
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المركبة',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getVehicleInfo(_workOrder!.vehicleId),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.build, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            const Text(
              'الخدمات',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._workOrder!.services.map((service) => _buildServiceCard(service)),
      ],
    );
  }

  Widget _buildServiceCard(WorkOrderService service) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (service.engineerName != null)
                        Text(
                          'المهندس: ${service.engineerName}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(service.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    service.status == 'pending'
                        ? 'معلق'
                        : service.status == 'in_progress'
                            ? 'قيد التنفيذ'
                            : 'مكتمل',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('السعر: ${service.price.toStringAsFixed(2)} ريال'),
                Text('الوقت: ${service.estimatedTimeMinutes} دقيقة'),
              ],
            ),
            const SizedBox(height: 12),
            _buildImageSection(service, true),
            const SizedBox(height: 12),
            _buildImageSection(service, false),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: service.status == 'pending'
                        ? () => _updateServiceStatus(service.id, 'in_progress')
                        : service.status == 'in_progress'
                            ? () => _updateServiceStatus(service.id, 'completed')
                            : null,
                    icon: const Icon(Icons.check_circle),
                    label: Text(
                      service.status == 'pending'
                          ? 'بدء العمل'
                          : service.status == 'in_progress'
                              ? 'إكمال الخدمة'
                              : 'مكتمل',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection(WorkOrderService service, bool isBefore) {
    final images = isBefore ? service.beforeImages : service.afterImages;
    final title = isBefore ? 'صور قبل' : 'صور بعد';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            ElevatedButton.icon(
              onPressed: () => _addServiceImage(service.id, isBefore),
              icon: const Icon(Icons.add_a_photo, size: 18),
              label: const Text('إضافة'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (images.isEmpty)
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                'لا توجد صور',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
          )
        else
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Container(
                    width: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.image,
                      color: Colors.grey[600],
                      size: 32,
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.note, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            const Text(
              'ملاحظات',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _notesController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'أضف ملاحظات حول العمل...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        if (_workOrder!.status == 'pending')
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _updateWorkOrderStatus('in_progress'),
              icon: const Icon(Icons.play_circle),
              label: const Text('بدء العمل'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                backgroundColor: Colors.blue,
              ),
            ),
          ),
        if (_workOrder!.status == 'in_progress') ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _updateWorkOrderStatus('waiting_supervisor'),
              icon: const Icon(Icons.person_outline),
              label: const Text('تحويل إلى المشرف'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                backgroundColor: Colors.purple,
              ),
            ),
          ),
        ],
        if (_workOrder!.status == 'waiting_supervisor') ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.go('/work-orders/supervisor/${_workOrder!.id}', extra: _workOrder),
              icon: const Icon(Icons.assignment_turned_in),
              label: const Text('الذهاب لفحص المشرف'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                backgroundColor: Colors.amber,
              ),
            ),
          ),
        ],
        if (_workOrder!.status == 'ready_for_delivery') ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.go('/work-orders/delivery/${_workOrder!.id}', extra: _workOrder),
              icon: const Icon(Icons.local_shipping),
              label: const Text('تسليم السيارة للعميل'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                backgroundColor: Colors.teal,
              ),
            ),
          ),
        ],
        if (_workOrder!.status == 'completed') ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _updateWorkOrderStatus('delivered'),
              icon: const Icon(Icons.local_shipping),
              label: const Text('تسليم السيارة'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                backgroundColor: Colors.teal,
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AiWorkOrderAssistantPage(
                    workOrderId: _workOrder!.id.toString(),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.smart_toy),
            label: const Text('اسأل الذكاء الاصطناعي عن حالة السيارة'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: Colors.deepPurple,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () async {
              final chatRepo = MockChatRepository();
              final chat = await chatRepo.getOrCreateWorkOrderChat(_workOrder!.id);
              if (chat != null && mounted) {
                context.go('/chat/room/${chat.chatId}', extra: chat);
              }
            },
            icon: const Icon(Icons.message),
            label: const Text('مراسلة المبيعات'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: Colors.blue,
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }
}
