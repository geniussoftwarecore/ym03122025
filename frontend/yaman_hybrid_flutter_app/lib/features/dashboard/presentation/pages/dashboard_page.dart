import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:yaman_hybrid_flutter_app/generated/l10n.dart';
import 'package:yaman_hybrid_flutter_app/core/providers/locale_provider.dart';
import 'package:yaman_hybrid_flutter_app/shared/widgets/language_toggle_button.dart';
import '../../../../core/authorization/authorization_helper.dart';
import '../../../../core/mock/mock_auth_repository.dart';

class MockRecentActivity {
  final String title;
  final String subtitle;
  final String date;
  final IconData icon;
  final Color iconColor;

  MockRecentActivity({
    required this.title,
    required this.subtitle,
    required this.date,
    required this.icon,
    required this.iconColor,
  });
}

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  static const List<Map<String, dynamic>> mockKpis = [
    {
      'title': 'أوامر العمل',
      'value': '156',
      'trend': '+12%',
      'icon': Icons.work_outline,
      'color': Color(0xFF3B82F6),
      'route': '/work-orders',
    },
    {
      'title': 'الفحوصات المعلقة',
      'value': '23',
      'trend': '+5%',
      'icon': Icons.search,
      'color': Color(0xFF10B981),
      'route': '/inspections',
    },
    {
      'title': 'المهندسون النشطون',
      'value': '8',
      'trend': '0%',
      'icon': Icons.engineering,
      'color': Color(0xFF8B5CF6),
      'route': '/engineers',
    },
    {
      'title': 'العملاء',
      'value': '340',
      'trend': '+8%',
      'icon': Icons.people,
      'color': Color(0xFFF59E0B),
      'route': '/customers',
    },
    {
      'title': 'المركبات المسجلة',
      'value': '285',
      'trend': '+15%',
      'icon': Icons.directions_car,
      'color': Color(0xFFEF4444),
      'route': '/vehicles',
    },
    {
      'title': 'الإيرادات الشهرية',
      'value': '45,250 ريال',
      'trend': '+22%',
      'icon': Icons.attach_money,
      'color': Color(0xFF06B6D4),
      'route': '/reports',
    },
  ];

  static const List<Map<String, dynamic>> mockShortcuts = [
    {
      'title': 'الفحوصات',
      'icon': Icons.assignment_turned_in,
      'color': Color(0xFF3B82F6),
      'route': '/inspections',
    },
    {
      'title': 'عروض الأسعار',
      'icon': Icons.description,
      'color': Color(0xFF10B981),
      'route': '/sales/home',
    },
    {
      'title': 'أوامر العمل',
      'icon': Icons.work,
      'color': Color(0xFF8B5CF6),
      'route': '/work-orders',
    },
    {
      'title': 'المهندسون',
      'icon': Icons.person_outline,
      'color': Color(0xFFF59E0B),
      'route': '/engineers',
    },
    {
      'title': 'السيارات',
      'icon': Icons.directions_car,
      'color': Color(0xFFEF4444),
      'route': '/vehicles',
    },
    {'title': 'العملاء', 'icon': Icons.people, 'color': Color(0xFF06B6D4), 'route': '/customers'},
    {'title': 'الخدمات', 'icon': Icons.build, 'color': Color(0xFF8B5CF6), 'route': '/services'},
    {'title': 'التقارير', 'icon': Icons.bar_chart, 'color': Color(0xFF3B82F6), 'route': '/reports'},
    {
      'title': 'المالية',
      'icon': Icons.attach_money,
      'color': Color(0xFF10B981),
      'route': '/analytics',
    },
    {
      'title': 'الذكاء الاصطناعي',
      'icon': Icons.smart_toy,
      'color': Color(0xFFF59E0B),
      'route': '/ai-assistant',
    },
    {
      'title': 'الإشعارات',
      'icon': Icons.notifications,
      'color': Color(0xFFEF4444),
      'route': '/notifications',
    },
    {
      'title': 'الإعدادات',
      'icon': Icons.settings,
      'color': Color(0xFF06B6D4),
      'route': '/settings',
    },
  ];

  static const List<Map<String, dynamic>> mockMonthlyRevenue = [
    {'month': 'يناير', 'revenue': 32000},
    {'month': 'فبراير', 'revenue': 38000},
    {'month': 'مارس', 'revenue': 35000},
    {'month': 'أبريل', 'revenue': 41000},
    {'month': 'مايو', 'revenue': 45250},
  ];

  static const List<Map<String, dynamic>> mockWorkOrderStatus = [
    {'status': 'مكتمل', 'count': 87, 'percentage': 55.8},
    {'status': 'قيد التنفيذ', 'count': 45, 'percentage': 28.8},
    {'status': 'معلق', 'count': 24, 'percentage': 15.4},
  ];

  static final List<MockRecentActivity> mockRecentActivities = [
    MockRecentActivity(
      title: 'أمر عمل #WO-2024-156',
      subtitle: 'تم إكمال استبدال محرك السيارة',
      date: 'منذ ساعة',
      icon: Icons.check_circle,
      iconColor: Colors.green,
    ),
    MockRecentActivity(
      title: 'فحص جديد للسيارة Toyota Corolla',
      subtitle: 'تم تسجيل فحص شامل للمركبة',
      date: 'منذ ساعتين',
      icon: Icons.assignment_turned_in,
      iconColor: Colors.blue,
    ),
    MockRecentActivity(
      title: 'عرض سعر تم إرساله',
      subtitle: 'تم إرسال عرض السعر للعميل أحمد محمد',
      date: 'منذ 3 ساعات',
      icon: Icons.send,
      iconColor: Colors.purple,
    ),
    MockRecentActivity(
      title: 'عميل جديد: فاطمة سالم',
      subtitle: 'تم تسجيل عميل جديد في النظام',
      date: 'منذ 4 ساعات',
      icon: Icons.person_add,
      iconColor: Colors.orange,
    ),
    MockRecentActivity(
      title: 'مركبة جديدة: BMW X5 2023',
      subtitle: 'تم إضافة مركبة جديدة للقائمة',
      date: 'منذ يوم',
      icon: Icons.directions_car,
      iconColor: Colors.red,
    ),
  ];

  static const Map<String, dynamic> mockSummary = {
    'totalCustomers': '340',
    'totalVehicles': '285',
    'totalInspections': '847',
    'totalWorkOrders': '156',
    'totalEngineers': '12',
    'totalRevenue': '158,750 ريال',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: Text(S.of(context).dashboard),
          actions: [
            const LanguageToggleButton(showText: false),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {
                context.go('/notifications');
              },
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.account_circle_outlined),
              onSelected: (value) {
                switch (value) {
                  case 'profile':
                    break;
                  case 'settings':
                    context.go('/settings');
                    break;
                  case 'logout':
                    context.go('/login');
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'profile',
                  onTap: () {
                    context.go('/profile');
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.person_outline),
                      const SizedBox(width: 8),
                      Text(S.of(context).profile),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'settings',
                  child: Row(
                    children: [
                      const Icon(Icons.settings_outlined),
                      const SizedBox(width: 8),
                      Text(S.of(context).settings),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      const Icon(Icons.logout_outlined),
                      const SizedBox(width: 8),
                      Text(S.of(context).logout),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(seconds: 1));
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeSection(context),
                const SizedBox(height: 24),
                _buildHeaderStatistics(context),
                const SizedBox(height: 24),
                _buildKpiSection(context),
                const SizedBox(height: 24),
                _buildShortcutsSection(context),
                const SizedBox(height: 24),
                _buildChartsSection(context),
                const SizedBox(height: 24),
                _buildRecentActivitiesSection(context),
                const SizedBox(height: 24),
                _buildSystemSummarySection(context),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.admin_panel_settings, size: 32, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أهلاً، مدير النظام',
                    style: Theme.of(
                      context,
                    ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'مرحباً بك في لوحة التحكم الرئيسية',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.wb_sunny_outlined, color: Theme.of(context).colorScheme.primary, size: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderStatistics(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildStatCard(
          context,
          'العملاء',
          mockSummary['totalCustomers'] as String,
          Icons.people,
          Colors.blue,
        ),
        _buildStatCard(
          context,
          'السيارات',
          mockSummary['totalVehicles'] as String,
          Icons.directions_car,
          Colors.red,
        ),
        _buildStatCard(
          context,
          'الفحوصات',
          mockSummary['totalInspections'] as String,
          Icons.assignment,
          Colors.orange,
        ),
        _buildStatCard(
          context,
          'أوامر العمل',
          mockSummary['totalWorkOrders'] as String,
          Icons.work,
          Colors.purple,
        ),
        _buildStatCard(
          context,
          'المهندسون',
          mockSummary['totalEngineers'] as String,
          Icons.engineering,
          Colors.green,
        ),
        _buildStatCard(
          context,
          'الإيرادات',
          mockSummary['totalRevenue'] as String,
          Icons.trending_up,
          Colors.teal,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: color),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المؤشرات الرئيسية',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: List.generate(mockKpis.length, (index) {
            return _buildKpiCard(context, mockKpis[index]);
          }),
        ),
      ],
    );
  }

  Widget _buildKpiCard(BuildContext context, Map<String, dynamic> kpi) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () {
          context.go(kpi['route'] as String);
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                (kpi['color'] as Color).withValues(alpha: 0.1),
                (kpi['color'] as Color).withValues(alpha: 0.05),
              ],
            ),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (kpi['color'] as Color).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(kpi['icon'] as IconData, color: kpi['color'] as Color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                kpi['value'] as String,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: kpi['color'] as Color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                kpi['title'] as String,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  kpi['trend'] as String,
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShortcutsSection(BuildContext context) {
    final userRole = MockAuthRepository.currentSession?.role;
    final filteredShortcuts = _getFilteredShortcuts(userRole);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الاختصارات السريعة',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: List.generate(filteredShortcuts.length, (index) {
            return _buildShortcutCard(context, filteredShortcuts[index]);
          }),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _getFilteredShortcuts(String? role) {
    return mockShortcuts.where((shortcut) {
      final route = shortcut['route'] as String;
      return AuthorizationHelper.canAccessPath(role, route);
    }).toList();
  }

  Widget _buildShortcutCard(BuildContext context, Map<String, dynamic> shortcut) {
    return Card(
      elevation: 1,
      child: InkWell(
        onTap: () {
          context.go(shortcut['route'] as String);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (shortcut['color'] as Color).withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                shortcut['icon'] as IconData,
                color: shortcut['color'] as Color,
                size: 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              shortcut['title'] as String,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الإحصائيات والمخططات',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildRevenueChart(context),
        const SizedBox(height: 16),
        _buildStatusChart(context),
      ],
    );
  }

  Widget _buildRevenueChart(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الإيرادات الشهرية',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(mockMonthlyRevenue.length, (index) {
                  final item = mockMonthlyRevenue[index];
                  const maxRevenue = 45000.0;
                  final height = (item['revenue'] as int) / maxRevenue * 140;

                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: height,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(8),
                              topRight: Radius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item['month'] as String,
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: List.generate(mockMonthlyRevenue.length, (index) {
                final item = mockMonthlyRevenue[index];
                return Expanded(
                  child: Text(
                    '${item['revenue']}',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChart(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'حالة أوامر العمل',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Column(
              children: List.generate(mockWorkOrderStatus.length, (index) {
                final item = mockWorkOrderStatus[index];
                final percentage = item['percentage'] as double;
                final color = [Colors.green, Colors.orange, Colors.red][index];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item['status'] as String,
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                          ),
                          Text(
                            '${item['count']} (${percentage.toStringAsFixed(1)}%)',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: percentage / 100,
                          minHeight: 8,
                          backgroundColor: color.withValues(alpha: 0.2),
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivitiesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'النشاطات الأخيرة',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: mockRecentActivities.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final activity = mockRecentActivities[index];
              return ListTile(
                onTap: () {
                  context.go('/work-orders');
                },
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: activity.iconColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(activity.icon, color: activity.iconColor, size: 20),
                ),
                title: Text(
                  activity.title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      activity.subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      activity.date,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
                trailing: Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSystemSummarySection(BuildContext context) {
    return Card(
      elevation: 2,
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ملخص النظام',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildSummaryItem(
                  context,
                  'عدد العملاء',
                  mockSummary['totalCustomers'] as String,
                  Icons.people,
                  Colors.blue,
                ),
                _buildSummaryItem(
                  context,
                  'عدد المركبات',
                  mockSummary['totalVehicles'] as String,
                  Icons.directions_car,
                  Colors.red,
                ),
                _buildSummaryItem(
                  context,
                  'إجمالي الفحوصات',
                  mockSummary['totalInspections'] as String,
                  Icons.assignment,
                  Colors.orange,
                ),
                _buildSummaryItem(
                  context,
                  'إجمالي الأوامر',
                  mockSummary['totalWorkOrders'] as String,
                  Icons.work_outline,
                  Colors.purple,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
