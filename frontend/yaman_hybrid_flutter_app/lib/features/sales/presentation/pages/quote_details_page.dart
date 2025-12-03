import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/mock/mock_inspections_repository.dart';
import '../../../../core/mock/mock_quotes_repository.dart';
import '../../../../core/providers/locale_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuoteDetailsPage extends ConsumerStatefulWidget {
  final String inspectionId;
  final MockInspection? inspection;

  const QuoteDetailsPage({required this.inspectionId, this.inspection, super.key});

  @override
  ConsumerState<QuoteDetailsPage> createState() => _QuoteDetailsPageState();
}

class _QuoteDetailsPageState extends ConsumerState<QuoteDetailsPage> {
  late MockInspectionsRepository _inspectionsRepository;
  late MockQuotesRepository _quotesRepository;
  MockInspection? _inspection;
  List<MockQuoteService> _quoteServices = [];
  double _discountAmount = 0.0;
  double _vatPercentage = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _inspectionsRepository = MockInspectionsRepository();
    _quotesRepository = MockQuotesRepository();
    _initializeData();
  }

  void _initializeData() {
    if (widget.inspection != null) {
      _inspection = widget.inspection;
      _loadQuoteServices();
      setState(() => _isLoading = false);
    } else {
      _loadInspection();
    }
  }

  Future<void> _loadInspection() async {
    try {
      setState(() => _isLoading = true);
      final inspections = await _inspectionsRepository.getInspections();
      final inspectionId = int.tryParse(widget.inspectionId) ?? 0;

      final inspection = inspections.firstWhere(
        (i) => i.id == inspectionId,
        orElse: () => throw Exception('فحص غير موجود'),
      );

      setState(() {
        _inspection = inspection;
        _loadQuoteServices();
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }

  void _loadQuoteServices() {
    if (_inspection == null) return;

    _quoteServices = _inspection!.services
        .map(
          (service) => MockQuoteService(
            serviceId: service.serviceId,
            serviceName: service.serviceName,
            price: service.price,
            timeMinutes: service.timeMinutes,
          ),
        )
        .toList();
  }

  void _updateServicePrice(int index, double price) {
    setState(() {
      _quoteServices[index].price = price;
    });
  }

  void _updateServiceTime(int index, int time) {
    setState(() {
      _quoteServices[index].timeMinutes = time;
    });
  }

  void _removeService(int index) {
    setState(() {
      _quoteServices.removeAt(index);
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم حذف الخدمة'), duration: Duration(seconds: 2)));
  }

  double _calculateSubtotal() {
    return _quoteServices.fold(0.0, (sum, service) => sum + service.price);
  }

  double _calculateTotal() {
    final subtotal = _calculateSubtotal();
    final vat = subtotal * (_vatPercentage / 100);
    return (subtotal - _discountAmount) + vat;
  }

  Future<void> _continueToPreview() async {
    if (_inspection == null || _quoteServices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء التأكد من وجود خدمات'), backgroundColor: Colors.red),
      );
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final quote = await _quotesRepository.addQuote(
        inspectionId: _inspection!.id,
        customerId: _inspection!.customerId,
        vehicleId: _inspection!.vehicleId,
        services: _quoteServices,
        discount: _discountAmount,
        vat: _calculateSubtotal() * (_vatPercentage / 100),
      );

      if (mounted) {
        Navigator.pop(context);
        context.push('/sales/quote/preview/${quote.id}', extra: quote);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }

  String _getCustomerName() {
    if (_inspection == null) return 'عميل غير معروف';
    final customer = MockInspectionsRepository.mockCustomers.firstWhere(
      (c) => c.id == _inspection!.customerId,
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
    if (_inspection == null) return 'مركبة غير معروفة';
    final vehicle = MockInspectionsRepository.mockVehicles.firstWhere(
      (v) => v.id == _inspection!.vehicleId,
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

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    if (_isLoading) {
      return Directionality(
        textDirection: locale.textDirection,
        child: Scaffold(
          appBar: AppBar(title: const Text('تحرير عرض السعر')),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_inspection == null) {
      return Directionality(
        textDirection: locale.textDirection,
        child: Scaffold(
          appBar: AppBar(title: const Text('تحرير عرض السعر')),
          body: const Center(child: Text('فحص غير موجود')),
        ),
      );
    }

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(title: const Text('تحرير عرض السعر'), elevation: 0),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoCard(
                title: 'بيانات العميل',
                icon: Icons.person,
                children: [
                  _buildInfoRow('الاسم', _getCustomerName()),
                  _buildInfoRow(
                    'رقم الهاتف',
                    MockInspectionsRepository.mockCustomers
                        .firstWhere(
                          (c) => c.id == _inspection!.customerId,
                          orElse: () => MockCustomer(
                            id: -1,
                            fullName: '',
                            phone: 'غير متاح',
                            email: '',
                            idNumber: '',
                            createdAt: DateTime.now(),
                          ),
                        )
                        .phone,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildInfoCard(
                title: 'بيانات المركبة',
                icon: Icons.directions_car,
                children: [
                  _buildInfoRow('المركبة', _getVehicleInfo()),
                  _buildInfoRow(
                    'الكيلومترات',
                    MockInspectionsRepository.mockVehicles
                        .firstWhere(
                          (v) => v.id == _inspection!.vehicleId,
                          orElse: () => MockVehicle(
                            id: -1,
                            customerId: -1,
                            brand: '',
                            model: '',
                            year: '',
                            plateNumber: '',
                            color: '',
                            category: '',
                            mileage: 0,
                          ),
                        )
                        .mileage
                        .toString(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_inspection!.notes.isNotEmpty)
                _buildInfoCard(
                  title: 'ملاحظات الفحص',
                  icon: Icons.notes,
                  children: [Text(_inspection!.notes)],
                ),
              const SizedBox(height: 16),
              Text('الخدمات المطلوبة', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _quoteServices.length,
                itemBuilder: (context, index) {
                  final service = _quoteServices[index];
                  return _buildServiceCard(index, service);
                },
              ),
              const SizedBox(height: 20),
              _buildPricingSection(),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _continueToPreview,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('المتابعة للعرض النهائي'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue[600]),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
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

  Widget _buildServiceCard(int index, MockQuoteService service) {
    final priceController = TextEditingController(text: service.price.toString());
    final timeController = TextEditingController(text: service.timeMinutes.toString());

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
                  child: Text(
                    service.serviceName,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _removeService(index),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: priceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'السعر',
                      prefixText: 'ريال ',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onChanged: (value) {
                      final price = double.tryParse(value) ?? 0.0;
                      _updateServicePrice(index, price);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: timeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'المدة',
                      suffixText: 'دقيقة',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onChanged: (value) {
                      final time = int.tryParse(value) ?? 0;
                      _updateServiceTime(index, time);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPricingSection() {
    final subtotal = _calculateSubtotal();
    final vat = subtotal * (_vatPercentage / 100);
    final total = _calculateTotal();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('حساب السعر', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('الإجمالي الفرعي'),
                Text('${subtotal.toStringAsFixed(2)} ريال'),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'الخصم (ريال)',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onChanged: (value) {
                setState(() {
                  _discountAmount = double.tryParse(value) ?? 0.0;
                });
              },
            ),
            const SizedBox(height: 8),
            TextField(
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'نسبة الضريبة (%)',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onChanged: (value) {
                setState(() {
                  _vatPercentage = double.tryParse(value) ?? 0.0;
                });
              },
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const Text('الضريبة'), Text('${vat.toStringAsFixed(2)} ريال')],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'الإجمالي',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${total.toStringAsFixed(2)} ريال',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
