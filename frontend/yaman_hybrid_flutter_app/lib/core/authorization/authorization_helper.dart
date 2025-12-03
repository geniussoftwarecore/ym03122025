class AuthorizationHelper {
  static const String roleAdmin = 'Admin';
  static const String roleSales = 'Sales';
  static const String roleEngineer = 'Engineer';
  static const String roleSupervisor = 'Supervisor';
  static const String roleCustomer = 'Customer';

  static bool canAccessAdminDashboard(String? role) {
    return role == roleAdmin;
  }

  static bool canAccessReports(String? role) {
    return role == roleAdmin;
  }

  static bool canAccessSalesModule(String? role) {
    return role == roleAdmin || role == roleSales;
  }

  static bool canAccessEngineering(String? role) {
    return role == roleAdmin || role == roleEngineer;
  }

  static bool canAccessQualityCheck(String? role) {
    return role == roleAdmin || role == roleSupervisor;
  }

  static bool canCreateWorkOrder(String? role) {
    return role == roleAdmin || role == roleSales;
  }

  static bool canApproveWorkOrder(String? role) {
    return role == roleAdmin || role == roleSupervisor;
  }

  static bool canRejectWorkOrder(String? role) {
    return role == roleAdmin || role == roleSupervisor;
  }

  static bool canCompleteTask(String? role) {
    return role == roleAdmin || role == roleEngineer;
  }

  static bool canViewAllOrders(String? role) {
    return role == roleAdmin || role == roleSales || role == roleSupervisor;
  }

  static bool canViewOwnOrdersOnly(String? role) {
    return role == roleCustomer;
  }

  static bool canViewTasks(String? role) {
    return role == roleAdmin || role == roleEngineer || role == roleSupervisor;
  }

  static bool canAccessChat(String? role) {
    return role != null;
  }

  static bool canViewExternalChat(String? role) {
    return role == roleAdmin || role == roleSales || role == roleCustomer;
  }

  static bool canViewInternalChat(String? role) {
    return role == roleAdmin || role == roleSales || role == roleEngineer || role == roleSupervisor;
  }

  static bool canDeliverVehicle(String? role) {
    return role == roleAdmin || role == roleSales;
  }

  static bool canEditProfile(String? role) {
    return role == roleCustomer;
  }

  static bool canChangePassword(String? role) {
    return role != null;
  }

  static bool canAccessScreen(String? role, String screen) {
    switch (screen) {
      case 'admin-dashboard':
        return canAccessAdminDashboard(role);
      case 'reports':
        return canAccessReports(role);
      case 'sales':
        return canAccessSalesModule(role);
      case 'quotes':
        return canAccessSalesModule(role);
      case 'work-orders':
        return canViewAllOrders(role);
      case 'tasks':
        return canViewTasks(role);
      case 'quality-check':
        return canAccessQualityCheck(role);
      case 'delivery':
        return canDeliverVehicle(role);
      case 'chat':
        return canAccessChat(role);
      case 'profile':
        return role != null;
      case 'settings':
        return role == roleAdmin;
      default:
        return false;
    }
  }

  static List<String> getPermissionsForRole(String? role) {
    switch (role) {
      case roleAdmin:
        return [
          'رؤية جميع الشاشات',
          'إدارة المستخدمين',
          'الوصول إلى التقارير',
          'إعدادات النظام',
          'إدارة الصلاحيات',
          'رؤية جميع المحادثات',
          'الإشراف الكامل',
        ];
      case roleSales:
        return [
          'عرض الفحوصات',
          'إعداد عروض الأسعار',
          'إنشاء أوامر عمل',
          'تسليم السيارات',
          'عرض الفواتير',
          'محادثة العميل',
          'المحادثات الداخلية',
        ];
      case roleEngineer:
        return [
          'عرض المهام الخاصة به',
          'تحديث حالة المهام',
          'رفع الصور',
          'إضافة ملاحظات',
          'المحادثات الداخلية',
        ];
      case roleSupervisor:
        return [
          'فحص المهام المنجزة',
          'قبول/رفض الخدمات',
          'إعادة مهمة للمهندس',
          'اعتماد جاهزية التسليم',
          'المحادثات الداخلية',
        ];
      case roleCustomer:
        return [
          'عرض السيارات',
          'متابعة أوامر العمل',
          'التوقيع الإلكتروني',
          'محادثة المبيعات',
          'مراجعة الفواتير',
        ];
      default:
        return [];
    }
  }

  static bool canManageUsers(String? role) {
    return role == roleAdmin;
  }

  static bool canAccessPath(String? role, String path) {
    if (role == null) return false;

    // Admin can access everything
    if (role == roleAdmin) return true;

    // Only admin can manage users
    if (path.startsWith('/users')) return false;

    // Sales cannot access tasks
    if (role == roleSales && path.startsWith('/tasks')) return false;

    // Engineer cannot access sales/quotes
    if (role == roleEngineer && (path.startsWith('/sales') || path.startsWith('/quotes'))) {
      return false;
    }

    // Customer has restrictions
    if (role == roleCustomer) {
      final customerBlockedPaths = [
        '/tasks',
        '/sales',
        '/quotes',
        '/work-orders',
        '/admin',
        '/engineers',
        '/reports',
        '/quality-check',
        '/settings',
        '/users',
      ];
      return !customerBlockedPaths.any((blockedPath) => path.startsWith(blockedPath));
    }

    // Supervisor restrictions
    if (role == roleSupervisor && path.startsWith('/sales')) {
      return false;
    }

    return true;
  }
}
