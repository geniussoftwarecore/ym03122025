import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/mock/mock_inspections_repository.dart';
import '../../../../core/mock/mock_quotes_repository.dart';
import '../../../../core/mock/mock_work_orders_repository.dart';
import '../../../../core/providers/locale_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuotePreviewPage extends ConsumerStatefulWidget {
  final String quoteId;
  final MockQuote? quote;

  const QuotePreviewPage({required this.quoteId, this.quote, super.key});

  @override
  ConsumerState<QuotePreviewPage> createState() => _QuotePreviewPageState();
}

class _QuotePreviewPageState extends ConsumerState<QuotePreviewPage> {
  late MockQuotesRepository _quotesRepository;
  late MockInspectionsRepository _inspectionsRepository;
  late MockWorkOrdersRepository _workOrdersRepository;
  MockQuote? _quote;
  MockInspection? _inspection;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _quotesRepository = MockQuotesRepository();
    _inspectionsRepository = MockInspectionsRepository();
    _workOrdersRepository = MockWorkOrdersRepository();
    _initializeData();
  }

  void _initializeData() {
    if (widget.quote != null) {
      _quote = widget.quote;
      _loadInspection();
      setState(() => _isLoading = false);
    } else {
      _loadQuote();
    }
  }

  Future<void> _loadQuote() async {
    try {
      setState(() => _isLoading = true);
      final quoteId = int.tryParse(widget.quoteId) ?? 0;
      final quote = await _quotesRepository.getQuote(quoteId);
      setState(() {
        _quote = quote;
        _loadInspection();
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }

  Future<void> _loadInspection() async {
    if (_quote == null) return;

    try {
      final inspections = await _inspectionsRepository.getInspections();
      final inspection = inspections.firstWhere(
        (i) => i.id == _quote!.inspectionId,
        orElse: () => throw Exception('فحص غير موجود'),
      );

      if (mounted) {
        setState(() => _inspection = inspection);
      }
    } catch (e) {
      debugPrint('خطأ في تحميل الفحص: $e');
    }
  }

  Future<void> _sendToCustomer() async {
    if (_quote == null) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final updatedQuote = await _quotesRepository.sendQuote(_quote!.id);

      if (mounted) {
        Navigator.pop(context);
        setState(() => _quote = updatedQuote);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إرسال العرض للعميل بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _approveQuote() async {
    if (_quote == null) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final updatedQuote = await _quotesRepository.approveQuote(_quote!.id);

      if (mounted) {
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم اعتماد العرض!'),
            backgroundColor: Colors.green,
          ),
        );

        setState(() => _quote = updatedQuote);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _createWorkOrder() async {
    if (_quote == null) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final workOrder = await _workOrdersRepository.createWorkOrderFromQuote(_quote!.id, _quote!);

      if (mounted) {
        Navigator.pop(context);

        if (workOrder != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم إنشاء أمر العمل بنجاح'),
              backgroundColor: Colors.green,
            ),
          );

          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              context.go('/work-orders/details/${workOrder.id}', extra: workOrder);
            }
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('فشل إنشاء أمر العمل'),
              backgroundColor: Colors.red,
            ),
          );
        }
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
    if (_quote == null) return 'عميل غير معروف';
    final customer = MockInspectionsRepository.mockCustomers.firstWhere(
      (c) => c.id == _quote!.customerId,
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

  String _getCustomerPhone() {
    if (_quote == null) return 'غير متاح';
    final customer = MockInspectionsRepository.mockCustomers.firstWhere(
      (c) => c.id == _quote!.customerId,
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

  String _getVehicleInfo() {
    if (_quote == null) return 'مركبة غير معروفة';
    final vehicle = MockInspectionsRepository.mockVehicles.firstWhere(
      (v) => v.id == _quote!.vehicleId,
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
    return '${vehicle.brand} ${vehicle.model} - ${vehicle.plateNumber}';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'sent':
        return Colors.blue;
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'بانتظار الإرسال';
      case 'sent':
        return 'مرسل للعميل';
      case 'approved':
        return 'موافق عليه';
      case 'rejected':
        return 'مرفوض';
      default:
        return 'غير معروف';
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    if (_isLoading) {
      return Directionality(
        textDirection: locale.textDirection,
        child: Scaffold(
          appBar: AppBar(title: const Text('عرض السعر النهائي')),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_quote == null) {
      return Directionality(
        textDirection: locale.textDirection,
        child: Scaffold(
          appBar: AppBar(title: const Text('عرض السعر النهائي')),
          body: const Center(child: Text('عرض غير موجود')),
        ),
      );
    }

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(title: const Text('عرض السعر النهائي'), elevation: 0),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusCard(),
              const SizedBox(height: 16),
              _buildCustomerCard(),
              const SizedBox(height: 16),
              _buildServicesCard(),
              const SizedBox(height: 16),
              _buildPricingSummary(),
              const SizedBox(height: 24),
              _buildActionButtons(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'عرض السعر #${_quote!.id}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('للفحص #${_quote!.inspectionId}', style: TextStyle(color: Colors.grey[600])),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getStatusColor(_quote!.status).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _getStatusText(_quote!.status),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _getStatusColor(_quote!.status),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: Colors.blue[600]),
                const SizedBox(width: 8),
                const Text(
                  'بيانات العميل والمركبة',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            _buildInfoRow('العميل', _getCustomerName()),
            _buildInfoRow('الهاتف', _getCustomerPhone()),
            _buildInfoRow('المركبة', _getVehicleInfo()),
            if (_inspection != null && _inspection!.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'الملاحظات:',
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700]),
              ),
              const SizedBox(height: 4),
              Text(_inspection!.notes),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildServicesCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.build, color: Colors.blue[600]),
                const SizedBox(width: 8),
                const Text(
                  'الخدمات المتضمنة',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ..._quote!.services.asMap().entries.map((entry) {
              final index = entry.key + 1;
              final service = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$index. ${service.serviceName}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'المدة: ${service.timeMinutes} دقيقة',
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${service.price.toStringAsFixed(2)} ريال',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[600]),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPricingSummary() {
    final subtotal = _quote!.services.fold(0.0, (sum, s) => sum + s.price);
    final vatAmount = _quote!.vat;
    final discountAmount = _quote!.discount;
    final total = _quote!.totalPrice;

    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.receipt, color: Colors.blue[600]),
                const SizedBox(width: 8),
                const Text(
                  'ملخص الأسعار',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildPriceRow('الإجمالي الفرعي', subtotal),
            if (discountAmount > 0) _buildPriceRow('الخصم', -discountAmount, color: Colors.green),
            if (vatAmount > 0) _buildPriceRow('الضريبة', vatAmount, color: Colors.orange),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'الإجمالي النهائي',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${total.toStringAsFixed(2)} ريال',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, double amount, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            '${amount.toStringAsFixed(2)} ريال',
            style: TextStyle(fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        if (_quote!.status == 'pending' || _quote!.status == 'sent') ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _quote!.status == 'pending' ? _sendToCustomer : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _quote!.status == 'pending' ? Colors.blue : Colors.grey,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.send),
              label: Text(_quote!.status == 'pending' ? 'إرسال العرض للعميل' : 'تم الإرسال'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _approveQuote,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.check_circle),
              label: const Text('موافقة العميل (تجريبي)'),
            ),
          ),
        ] else if (_quote!.status == 'approved') ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green[50],
              border: Border.all(color: Colors.green),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'تم اعتماد العرض بنجاح! يمكنك الآن إنشاء أمر عمل.',
                    style: TextStyle(color: Colors.green),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _createWorkOrder,
              icon: const Icon(Icons.add),
              label: const Text('إنشاء أمر عمل'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
