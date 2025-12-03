import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/mock/mock_inspections_repository.dart';
import '../../../../core/mock/mock_quotes_repository.dart';
import '../../../../core/providers/locale_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SalesHomePage extends ConsumerStatefulWidget {
  const SalesHomePage({super.key});

  @override
  ConsumerState<SalesHomePage> createState() => _SalesHomePageState();
}

class _SalesHomePageState extends ConsumerState<SalesHomePage> {
  late MockInspectionsRepository _inspectionsRepository;
  late MockQuotesRepository _quotesRepository;
  List<MockInspection> _inspectionsWaitingForQuote = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _inspectionsRepository = MockInspectionsRepository();
    _quotesRepository = MockQuotesRepository();
    _loadInspectionsWaitingForQuote();
  }

  Future<void> _loadInspectionsWaitingForQuote() async {
    setState(() => _isLoading = true);
    try {
      final inspections = await _inspectionsRepository.getInspections();
      final allQuotes = await _quotesRepository.getAllQuotes();

      final inspectionIds = allQuotes.map((q) => q.inspectionId).toSet();

      final waitingForQuote = inspections.where((i) => !inspectionIds.contains(i.id)).toList();

      if (mounted) {
        setState(() {
          _inspectionsWaitingForQuote = waitingForQuote;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطأ في تحميل البيانات: $e')));
      }
    }
  }

  void _navigateToQuoteDetails(MockInspection inspection) {
    context.push('/sales/quote/details/${inspection.id}', extra: inspection);
  }

  String _getCustomerName(int customerId) {
    final customers = MockInspectionsRepository.mockCustomers;
    return customers
        .firstWhere(
          (c) => c.id == customerId,
          orElse: () => MockCustomer(
            id: -1,
            fullName: 'عميل غير معروف',
            phone: '',
            email: '',
            idNumber: '',
            createdAt: DateTime.now(),
          ),
        )
        .fullName;
  }

  String _getVehicleInfo(int vehicleId) {
    final vehicles = MockInspectionsRepository.mockVehicles;
    final vehicle = vehicles.firstWhere(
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

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(title: const Text('المبيعات - فحوصات بانتظار العرض'), elevation: 0),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _inspectionsWaitingForQuote.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_outline, size: 64, color: Colors.green[300]),
                    const SizedBox(height: 16),
                    const Text('لا توجد فحوصات بانتظار عرض السعر', style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _loadInspectionsWaitingForQuote,
                      icon: const Icon(Icons.refresh),
                      label: const Text('تحديث'),
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: _loadInspectionsWaitingForQuote,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _inspectionsWaitingForQuote.length,
                  itemBuilder: (context, index) {
                    final inspection = _inspectionsWaitingForQuote[index];
                    return _buildInspectionCard(inspection);
                  },
                ),
              ),
      ),
    );
  }

  Widget _buildInspectionCard(MockInspection inspection) {
    final dateFormatter = DateFormat('yyyy-MM-dd HH:mm');
    final customerName = _getCustomerName(inspection.customerId);
    final vehicleInfo = _getVehicleInfo(inspection.vehicleId);
    final servicesCount = inspection.services.length;
    final totalPrice = inspection.services.fold<double>(0.0, (sum, service) => sum + service.price);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.assignment, color: Colors.blue[600]),
            title: Text(
              'الفحص #${inspection.id}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(customerName),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'بانتظار العرض',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.orange),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                Row(
                  children: [
                    Icon(Icons.directions_car, size: 18, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(vehicleInfo, style: TextStyle(color: Colors.grey[700])),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.build, size: 18, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text('الخدمات: $servicesCount', style: TextStyle(color: Colors.grey[700])),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.attach_money, size: 18, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      'إجمالي الخدمات: ${totalPrice.toStringAsFixed(2)} ريال',
                      style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 18, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      dateFormatter.format(inspection.createdAt),
                      style: TextStyle(color: Colors.grey[700], fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _navigateToQuoteDetails(inspection),
                icon: const Icon(Icons.create),
                label: const Text('إنشاء عرض سعر'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
