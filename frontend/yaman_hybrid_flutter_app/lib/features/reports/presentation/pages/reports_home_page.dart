import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/mock/mock_reports_repository.dart';
import '../../../../core/providers/locale_provider.dart';

class ReportsHomePage extends ConsumerStatefulWidget {
  const ReportsHomePage({super.key});

  @override
  ConsumerState<ReportsHomePage> createState() => _ReportsHomePageState();
}

class _ReportsHomePageState extends ConsumerState<ReportsHomePage> {
  late MockReportsRepository _reportsRepository;
  bool _isLoading = true;
  RevenueReport? _revenueReport;
  WorkOrdersReport? _workOrdersReport;
  EngineerReport? _engineerReport;
  CustomerReport? _customerReport;

  @override
  void initState() {
    super.initState();
    _reportsRepository = MockReportsRepository();
    _loadReports();
  }

  Future<void> _loadReports() async {
    try {
      setState(() => _isLoading = true);

      final revenue = await _reportsRepository.getRevenueReport();
      final workOrders = await _reportsRepository.getWorkOrdersReport();
      final engineers = await _reportsRepository.getEngineerReport();
      final customers = await _reportsRepository.getCustomerReport();

      if (mounted) {
        setState(() {
          _revenueReport = revenue;
          _workOrdersReport = workOrders;
          _engineerReport = engineers;
          _customerReport = customers;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل التقارير: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('التقارير والإحصائيات'),
          elevation: 0,
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadReports,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (_revenueReport != null)
                        _buildRevenueCard(_revenueReport!),
                      const SizedBox(height: 16),
                      if (_workOrdersReport != null)
                        _buildWorkOrdersCard(_workOrdersReport!),
                      const SizedBox(height: 16),
                      if (_engineerReport != null)
                        _buildEngineersCard(_engineerReport!),
                      const SizedBox(height: 16),
                      if (_customerReport != null)
                        _buildCustomersCard(_customerReport!),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildRevenueCard(RevenueReport report) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'الإيرادات',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Icon(Icons.trending_up, color: Colors.green[400]),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetricItem(
                  'اليوم',
                  _formatCurrency(report.todayRevenue),
                ),
                _buildMetricItem(
                  'الأسبوع',
                  _formatCurrency(report.weekRevenue),
                ),
                _buildMetricItem(
                  'الشهر',
                  _formatCurrency(report.monthRevenue),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.go('/reports/revenue'),
                icon: const Icon(Icons.bar_chart),
                label: const Text('عرض التفاصيل'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkOrdersCard(WorkOrdersReport report) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'أوامر العمل',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Icon(Icons.assignment, color: Colors.blue[400]),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetricItem(
                  'الإجمالي',
                  '${report.totalWorkOrders}',
                ),
                _buildMetricItem(
                  'مكتملة',
                  '${report.completedOrders}',
                ),
                _buildMetricItem(
                  'قيد التنفيذ',
                  '${report.inProgressOrders}',
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildMetricItem(
              'معدل الإرجاع',
              '${report.returnRate.toStringAsFixed(1)}%',
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.go('/reports/work-orders'),
                icon: const Icon(Icons.analytics),
                label: const Text('عرض التفاصيل'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEngineersCard(EngineerReport report) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'أداء المهندسين',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Icon(Icons.people, color: Colors.orange[400]),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetricItem(
                  'إجمالي',
                  '${report.totalEngineers}',
                ),
                _buildMetricItem(
                  'متوسط التقييم',
                  '${report.averageRating.toStringAsFixed(1)}/5',
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (report.engineersPerformance.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'أفضل مهندس:',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      report.engineersPerformance.first.engineerName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.go('/reports/engineers'),
                icon: const Icon(Icons.bar_chart),
                label: const Text('عرض التفاصيل'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomersCard(CustomerReport report) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'العملاء',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Icon(Icons.person_outline, color: Colors.purple[400]),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetricItem(
                  'إجمالي',
                  '${report.totalCustomers}',
                ),
                _buildMetricItem(
                  'وفيين',
                  '${report.loyalCustomers}',
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildMetricItem(
              'متوسط الإنفاق',
              _formatCurrency(report.averageSpending),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => context.go('/reports/customers'),
                icon: const Icon(Icons.people),
                label: const Text('عرض التفاصيل'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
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
