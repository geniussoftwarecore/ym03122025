import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../authorization/authorization_helper.dart';
import '../mock/mock_auth_repository.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_customer_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_engineer_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_sales_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_supervisor_page.dart';
import '../../features/work_orders/presentation/pages/work_order_list_page.dart';
import '../../features/work_orders/presentation/pages/work_orders_page.dart';
import '../../features/work_orders/presentation/pages/task_list_page.dart';
import '../../features/work_orders/presentation/pages/supervisor_dashboard_page.dart';
import '../../features/work_orders/presentation/pages/delivery_page.dart';
import '../../features/inspections/presentation/pages/inspections_list_page_production.dart';
import '../../features/inspections/presentation/pages/create_inspection_page.dart';
import '../../features/quotes/presentation/pages/create_quote_page.dart';
import '../../features/quotes/presentation/pages/electronic_signature_page.dart';
import '../../features/customers/presentation/pages/customers_list_page_production.dart';
import '../../features/customers/presentation/pages/customers_page.dart';
import '../../features/vehicles/presentation/pages/vehicle_list_page.dart';
import '../../features/vehicles/presentation/pages/vehicles_page.dart';
import '../../features/chat/presentation/pages/enhanced_chat_page.dart';
import '../../features/chat/presentation/pages/chat_list_page.dart';
import '../../features/chat/presentation/pages/chat_room_page.dart';
import '../../features/ai_assistant/presentation/pages/ai_assistant_page.dart';
import '../../features/ai_assistant/presentation/pages/ai_work_order_assistant_page.dart';
import '../../features/reports/presentation/pages/reports_home_page.dart';
import '../../features/reports/presentation/pages/report_details_page.dart';
import '../../features/reports/presentation/pages/enhanced_reports_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/services/presentation/pages/services_management_page.dart';
import '../../features/engineers/presentation/pages/engineers_management_page.dart';
import '../../features/sales/presentation/pages/sales_dashboard_page.dart';
import '../../features/sales/presentation/pages/sales_home_page.dart';
import '../../features/sales/presentation/pages/quote_details_page.dart';
import '../../features/sales/presentation/pages/quote_preview_page.dart';
import '../../features/work_orders/presentation/pages/quality_check_page.dart';
import '../../features/work_orders/presentation/pages/advanced_work_order_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/inventory/presentation/pages/inventory_management_page.dart';
import '../../features/warranty/presentation/pages/warranty_management_page.dart';
import '../../features/notifications/presentation/pages/notifications_center_page.dart';
import '../../features/analytics/presentation/pages/analytics_dashboard_page.dart';
import '../../features/service_history/presentation/pages/service_history_page.dart';
import '../../features/work_orders/presentation/pages/work_orders_home_page.dart';
import '../../features/work_orders/presentation/pages/work_order_details_page.dart';
import '../../features/work_orders/presentation/pages/supervisor_review_page.dart';
import '../../features/work_orders/presentation/pages/vehicle_delivery_page.dart';
import '../../features/work_orders/presentation/pages/tasks_home_page.dart';
import '../../features/work_orders/presentation/pages/task_details_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/unauthorized_page.dart';
import '../../features/users/presentation/pages/users_list_page.dart';
import '../../features/users/presentation/pages/add_user_page.dart';
import '../../features/users/presentation/pages/edit_user_page.dart';
import '../../features/users/presentation/pages/user_details_page.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/login',
    routes: [
      // Authentication Routes
      GoRoute(path: '/login', name: 'login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),

      // Role-Based Dashboard Routes
      GoRoute(
        path: '/admin_dashboard',
        name: 'admin_dashboard',
        builder: (context, state) => const AdminDashboardPage(),
      ),
      GoRoute(
        path: '/sales_dashboard',
        name: 'sales_dashboard',
        builder: (context, state) => const SalesDashboardPage(),
      ),
      GoRoute(
        path: '/quality_check',
        name: 'quality_check',
        builder: (context, state) {
          final workOrderNumber = state.uri.queryParameters['workOrderNumber'] ?? '#WO001';
          return QualityCheckPage(workOrderNumber: workOrderNumber);
        },
      ),
      GoRoute(
        path: '/customer_home',
        name: 'customer_home',
        builder: (context, state) => const CustomersListPageProduction(),
      ),

      // Main App Routes
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/dashboard/customer',
        name: 'dashboard_customer',
        builder: (context, state) => const DashboardCustomerPage(),
      ),
      GoRoute(
        path: '/dashboard/engineer',
        name: 'dashboard_engineer',
        builder: (context, state) => const DashboardEngineerPage(),
      ),
      GoRoute(
        path: '/dashboard/sales',
        name: 'dashboard_sales',
        builder: (context, state) => const DashboardSalesPage(),
      ),
      GoRoute(
        path: '/dashboard/supervisor',
        name: 'dashboard_supervisor',
        builder: (context, state) => const DashboardSupervisorPage(),
      ),

      // Work Orders Routes
      GoRoute(
        path: '/work-orders',
        name: 'work-orders',
        builder: (context, state) => const WorkOrderListPage(),
      ),
      GoRoute(
        path: '/work-orders/new',
        name: 'work-order-new',
        builder: (context, state) => const WorkOrdersPage(),
      ),
      GoRoute(
        path: '/work-orders/tasks',
        name: 'work-orders-tasks',
        builder: (context, state) => const TaskListPage(),
      ),
      GoRoute(
        path: '/work-orders/supervisor',
        name: 'work-orders-supervisor',
        builder: (context, state) => const SupervisorDashboardPage(),
      ),
      GoRoute(
        path: '/work-orders/delivery',
        name: 'work-orders-delivery',
        builder: (context, state) => const DeliveryPage(),
      ),

      GoRoute(
        path: '/work-orders/home',
        name: 'work-orders-home',
        builder: (context, state) => const WorkOrdersHomePage(),
      ),

      GoRoute(
        path: '/work-orders/details/:id',
        name: 'work-order-details',
        builder: (context, state) {
          final workOrderId = state.pathParameters['id'] ?? '0';
          final workOrder = state.extra as dynamic;
          return WorkOrderDetailsPage(id: workOrderId, workOrder: workOrder);
        },
      ),

      GoRoute(
        path: '/work-orders/supervisor/:id',
        name: 'work-order-supervisor',
        builder: (context, state) {
          final workOrderId = state.pathParameters['id'] ?? '0';
          final workOrder = state.extra as dynamic;
          return SupervisorReviewPage(id: workOrderId, workOrder: workOrder);
        },
      ),

      GoRoute(
        path: '/work-orders/delivery/:id',
        name: 'work-order-delivery',
        builder: (context, state) {
          final workOrderId = state.pathParameters['id'] ?? '0';
          final workOrder = state.extra as dynamic;
          return VehicleDeliveryPage(id: workOrderId, workOrder: workOrder);
        },
      ),

      GoRoute(
        path: '/tasks',
        name: 'tasks',
        builder: (context, state) => const TasksHomePage(),
      ),

      GoRoute(
        path: '/tasks/details/:id',
        name: 'task-details',
        builder: (context, state) {
          final taskId = state.pathParameters['id'] ?? '0';
          final task = state.extra as dynamic;
          return TaskDetailsPage(id: taskId, task: task);
        },
      ),

      // Inspections Routes
      GoRoute(
        path: '/inspections',
        name: 'inspections',
        builder: (context, state) => const InspectionsListPageProduction(),
      ),
      GoRoute(
        path: '/inspections/new',
        name: 'inspection-new',
        builder: (context, state) => const CreateInspectionPage(),
      ),

      // Quotes Routes
      GoRoute(
        path: '/quotes/create',
        name: 'quote-create',
        builder: (context, state) {
          // Extract parameters from state
          final inspectionId = state.uri.queryParameters['inspectionId'];
          final inspectionServices = state.extra as List<Map<String, dynamic>>?;
          final customerInfo = state.extra as Map<String, dynamic>?;
          final vehicleInfo = state.extra as Map<String, dynamic>?;

          return CreateQuotePage(
            inspectionId: int.tryParse(inspectionId ?? '') ?? 0,
            inspectionServices: inspectionServices ?? [],
            customerInfo: customerInfo ?? {},
            vehicleInfo: vehicleInfo ?? {},
          );
        },
      ),
      GoRoute(
        path: '/quotes/sign',
        name: 'quote-sign',
        builder: (context, state) {
          final quoteId = state.uri.queryParameters['quoteId'];
          final quoteNumber = state.uri.queryParameters['quoteNumber'];
          final totalAmount = state.uri.queryParameters['totalAmount'];
          final items = state.extra as List<Map<String, dynamic>>?;

          return ElectronicSignaturePage(
            quoteId: int.tryParse(quoteId ?? '') ?? 0,
            quoteNumber: quoteNumber ?? '',
            totalAmount: double.tryParse(totalAmount ?? '') ?? 0.0,
            items: items ?? [],
          );
        },
      ),

      // Customers Routes
      GoRoute(
        path: '/customers',
        name: 'customers',
        builder: (context, state) => const CustomersListPageProduction(),
      ),
      GoRoute(
        path: '/customers/new',
        name: 'customer-new',
        builder: (context, state) => const CustomersPage(),
      ),

      // Vehicles Routes
      GoRoute(
        path: '/vehicles',
        name: 'vehicles',
        builder: (context, state) => const VehicleListPage(),
      ),
      GoRoute(
        path: '/vehicles/new',
        name: 'vehicle-new',
        builder: (context, state) => const VehiclesPage(),
      ),

      // Chat Routes
      GoRoute(
        path: '/chat',
        name: 'chat-list',
        builder: (context, state) => const ChatListPage(),
      ),
      GoRoute(
        path: '/chat/room/:id',
        name: 'chat-room',
        builder: (context, state) {
          final chatId = state.pathParameters['id'] ?? '';
          final chatRoom = state.extra as dynamic;
          return ChatRoomPage(chatId: chatId, chatRoom: chatRoom);
        },
      ),
      GoRoute(path: '/chat/enhanced', name: 'chat-enhanced', builder: (context, state) => const EnhancedChatPage()),

      // Reports Routes
      GoRoute(
        path: '/reports',
        name: 'reports',
        builder: (context, state) => const ReportsHomePage(),
      ),
      GoRoute(
        path: '/reports/:type',
        name: 'report-details',
        builder: (context, state) {
          final reportType = state.pathParameters['type'] ?? 'revenue';
          return ReportDetailsPage(reportType: reportType);
        },
      ),
      GoRoute(
        path: '/reports/enhanced',
        name: 'reports-enhanced',
        builder: (context, state) => const EnhancedReportsPage(),
      ),

      // Settings Routes
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),

      // Services Management Route
      GoRoute(
        path: '/services',
        name: 'services',
        builder: (context, state) => const ServicesManagementPage(),
      ),

      // Engineers Management Route
      GoRoute(
        path: '/engineers',
        name: 'engineers',
        builder: (context, state) => const EngineersManagementPage(),
      ),

      // Sales Dashboard Route
      GoRoute(
        path: '/sales',
        name: 'sales',
        builder: (context, state) => const SalesDashboardPage(),
      ),

      // Sales Home Page Route
      GoRoute(
        path: '/sales/home',
        name: 'sales-home',
        builder: (context, state) => const SalesHomePage(),
      ),

      // Quote Details Page Route
      GoRoute(
        path: '/sales/quote/details/:id',
        name: 'quote-details',
        builder: (context, state) {
          final inspectionId = state.pathParameters['id'] ?? '0';
          final inspection = state.extra as dynamic;
          return QuoteDetailsPage(inspectionId: inspectionId, inspection: inspection);
        },
      ),

      // Quote Preview Page Route
      GoRoute(
        path: '/sales/quote/preview/:id',
        name: 'quote-preview',
        builder: (context, state) {
          final quoteId = state.pathParameters['id'] ?? '0';
          final quote = state.extra as dynamic;
          return QuotePreviewPage(quoteId: quoteId, quote: quote);
        },
      ),

      // Quality Check Route
      GoRoute(
        path: '/quality-check',
        name: 'quality-check',
        builder: (context, state) {
          final workOrderNumber = state.uri.queryParameters['workOrderNumber'] ?? '#WO001';
          return QualityCheckPage(workOrderNumber: workOrderNumber);
        },
      ),

      // Advanced Work Order Route
      GoRoute(
        path: '/work-order-advanced',
        name: 'work-order-advanced',
        builder: (context, state) {
          final workOrderNumber = state.uri.queryParameters['workOrderNumber'] ?? '#WO001';
          return AdvancedWorkOrderPage(workOrderNumber: workOrderNumber);
        },
      ),



      // AI Assistant Route
      GoRoute(
        path: '/ai-assistant',
        name: 'ai-assistant',
        builder: (context, state) => const AiAssistantPage(),
      ),

      // AI Work Order Assistant Route
      GoRoute(
        path: '/ai-assistant/work-order/:id',
        name: 'ai-assistant-work-order',
        builder: (context, state) {
          final workOrderId = state.pathParameters['id'] ?? '0';
          return AiWorkOrderAssistantPage(workOrderId: workOrderId);
        },
      ),

      // Inventory Management Route
      GoRoute(
        path: '/inventory',
        name: 'inventory',
        builder: (context, state) => const InventoryManagementPage(),
      ),

      // Warranty Management Route
      GoRoute(
        path: '/warranty',
        name: 'warranty',
        builder: (context, state) => const WarrantyManagementPage(),
      ),

      // Notifications Center Route
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsCenterPage(),
      ),

      // Analytics Dashboard Route
      GoRoute(
        path: '/analytics',
        name: 'analytics',
        builder: (context, state) => const AnalyticsDashboardPage(),
      ),

      // Service History Route
      GoRoute(
        path: '/service-history',
        name: 'service-history',
        builder: (context, state) {
          final vehicleId = state.uri.queryParameters['vehicleId'];
          return ServiceHistoryPage(vehicleId: vehicleId ?? '');
        },
      ),

      // Profile Route
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfilePage(),
      ),

      // User Management Routes
      GoRoute(
        path: '/users',
        name: 'users',
        builder: (context, state) => const UsersListPage(),
      ),
      GoRoute(
        path: '/users/add',
        name: 'users-add',
        builder: (context, state) => const AddUserPage(),
      ),
      GoRoute(
        path: '/users/:id',
        name: 'user-details',
        builder: (context, state) {
          final userId = state.pathParameters['id'] ?? '0';
          final user = state.extra as dynamic;
          return UserDetailsPage(userId: userId, user: user);
        },
      ),
      GoRoute(
        path: '/users/:id/edit',
        name: 'user-edit',
        builder: (context, state) {
          final userId = state.pathParameters['id'] ?? '0';
          final user = state.extra as dynamic;
          return EditUserPage(userId: userId, user: user);
        },
      ),

      // Unauthorized Route
      GoRoute(
        path: '/unauthorized',
        name: 'unauthorized',
        builder: (context, state) => const UnauthorizedPage(),
      ),
    ],

    redirect: (context, state) {
      final userSession = MockAuthRepository.currentSession;
      final role = userSession?.role;

      // Redirect unauthorized access
      if (role != null && !AuthorizationHelper.canAccessPath(role, state.uri.path)) {
        return '/unauthorized';
      }

      return null;
    },

    // Error handling
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('خطأ')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('الصفحة غير موجودة', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              state.error.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('العودة للرئيسية'),
            ),
          ],
        ),
      ),
    ),
  );

  // Navigation helper methods
  static void goToLogin() {
    router.go('/login');
  }

  static void goToRegister() {
    router.go('/register');
  }

  static void goToDashboard() {
    router.go('/dashboard');
  }

  static void goToWorkOrders() {
    router.go('/work-orders');
  }

  static void goToCustomers() {
    router.go('/customers');
  }

  static void goToVehicles() {
    router.go('/vehicles');
  }

  static void goToChat() {
    router.go('/chat');
  }

  static void goToReports() {
    router.go('/reports');
  }

  static void goToSettings() {
    router.go('/settings');
  }

  static void goToInspections() {
    router.go('/inspections');
  }

  static void goToWorkOrderTasks() {
    router.go('/work-orders/tasks');
  }

  static void goToSupervisorDashboard() {
    router.go('/work-orders/supervisor');
  }

  static void goToDelivery() {
    router.go('/work-orders/delivery');
  }

  static void goToCreateQuote({
    required int inspectionId,
    required List<Map<String, dynamic>> inspectionServices,
    required Map<String, dynamic> customerInfo,
    required Map<String, dynamic> vehicleInfo,
  }) {
    router.go(
      '/quotes/create?inspectionId=$inspectionId',
      extra: {
        'inspectionServices': inspectionServices,
        'customerInfo': customerInfo,
        'vehicleInfo': vehicleInfo,
      },
    );
  }

  static void goToQuoteSignature({
    required int quoteId,
    required String quoteNumber,
    required double totalAmount,
    required List<Map<String, dynamic>> items,
  }) {
    router.go(
      '/quotes/sign?quoteId=$quoteId&quoteNumber=$quoteNumber&totalAmount=$totalAmount',
      extra: items,
    );
  }

  static void goToAiAssistant() {
    router.go('/ai-assistant');
  }

  static void goToAiAssistantWorkOrder({required String workOrderId}) {
    router.go('/ai-assistant/work-order/$workOrderId');
  }

  static void goToInventory() {
    router.go('/inventory');
  }

  static void goToWarranty() {
    router.go('/warranty');
  }

  static void goToNotifications() {
    router.go('/notifications');
  }

  static void goToAnalytics() {
    router.go('/analytics');
  }

  static void goToServiceHistory({required String vehicleId}) {
    router.go('/service-history?vehicleId=$vehicleId');
  }

  static void goToCreateInspection() {
    router.go('/inspections/new');
  }

  static void goBack() {
    if (router.canPop()) {
      router.pop();
    }
  }
}
