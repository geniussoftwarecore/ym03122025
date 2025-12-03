import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/mock/mock_reports_repository.dart';
import '../../../../core/providers/locale_provider.dart';
import 'filters_modal.dart';

class ReportDetailsPage extends ConsumerStatefulWidget {
  final String reportType;

  const ReportDetailsPage({required this.reportType, super.key});

  @override
  ConsumerState<ReportDetailsPage> createState() => _ReportDetailsPageState();
}

class _ReportDetailsPageState extends ConsumerState<ReportDetailsPage> {
  late MockReportsRepository _reportsRepository;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _reportsRepository = MockReportsRepository();
    _startDate = DateTime.now().subtract(const Duration(days: 30));
    _endDate = DateTime.now();
  }

  Future<void> _showFiltersModal() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      builder: (context) => FiltersModal(
        startDate: _startDate,
        endDate: _endDate,
      ),
    );

    if (result != null) {
      setState(() {
        _startDate = result['startDate'] as DateTime?;
        _endDate = result['endDate'] as DateTime?;
      });
    }
  }

  String _getReportTitle() {
    switch (widget.reportType) {
      case 'revenue':
        return 'تقرير الإيرادات';
      case 'work-orders':
        return 'تقرير أوامر العمل';
      case 'engineers':
        return 'تقرير أداء المهندسين';
      case 'customers':
        return 'تقرير العملاء';
      default:
        return 'التقرير';
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_getReportTitle()),
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_alt),
              onPressed: _showFiltersModal,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildDateRangeDisplay(),
              const SizedBox(height: 16),
              _buildReportContent(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateRangeDisplay() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              const Text(
                'من',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                _startDate != null
                    ? DateFormat('dd/MM/yyyy', 'ar_YE').format(_startDate!)
                    : '-',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Column(
            children: [
              const Text(
                'إلى',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                _endDate != null
                    ? DateFormat('dd/MM/yyyy', 'ar_YE').format(_endDate!)
                    : '-',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReportContent() {
    switch (widget.reportType) {
      case 'revenue':
        return _buildRevenueDetails();
      case 'work-orders':
        return _buildWorkOrdersDetails();
      case 'engineers':
        return _buildEngineersDetails();
      case 'customers':
        return _buildCustomersDetails();
      default:
        return const Text('نوع التقرير غير معروف');
    }
  }

  Widget _buildRevenueDetails() {
    return FutureBuilder<RevenueReport>(
      future: _reportsRepository.getRevenueReport(
        startDate: _startDate,
        endDate: _endDate,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData) {
          return const Center(child: Text('لا توجد بيانات'));
        }

        final report = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatCard('إجمالي الإيرادات', _formatCurrency(report.totalRevenue),
                Colors.green),
            const SizedBox(height: 16),
            const Text('الإيرادات حسب الخدمة',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...report.revenueByService
                .take(10)
                .map((service) => _buildTableRow(
                      service.serviceName,
                      _formatCurrency(service.totalRevenue),
                      '${service.count} مرات',
                    )),
            const SizedBox(height: 16),
            const Text('الإيرادات حسب المهندس',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...report.revenueByEngineer
                .take(10)
                .map((engineer) => _buildTableRow(
                      engineer.engineerName,
                      _formatCurrency(engineer.totalRevenue),
                      '${engineer.completedTasks} مهام',
                    )),
          ],
        );
      },
    );
  }

  Widget _buildWorkOrdersDetails() {
    return FutureBuilder<WorkOrdersReport>(
      future: _reportsRepository.getWorkOrdersReport(
        startDate: _startDate,
        endDate: _endDate,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData) {
          return const Center(child: Text('لا توجد بيانات'));
        }

        final report = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard(
                    'إجمالي', '${report.totalWorkOrders}', Colors.blue),
                _buildStatCard('مكتملة', '${report.completedOrders}',
                    Colors.green),
                _buildStatCard('قيد التنفيذ',
                    '${report.inProgressOrders}', Colors.orange),
              ],
            ),
            const SizedBox(height: 16),
            _buildStatCard(
                'معدل الإرجاع',
                '${report.returnRate.toStringAsFixed(1)}%',
                Colors.red),
            const SizedBox(height: 16),
            _buildStatCard(
                'متوسط وقت الصيانة',
                '${report.averageRepairTime.toStringAsFixed(0)} دقيقة',
                Colors.purple),
            const SizedBox(height: 16),
            const Text('الخدمات الأكثر طلبًا',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...report.popularServices
                .take(10)
                .map((service) => _buildTableRow(
                      service.serviceName,
                      '${service.count} مرات',
                      _formatCurrency(service.totalRevenue),
                    )),
          ],
        );
      },
    );
  }

  Widget _buildEngineersDetails() {
    return FutureBuilder<EngineerReport>(
      future: _reportsRepository.getEngineerReport(
        startDate: _startDate,
        endDate: _endDate,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData) {
          return const Center(child: Text('لا توجد بيانات'));
        }

        final report = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('إجمالي', '${report.totalEngineers}',
                    Colors.blue),
                _buildStatCard('متوسط التقييم',
                    '${report.averageRating.toStringAsFixed(1)}/5', Colors.green),
              ],
            ),
            const SizedBox(height: 16),
            const Text('أداء المهندسين',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...report.engineersPerformance.map((engineer) {
              final completionPercentage =
                  engineer.completionRate.toStringAsFixed(0);
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            engineer.engineerName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: engineer.rating >= 4
                                  ? Colors.green[100]
                                  : Colors.orange[100],
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${engineer.rating.toStringAsFixed(1)}/5',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: engineer.rating >= 4
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              'المهام: ${engineer.totalTasks}'),
                          Text(
                              'مكتملة: ${engineer.completedTasks}'),
                          Text(
                              'متأخرة: ${engineer.delayedTasks}'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: engineer.completionRate / 100,
                          minHeight: 6,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            engineer.completionRate >= 80
                                ? Colors.green
                                : Colors.orange,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$completionPercentage% اكتمال',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildCustomersDetails() {
    return FutureBuilder<CustomerReport>(
      future: _reportsRepository.getCustomerReport(
        startDate: _startDate,
        endDate: _endDate,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData) {
          return const Center(child: Text('لا توجد بيانات'));
        }

        final report = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('إجمالي', '${report.totalCustomers}',
                    Colors.blue),
                _buildStatCard(
                    'وفيين', '${report.loyalCustomers}', Colors.green),
              ],
            ),
            const SizedBox(height: 16),
            _buildStatCard(
                'متوسط الإنفاق',
                _formatCurrency(report.averageSpending),
                Colors.purple),
            const SizedBox(height: 16),
            const Text('أفضل العملاء',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...report.topCustomers
                .take(10)
                .map((customer) => _buildTableRow(
                      customer.customerName,
                      _formatCurrency(customer.totalSpent),
                      '${customer.visitCount} زيارات',
                    )),
            const SizedBox(height: 16),
            const Text('العملاء الوفيين',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (report.returningCustomers.isEmpty)
              const Text('لا يوجد عملاء وفيين')
            else
              ...report.returningCustomers
                  .take(10)
                  .map((customer) => _buildTableRow(
                        customer.customerName,
                        '${customer.vehicleCount} مركبات',
                        '${customer.visitCount} زيارات',
                      )),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTableRow(String col1, String col2, String col3) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(col1, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Text(col2, style: const TextStyle(color: Colors.grey)),
          Text(col3, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  String _formatCurrency(double amount) {
    return NumberFormat.currency(
      locale: 'ar_YE',
      symbol: 'ر.ي',
      decimalDigits: 0,
    ).format(amount);
  }
}
