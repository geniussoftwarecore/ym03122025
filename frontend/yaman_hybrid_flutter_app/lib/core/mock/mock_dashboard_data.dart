class MockTask {
  final int id;
  final String title;
  final String status;
  final String priority;
  final String assignedEngineer;
  final DateTime dueDate;

  MockTask({
    required this.id,
    required this.title,
    required this.status,
    required this.priority,
    required this.assignedEngineer,
    required this.dueDate,
  });
}

class MockOrder {
  final int id;
  final String orderNumber;
  final String customerName;
  final String vehicleInfo;
  final String status;
  final DateTime createdDate;
  final double totalAmount;

  MockOrder({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.vehicleInfo,
    required this.status,
    required this.createdDate,
    required this.totalAmount,
  });
}

class MockInspection {
  final int id;
  final String inspectionNumber;
  final String customerName;
  final String vehicleInfo;
  final String status;
  final DateTime inspectionDate;

  MockInspection({
    required this.id,
    required this.inspectionNumber,
    required this.customerName,
    required this.vehicleInfo,
    required this.status,
    required this.inspectionDate,
  });
}

class MockNotification {
  final int id;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool isRead;

  MockNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.isRead,
  });
}

class MockEngineerPerformance {
  final String engineerName;
  final int tasksCompleted;
  final int tasksInProgress;
  final double performanceScore;

  MockEngineerPerformance({
    required this.engineerName,
    required this.tasksCompleted,
    required this.tasksInProgress,
    required this.performanceScore,
  });
}

class MockDashboardData {
  static final List<MockTask> mockTasks = [
    MockTask(
      id: 1,
      title: 'استبدال زيت المحرك',
      status: 'In Progress',
      priority: 'High',
      assignedEngineer: 'Eng. Ahmed',
      dueDate: DateTime.now().add(const Duration(days: 1)),
    ),
    MockTask(
      id: 2,
      title: 'فحص الفرامل',
      status: 'New',
      priority: 'High',
      assignedEngineer: 'Eng. Mohammed',
      dueDate: DateTime.now().add(const Duration(days: 2)),
    ),
    MockTask(
      id: 3,
      title: 'استبدال إطارات السيارة',
      status: 'Completed',
      priority: 'Medium',
      assignedEngineer: 'Eng. Sara',
      dueDate: DateTime.now().subtract(const Duration(days: 1)),
    ),
    MockTask(
      id: 4,
      title: 'إصلاح نظام التهوية',
      status: 'In Progress',
      priority: 'Medium',
      assignedEngineer: 'Eng. Ahmed',
      dueDate: DateTime.now().add(const Duration(days: 3)),
    ),
  ];

  static final List<MockOrder> mockOrders = [
    MockOrder(
      id: 1,
      orderNumber: '#WO001',
      customerName: 'أحمد محمد',
      vehicleInfo: 'Toyota Corolla 2020',
      status: 'In Progress',
      createdDate: DateTime.now().subtract(const Duration(days: 2)),
      totalAmount: 850.0,
    ),
    MockOrder(
      id: 2,
      orderNumber: '#WO002',
      customerName: 'فاطمة علي',
      vehicleInfo: 'Honda Civic 2021',
      status: 'Pending Quote',
      createdDate: DateTime.now().subtract(const Duration(days: 1)),
      totalAmount: 0.0,
    ),
    MockOrder(
      id: 3,
      orderNumber: '#WO003',
      customerName: 'محمود سالم',
      vehicleInfo: 'BMW 320i 2019',
      status: 'Ready',
      createdDate: DateTime.now().subtract(const Duration(days: 3)),
      totalAmount: 1200.0,
    ),
    MockOrder(
      id: 4,
      orderNumber: '#WO004',
      customerName: 'ليلى عبدالله',
      vehicleInfo: 'Hyundai Elantra 2020',
      status: 'Pending Inspection',
      createdDate: DateTime.now(),
      totalAmount: 650.0,
    ),
  ];

  static final List<MockInspection> mockInspections = [
    MockInspection(
      id: 1,
      inspectionNumber: '#INS001',
      customerName: 'أحمد محمد',
      vehicleInfo: 'Toyota Corolla 2020',
      status: 'Completed',
      inspectionDate: DateTime.now().subtract(const Duration(days: 2)),
    ),
    MockInspection(
      id: 2,
      inspectionNumber: '#INS002',
      customerName: 'سارة خالد',
      vehicleInfo: 'Mercedes-Benz C-Class 2022',
      status: 'In Progress',
      inspectionDate: DateTime.now(),
    ),
    MockInspection(
      id: 3,
      inspectionNumber: '#INS003',
      customerName: 'محمد سليم',
      vehicleInfo: 'Ford Focus 2021',
      status: 'Pending',
      inspectionDate: DateTime.now().add(const Duration(days: 1)),
    ),
  ];

  static final List<MockNotification> mockNotifications = [
    MockNotification(
      id: 1,
      title: 'مهمة جديدة',
      message: 'تم إسناد مهمة جديدة إليك: استبدال زيت المحرك',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
    ),
    MockNotification(
      id: 2,
      title: 'سيارة جاهزة',
      message: 'السيارة رقم #WO003 جاهزة للتسليم',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: true,
    ),
    MockNotification(
      id: 3,
      title: 'عرض سعر معلق',
      message: 'عرض السعر #QT002 ينتظر موافقة العميل',
      timestamp: DateTime.now().subtract(const Duration(hours: 12)),
      isRead: true,
    ),
    MockNotification(
      id: 4,
      title: 'مراجعة مطلوبة',
      message: 'المهمة #TASK001 تحتاج إلى مراجعة نهائية',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
  ];

  static final List<MockEngineerPerformance> mockEngineerPerformances = [
    MockEngineerPerformance(
      engineerName: 'Eng. Ahmed',
      tasksCompleted: 45,
      tasksInProgress: 3,
      performanceScore: 4.8,
    ),
    MockEngineerPerformance(
      engineerName: 'Eng. Mohammed',
      tasksCompleted: 38,
      tasksInProgress: 5,
      performanceScore: 4.5,
    ),
    MockEngineerPerformance(
      engineerName: 'Eng. Sara',
      tasksCompleted: 52,
      tasksInProgress: 2,
      performanceScore: 4.9,
    ),
    MockEngineerPerformance(
      engineerName: 'Eng. Omar',
      tasksCompleted: 31,
      tasksInProgress: 6,
      performanceScore: 4.2,
    ),
  ];

  static int getTaskCountByStatus(String status) {
    return mockTasks.where((task) => task.status == status).length;
  }

  static int getOrderCountByStatus(String status) {
    return mockOrders.where((order) => order.status == status).length;
  }

  static double getTotalRevenue() {
    return mockOrders.fold(0, (sum, order) => sum + order.totalAmount);
  }
}
