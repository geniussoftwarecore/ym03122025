import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/mock/mock_inspections_repository.dart';
import '../../../../core/mock/mock_work_orders_repository.dart';
import '../../../../core/providers/locale_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SupervisorReviewPage extends ConsumerStatefulWidget {
  final String id;
  final MockWorkOrder? workOrder;

  const SupervisorReviewPage({
    required this.id,
    this.workOrder,
    super.key,
  });

  @override
  ConsumerState<SupervisorReviewPage> createState() => _SupervisorReviewPageState();
}

class _SupervisorReviewPageState extends ConsumerState<SupervisorReviewPage> {
  late MockWorkOrdersRepository _repository;
  MockWorkOrder? _workOrder;
  bool _isLoading = true;
  final _rejectionReasonController = TextEditingController();
  final _supervisorNotesController = TextEditingController();
  final List<bool> _serviceApprovals = [];

  @override
  void initState() {
    super.initState();
    _repository = MockWorkOrdersRepository();
    _initializeData();
  }

  void _initializeData() {
    if (widget.workOrder != null) {
      _workOrder = widget.workOrder;
      _serviceApprovals.addAll(List.filled(_workOrder!.services.length, false));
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
          if (order != null) {
            _serviceApprovals.addAll(List.filled(order.services.length, false));
          }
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

  Future<void> _approveBySupervisor() async {
    if (_workOrder == null) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await _repository.approveBysupervisor(_workOrder!.id);
      
      if (_supervisorNotesController.text.isNotEmpty) {
        await _repository.saveSupervisorNotes(_workOrder!.id, _supervisorNotesController.text);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم الموافقة على أمر العمل من قبل المشرف'),
            backgroundColor: Colors.green,
          ),
        );

        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            context.go('/work-orders');
          }
        });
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

  Future<void> _rejectBySupervisor() async {
    if (_workOrder == null) return;

    if (_rejectionReasonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال سبب الرفض')),
      );
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await _repository.rejectBysupervisor(_workOrder!.id, _rejectionReasonController.text);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم رفض أمر العمل وإرساله للمهندس للإصلاح'),
            backgroundColor: Colors.orange,
          ),
        );

        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            context.go('/work-orders');
          }
        });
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

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    if (_isLoading || _workOrder == null) {
      return Directionality(
        textDirection: locale.textDirection,
        child: Scaffold(
          appBar: AppBar(title: const Text('فحص المشرف')),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('فحص المشرف النهائي'),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWorkOrderInfo(),
              const SizedBox(height: 24),
              _buildCustomerVehicleInfo(),
              const SizedBox(height: 24),
              _buildServicesChecklist(),
              const SizedBox(height: 24),
              _buildSupervisorNotesSection(),
              const SizedBox(height: 24),
              _buildRejectionSection(),
              const SizedBox(height: 24),
              _buildActionButtons(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorkOrderInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _workOrder!.workOrderNumber,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'تاريخ الإنشاء: ${DateFormat('dd/MM/yyyy').format(_workOrder!.createdAt)}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'الإجمالي: ${_workOrder!.totalPrice.toStringAsFixed(2)} ريال',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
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
                  'معلومات العميل والمركبة',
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

  Widget _buildServicesChecklist() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.checklist, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            const Text(
              'الخدمات المنجزة',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._workOrder!.services.asMap().entries.map((entry) {
          final index = entry.key;
          final service = entry.value;
          return _buildServiceChecklistItem(service, index);
        }),
      ],
    );
  }

  Widget _buildServiceChecklistItem(WorkOrderService service, int index) {
    final isApproved = index < _serviceApprovals.length ? _serviceApprovals[index] : false;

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
                      Text(
                        'المهندس: ${service.engineerName ?? 'غير محدد'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                CheckboxListTile(
                  value: isApproved,
                  onChanged: (value) {
                    setState(() {
                      if (index < _serviceApprovals.length) {
                        _serviceApprovals[index] = value ?? false;
                      }
                    });
                  },
                  contentPadding: EdgeInsets.zero,
                  title: const Text('تم التفتيش'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('السعر: ${service.price.toStringAsFixed(2)} ريال'),
                Text('الحالة: ${service.status == 'completed' ? 'مكتمل' : 'قيد التنفيذ'}'),
              ],
            ),
            if (service.beforeImages.isNotEmpty || service.afterImages.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildImagesPreview(service),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildImagesPreview(WorkOrderService service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (service.beforeImages.isNotEmpty) ...[
          Text('قبل (${service.beforeImages.length})', style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: service.beforeImages.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Container(
                    width: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.image, size: 24),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (service.afterImages.isNotEmpty) ...[
          Text('بعد (${service.afterImages.length})', style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: service.afterImages.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Container(
                    width: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.image, size: 24),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSupervisorNotesSection() {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.note, color: Colors.blue[600]),
                const SizedBox(width: 8),
                Text(
                  'ملاحظات المشرف',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _supervisorNotesController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'أضف ملاحظاتك حول السيارة والخدمات...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRejectionSection() {
    return Card(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.cancel, color: Colors.red[600]),
                const SizedBox(width: 8),
                Text(
                  'في حالة الرفض',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _rejectionReasonController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'أدخل سبب الرفض...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _approveBySupervisor,
            icon: const Icon(Icons.check_circle),
            label: const Text('الموافقة والتسليم'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: Colors.green,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _rejectBySupervisor,
            icon: const Icon(Icons.close),
            label: const Text('رفض وإرسال للمهندس'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: Colors.red,
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _rejectionReasonController.dispose();
    _supervisorNotesController.dispose();
    super.dispose();
  }
}
