import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:yaman_hybrid_flutter_app/core/providers/locale_provider.dart';
import 'package:yaman_hybrid_flutter_app/shared/widgets/language_toggle_button.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة التحكم الرئيسية (Master Control)'),
          elevation: 0,
          actions: [
            const LanguageToggleButton(showText: false),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => context.go('/notifications'),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.account_circle_outlined),
              onSelected: (value) {
                switch (value) {
                  case 'profile':
                    context.go('/profile');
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
                const PopupMenuItem(value: 'profile', child: Text('الملف الشخصي')),
                const PopupMenuItem(value: 'settings', child: Text('الإعدادات')),
                const PopupMenuDivider(),
                const PopupMenuItem(value: 'logout', child: Text('تسجيل الخروج')),
              ],
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async => await Future.delayed(const Duration(seconds: 1)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeSection(context),
                const SizedBox(height: 24),
                _buildTopMetricsSection(context),
                const SizedBox(height: 24),
                _buildSystemMonitoringSection(context),
                const SizedBox(height: 24),
                _buildApplicationSectionsGrid(context),
                const SizedBox(height: 24),
                _buildAdminToolsSection(context),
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
                    'مرحباً مدير النظام',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'أنت على المنصة الرئيسية للتحكم الكامل بالنظام',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopMetricsSection(BuildContext context) {
    const metrics = [
      ('الإيرادات اليوم', '12,500 ريال', Icons.today, 0xFF3B82F6),
      ('الإيرادات الشهر', '285,750 ريال', Icons.calendar_month, 0xFF10B981),
      ('الإيرادات الكلي', '1,258,950 ريال', Icons.trending_up, 0xFF06B6D4),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('المؤشرات المالية الرئيسية', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: [
            for (final (title, value, icon, color) in metrics)
              _buildMetricCard(context, title, value, icon, color),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard(BuildContext context, String title, String value, IconData icon, int colorInt) {
    final color = Color(colorInt);
    return Card(
      elevation: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 4),
            Text(title, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }



  Widget _buildSystemMonitoringSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('مراقبة النظام', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildMonitoringCard(context, 'السيارات داخل الورشة الآن', '23', 0xFF3B82F6),
        const SizedBox(height: 12),
        _buildMonitoringCard(context, 'السيارات جاهزة للتسليم', '12', 0xFF10B981),
        const SizedBox(height: 12),
        _buildMonitoringCard(context, 'أوامر العمل المتأخرة', '8', 0xFFEF4444),
        const SizedBox(height: 12),
        _buildMonitoringCard(context, 'الفحوصات المعلقة', '15', 0xFFF59E0B),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildMonitoringCard(context, 'المهندسين النشطين', '8', 0xFF8B5CF6)),
            const SizedBox(width: 12),
            Expanded(child: _buildMonitoringCard(context, 'سيارات Return', '3', 0xFF06B6D4)),
          ],
        ),
      ],
    );
  }

  Widget _buildMonitoringCard(BuildContext context, String title, String count, int colorInt) {
    final color = Color(colorInt);
    return Card(
      elevation: 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.2),
              child: Text(count, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: Theme.of(context).textTheme.bodyMedium)),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicationSectionsGrid(BuildContext context) {
    const sections = [
      ('الفحوصات', Icons.search, '/inspections', 0xFF3B82F6),
      ('أوامر العمل', Icons.work_outline, '/work-orders', 0xFF10B981),
      ('المهام', Icons.assignment, '/tasks', 0xFF8B5CF6),
      ('الفحص النهائي', Icons.verified_user, '/quality-check', 0xFFEF4444),
      ('المبيعات و العروض', Icons.local_offer, '/sales/home', 0xFFF59E0B),
      ('المركبات', Icons.directions_car, '/vehicles', 0xFF06B6D4),
      ('العملاء', Icons.people, '/customers', 0xFF1E40AF),
      ('المهندسين', Icons.engineering, '/engineers', 0xFF7C3AED),
      ('المشرفين', Icons.supervisor_account, '/work-orders/supervisor', 0xFF059669),
      ('الفواتير', Icons.receipt, '/reports', 0xFFDC2626),
      ('التقارير', Icons.bar_chart, '/reports', 0xFF14B8A6),
      ('المحادثات', Icons.chat_bubble_outline, '/chat', 0xFF0891B2),
      ('الذكاء الاصطناعي', Icons.smart_toy, '/ai-assistant', 0xFF6366F1),
      ('التحليلات', Icons.analytics, '/analytics', 0xFF84CC16),
      ('الإشعارات', Icons.notifications, '/notifications', 0xFFF59E0B),
      ('سجل الخدمات', Icons.history, '/service-history', 0xFF8B5CF6),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الأقسام الرئيسية', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.0,
          children: [
            for (final (title, icon, route, color) in sections)
              _buildSectionCard(context, title, icon, route, color),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionCard(BuildContext context, String title, IconData icon, String route, int colorInt) {
    final color = Color(colorInt);
    return InkWell(
      onTap: () => context.go(route),
      child: Card(
        elevation: 1,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withValues(alpha: 0.15), color.withValues(alpha: 0.05)],
            ),
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 6),
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminToolsSection(BuildContext context) {
    const tools = [
      ('إدارة المستخدمين', Icons.manage_accounts, '/users'),
      ('إدارة الخدمات', Icons.build, '/services'),
      ('التقارير المتقدمة', Icons.assessment, '/reports'),
      ('الإعدادات العامة', Icons.settings, '/settings'),
      ('إدارة المهندسين', Icons.engineering, '/engineers'),
      ('إدارة الفواتير', Icons.receipt_long, '/reports'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الأدوات الإدارية', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tools.length,
          itemBuilder: (context, index) {
            final (title, icon, route) = tools[index];
            return InkWell(
              onTap: () => context.go(route),
              child: Card(
                elevation: 1,
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24),
                      const SizedBox(width: 16),
                      Expanded(child: Text(title, style: Theme.of(context).textTheme.bodyMedium)),
                      Icon(Icons.arrow_forward_ios, size: 16, color: Theme.of(context).colorScheme.primary),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
