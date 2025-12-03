import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/mock/mock_inspections_repository.dart';
import '../../../../core/mock/mock_tasks_repository.dart';
import '../../../../core/mock/mock_work_orders_repository.dart';
import '../../../../core/providers/locale_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TaskDetailsPage extends ConsumerStatefulWidget {
  final String id;
  final MockTask? task;

  const TaskDetailsPage({
    required this.id,
    this.task,
    super.key,
  });

  @override
  ConsumerState<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends ConsumerState<TaskDetailsPage> {
  late MockTasksRepository _tasksRepository;
  late MockWorkOrdersRepository _workOrdersRepository;
  MockTask? _task;
  MockWorkOrder? _workOrder;
  bool _isLoading = true;
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tasksRepository = MockTasksRepository();
    _workOrdersRepository = MockWorkOrdersRepository();
    _initializeData();
  }

  void _initializeData() {
    if (widget.task != null) {
      _task = widget.task;
      _notesController.text = _task?.notes ?? '';
      _loadWorkOrder();
    } else {
      _loadTask();
    }
  }

  Future<void> _loadTask() async {
    try {
      setState(() => _isLoading = true);
      final taskId = int.tryParse(widget.id) ?? 0;
      final task = await _tasksRepository.getTaskById(taskId);

      if (mounted) {
        setState(() {
          _task = task;
          _notesController.text = task?.notes ?? '';
          _isLoading = false;
        });
        if (task != null) {
          _loadWorkOrder();
        }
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

  Future<void> _loadWorkOrder() async {
    if (_task == null) return;
    try {
      final workOrder =
          await _workOrdersRepository.getWorkOrderById(_task!.workOrderId);
      if (mounted) {
        setState(() => _workOrder = workOrder);
      }
    } catch (e) {
      debugPrint('Error loading work order: $e');
    }
  }

  Future<void> _startTask() async {
    if (_task == null) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await _tasksRepository.updateTaskStatus(_task!.id, 'in_progress');

      if (mounted) {
        Navigator.pop(context);
        setState(() => _task?.status = 'in_progress');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم بدء المهمة'),
            backgroundColor: Colors.blue,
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

  Future<void> _completeTask() async {
    if (_task == null) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await _tasksRepository.updateTaskStatus(_task!.id, 'completed');
      await _tasksRepository.saveNotes(_task!.id, _notesController.text);

      if (mounted) {
        Navigator.pop(context);
        setState(() => _task?.status = 'completed');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إكمال المهمة'),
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

  Future<void> _uploadBeforeImage() async {
    if (_task == null) return;

    try {
      final imagePath = 'صورة_قبل_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _tasksRepository.uploadBeforeImage(_task!.id, imagePath);

      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم رفع الصورة'),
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

  Future<void> _uploadAfterImage() async {
    if (_task == null) return;

    try {
      final imagePath = 'صورة_بعد_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _tasksRepository.uploadAfterImage(_task!.id, imagePath);

      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم رفع الصورة'),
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

  Future<void> _saveNotes() async {
    if (_task == null) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      await _tasksRepository.saveNotes(_task!.id, _notesController.text);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ الملاحظات'),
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

  String _getCustomerName() {
    if (_workOrder == null) return 'غير معروف';
    final customer = MockInspectionsRepository.mockCustomers.firstWhere(
      (c) => c.id == _workOrder!.customerId,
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

  String _getVehicleInfo() {
    if (_workOrder == null) return 'غير معروفة';
    final vehicle = MockInspectionsRepository.mockVehicles.firstWhere(
      (v) => v.id == _workOrder!.vehicleId,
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
      case 'completed':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    if (_isLoading || _task == null) {
      return Directionality(
        textDirection: locale.textDirection,
        child: Scaffold(
          appBar: AppBar(title: const Text('تفاصيل المهمة')),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تفاصيل المهمة'),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWorkOrderInfo(),
              const SizedBox(height: 24),
              _buildServiceInfo(),
              const SizedBox(height: 24),
              if (_task!.status != 'completed') ...[
                _buildImagesSection(),
                const SizedBox(height: 24),
              ],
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

  Widget _buildWorkOrderInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'معلومات أمر العمل',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'رقم الأمر',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _workOrder?.workOrderNumber ?? 'غير معروف',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'التاريخ',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _workOrder != null
                          ? DateFormat('dd/MM/yyyy').format(_workOrder!.createdAt)
                          : 'غير معروف',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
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
                      _getCustomerName(),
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
                      _getVehicleInfo(),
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

  Widget _buildServiceInfo() {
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
                    const Text(
                      'الخدمة',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _task!.serviceName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: _getStatusColor(_task!.status).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _task!.status == 'pending'
                        ? 'قيد الانتظار'
                        : _task!.status == 'in_progress'
                            ? 'قيد التنفيذ'
                            : 'مكتملة',
                    style: TextStyle(
                      color: _getStatusColor(_task!.status),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المهندس',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _task!.engineerName ?? 'غير محدد',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'السعر',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_task!.price.toStringAsFixed(2)} ريال',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الوقت المتوقع',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_task!.estimatedTimeMinutes} دقيقة',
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

  Widget _buildImagesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الصور',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (_task!.beforeImages.isNotEmpty) ...[
              const Text(
                'صور قبل الصيانة',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _task!.beforeImages.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Container(
                        width: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.image, size: 32),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (_task!.afterImages.isNotEmpty) ...[
              const Text(
                'صور بعد الصيانة',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _task!.afterImages.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Container(
                        width: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.image, size: 32),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ملاحظاتي',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'أضف ملاحظاتك عن المهمة...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_task!.status != 'completed')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveNotes,
                  icon: const Icon(Icons.save),
                  label: const Text('حفظ الملاحظات'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[600],
                    padding: const EdgeInsets.symmetric(vertical: 12),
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
        if (_task!.status == 'pending')
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _startTask,
              icon: const Icon(Icons.play_circle),
              label: const Text('بدء المهمة'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                backgroundColor: Colors.blue,
              ),
            ),
          ),
        if (_task!.status == 'in_progress') ...[
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _uploadBeforeImage,
                  icon: const Icon(Icons.image),
                  label: const Text('صورة قبل'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _uploadAfterImage,
                  icon: const Icon(Icons.image),
                  label: const Text('صورة بعد'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _completeTask,
              icon: const Icon(Icons.check_circle),
              label: const Text('إكمال المهمة'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                backgroundColor: Colors.green,
              ),
            ),
          ),
        ],
        if (_task!.status == 'completed')
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green[50],
              border: Border.all(color: Colors.green),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: Colors.green[600]),
                const SizedBox(width: 8),
                Text(
                  'تم إكمال المهمة',
                  style: TextStyle(
                    color: Colors.green[600],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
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
