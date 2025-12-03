import 'mock_work_orders_repository.dart';
import 'mock_tasks_repository.dart';

class RevenueReport {
  final double totalRevenue;
  final double todayRevenue;
  final double weekRevenue;
  final double monthRevenue;
  final List<RevenueByService> revenueByService;
  final List<RevenueByEngineer> revenueByEngineer;
  final DateTime startDate;
  final DateTime endDate;

  RevenueReport({
    required this.totalRevenue,
    required this.todayRevenue,
    required this.weekRevenue,
    required this.monthRevenue,
    required this.revenueByService,
    required this.revenueByEngineer,
    required this.startDate,
    required this.endDate,
  });
}

class RevenueByService {
  final String serviceName;
  final double totalRevenue;
  final int count;

  RevenueByService({
    required this.serviceName,
    required this.totalRevenue,
    required this.count,
  });
}

class RevenueByEngineer {
  final int engineerId;
  final String engineerName;
  final double totalRevenue;
  final int completedTasks;

  RevenueByEngineer({
    required this.engineerId,
    required this.engineerName,
    required this.totalRevenue,
    required this.completedTasks,
  });
}

class WorkOrdersReport {
  final int totalWorkOrders;
  final int completedOrders;
  final int inProgressOrders;
  final int pendingOrders;
  final double averageRepairTime;
  final double returnRate;
  final List<WorkOrderByStatus> ordersByStatus;
  final List<ServicePopularity> popularServices;
  final DateTime startDate;
  final DateTime endDate;

  WorkOrdersReport({
    required this.totalWorkOrders,
    required this.completedOrders,
    required this.inProgressOrders,
    required this.pendingOrders,
    required this.averageRepairTime,
    required this.returnRate,
    required this.ordersByStatus,
    required this.popularServices,
    required this.startDate,
    required this.endDate,
  });
}

class WorkOrderByStatus {
  final String status;
  final int count;

  WorkOrderByStatus({required this.status, required this.count});
}

class ServicePopularity {
  final String serviceName;
  final int count;
  final double totalRevenue;

  ServicePopularity({
    required this.serviceName,
    required this.count,
    required this.totalRevenue,
  });
}

class EngineerReport {
  final int totalEngineers;
  final double averageRating;
  final List<EngineerPerformance> engineersPerformance;
  final DateTime startDate;
  final DateTime endDate;

  EngineerReport({
    required this.totalEngineers,
    required this.averageRating,
    required this.engineersPerformance,
    required this.startDate,
    required this.endDate,
  });
}

class EngineerPerformance {
  final int engineerId;
  final String engineerName;
  final int totalTasks;
  final int completedTasks;
  final int delayedTasks;
  final double completionRate;
  final double rating;

  EngineerPerformance({
    required this.engineerId,
    required this.engineerName,
    required this.totalTasks,
    required this.completedTasks,
    required this.delayedTasks,
    required this.completionRate,
    required this.rating,
  });
}

class CustomerReport {
  final int totalCustomers;
  final int loyalCustomers;
  final double averageSpending;
  final List<CustomerSpending> topCustomers;
  final List<ReturningCustomer> returningCustomers;
  final DateTime startDate;
  final DateTime endDate;

  CustomerReport({
    required this.totalCustomers,
    required this.loyalCustomers,
    required this.averageSpending,
    required this.topCustomers,
    required this.returningCustomers,
    required this.startDate,
    required this.endDate,
  });
}

class CustomerSpending {
  final int customerId;
  final String customerName;
  final double totalSpent;
  final int visitCount;

  CustomerSpending({
    required this.customerId,
    required this.customerName,
    required this.totalSpent,
    required this.visitCount,
  });
}

class ReturningCustomer {
  final int customerId;
  final String customerName;
  final int vehicleCount;
  final int visitCount;
  final double loyaltyScore;

  ReturningCustomer({
    required this.customerId,
    required this.customerName,
    required this.vehicleCount,
    required this.visitCount,
    required this.loyaltyScore,
  });
}

class MockReportsRepository {
  final _workOrdersRepository = MockWorkOrdersRepository();
  final _tasksRepository = MockTasksRepository();

  Future<RevenueReport> getRevenueReport({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final start = startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();
    final today = DateTime.now();

    final allWorkOrders = await _workOrdersRepository.getAllWorkOrders();
    final deliveredOrders = allWorkOrders
        .where((wo) =>
            wo.status == 'delivered' &&
            wo.deliveredAt != null &&
            wo.deliveredAt!.isAfter(start) &&
            wo.deliveredAt!.isBefore(end))
        .toList();

    final todayStart = DateTime(today.year, today.month, today.day);
    final todayEnd = todayStart.add(const Duration(days: 1));
    final todayRevenue = deliveredOrders
        .where((wo) =>
            wo.deliveredAt!.isAfter(todayStart) &&
            wo.deliveredAt!.isBefore(todayEnd))
        .fold<double>(0, (sum, wo) {
          final subtotal = wo.totalPrice - wo.discount;
          final tax = subtotal * wo.taxRate;
          return sum + subtotal + tax;
        });

    final weekStart = today.subtract(Duration(days: today.weekday));
    final weekEnd = weekStart.add(const Duration(days: 7));
    final weekRevenue = deliveredOrders
        .where((wo) =>
            wo.deliveredAt!.isAfter(weekStart) &&
            wo.deliveredAt!.isBefore(weekEnd))
        .fold<double>(0, (sum, wo) {
          final subtotal = wo.totalPrice - wo.discount;
          final tax = subtotal * wo.taxRate;
          return sum + subtotal + tax;
        });

    final monthStart = DateTime(today.year, today.month, 1);
    final monthEnd = DateTime(today.year, today.month + 1, 1);
    final monthRevenue = deliveredOrders
        .where((wo) =>
            wo.deliveredAt!.isAfter(monthStart) &&
            wo.deliveredAt!.isBefore(monthEnd))
        .fold<double>(0, (sum, wo) {
          final subtotal = wo.totalPrice - wo.discount;
          final tax = subtotal * wo.taxRate;
          return sum + subtotal + tax;
        });

    final totalRevenue = deliveredOrders.fold<double>(0, (sum, wo) {
      final subtotal = wo.totalPrice - wo.discount;
      final tax = subtotal * wo.taxRate;
      return sum + subtotal + tax;
    });

    final serviceMap = <String, (double total, int count)>{};
    for (final wo in deliveredOrders) {
      for (final service in wo.services) {
        final key = service.name;
        final existing = serviceMap[key] ?? (0.0, 0);
        serviceMap[key] = (existing.$1 + service.price, existing.$2 + 1);
      }
    }

    final revenueByService = serviceMap.entries
        .map((e) => RevenueByService(
              serviceName: e.key,
              totalRevenue: e.value.$1,
              count: e.value.$2,
            ))
        .toList()
      ..sort((a, b) => b.totalRevenue.compareTo(a.totalRevenue));

    final engineerMap = <int, (String name, double revenue, int tasks)>{};
    for (final wo in deliveredOrders) {
      for (final service in wo.services) {
        if (service.engineerId != null && service.engineerName != null) {
          final key = service.engineerId!;
          final existing = engineerMap[key] ??
              (service.engineerName!, 0.0, 0);
          engineerMap[key] = (
            existing.$1,
            existing.$2 + service.price,
            existing.$3 + 1
          );
        }
      }
    }

    final revenueByEngineer = engineerMap.entries
        .map((e) => RevenueByEngineer(
              engineerId: e.key,
              engineerName: e.value.$1,
              totalRevenue: e.value.$2,
              completedTasks: e.value.$3,
            ))
        .toList()
      ..sort((a, b) => b.totalRevenue.compareTo(a.totalRevenue));

    return RevenueReport(
      totalRevenue: totalRevenue,
      todayRevenue: todayRevenue,
      weekRevenue: weekRevenue,
      monthRevenue: monthRevenue,
      revenueByService: revenueByService,
      revenueByEngineer: revenueByEngineer,
      startDate: start,
      endDate: end,
    );
  }

  Future<WorkOrdersReport> getWorkOrdersReport({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final start = startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();

    final allWorkOrders = await _workOrdersRepository.getAllWorkOrders();
    final filteredOrders = allWorkOrders
        .where((wo) =>
            wo.createdAt.isAfter(start) && wo.createdAt.isBefore(end))
        .toList();

    final completedOrders = filteredOrders
        .where((wo) => wo.status == 'delivered' || wo.status == 'completed')
        .length;
    final inProgressOrders =
        filteredOrders.where((wo) => wo.status == 'in_progress').length;
    final pendingOrders =
        filteredOrders.where((wo) => wo.status == 'pending').length;

    double totalRepairTime = 0;
    int completedTasksCount = 0;
    for (final wo in filteredOrders) {
      for (final service in wo.services) {
        if (service.completedAt != null) {
          totalRepairTime += service.completedAt!
              .difference(service.createdAt)
              .inMinutes;
          completedTasksCount++;
        }
      }
    }

    final averageRepairTime = completedTasksCount > 0
        ? totalRepairTime / completedTasksCount
        : 0.0;

    final returnedOrders = filteredOrders
        .where((wo) =>
            wo.services.any((s) => s.status == 'rejected') ||
            wo.status == 'rejected')
        .length;
    final returnRate = filteredOrders.isNotEmpty
        ? (returnedOrders / filteredOrders.length) * 100
        : 0.0;

    final ordersByStatus = [
      WorkOrderByStatus(status: 'Pending', count: pendingOrders),
      WorkOrderByStatus(status: 'In Progress', count: inProgressOrders),
      WorkOrderByStatus(status: 'Completed', count: completedOrders),
    ];

    final serviceMap = <String, (int count, double revenue)>{};
    for (final wo in filteredOrders) {
      for (final service in wo.services) {
        final key = service.name;
        final existing = serviceMap[key] ?? (0, 0.0);
        serviceMap[key] = (existing.$1 + 1, existing.$2 + service.price);
      }
    }

    final popularServices = serviceMap.entries
        .map((e) => ServicePopularity(
              serviceName: e.key,
              count: e.value.$1,
              totalRevenue: e.value.$2,
            ))
        .toList()
      ..sort((a, b) => b.count.compareTo(a.count));

    return WorkOrdersReport(
      totalWorkOrders: filteredOrders.length,
      completedOrders: completedOrders,
      inProgressOrders: inProgressOrders,
      pendingOrders: pendingOrders,
      averageRepairTime: averageRepairTime,
      returnRate: returnRate,
      ordersByStatus: ordersByStatus,
      popularServices: popularServices,
      startDate: start,
      endDate: end,
    );
  }

  Future<EngineerReport> getEngineerReport({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final start = startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();

    final allTasks = await _tasksRepository.getAllTasks();
    final filteredTasks = allTasks
        .where((t) =>
            t.createdAt.isAfter(start) && t.createdAt.isBefore(end))
        .toList();

    final engineerMap = <int, ({
      String name,
      int total,
      int completed,
      int delayed,
      List<int> taskIds
    })>{};

    for (final task in filteredTasks) {
      if (task.engineerId != null && task.engineerName != null) {
        final key = task.engineerId!;
        final isDelayed = task.completedAt == null &&
            DateTime.now()
                .difference(task.createdAt)
                .inMinutes > task.estimatedTimeMinutes;
        final existing = engineerMap[key] ??
            (
              name: task.engineerName!,
              total: 0,
              completed: 0,
              delayed: 0,
              taskIds: []
            );

        engineerMap[key] = (
          name: existing.name,
          total: existing.total + 1,
          completed:
              existing.completed + (task.status == 'completed' ? 1 : 0),
          delayed: existing.delayed + (isDelayed ? 1 : 0),
          taskIds: [...existing.taskIds, task.id]
        );
      }
    }

    final engineersPerformance = engineerMap.entries
        .map((e) {
          final completionRate = e.value.total > 0
              ? (e.value.completed / e.value.total) * 100
              : 0.0;
          final rating =
              (completionRate / 100) * 5; // Simple rating calculation

          return EngineerPerformance(
            engineerId: e.key,
            engineerName: e.value.name,
            totalTasks: e.value.total,
            completedTasks: e.value.completed,
            delayedTasks: e.value.delayed,
            completionRate: completionRate,
            rating: rating,
          );
        })
        .toList()
      ..sort((a, b) => b.completionRate.compareTo(a.completionRate));

    final averageRating = engineersPerformance.isNotEmpty
        ? engineersPerformance.fold<double>(
                0.0, (sum, e) => sum + e.rating) /
            engineersPerformance.length
        : 0.0;

    return EngineerReport(
      totalEngineers: engineerMap.length,
      averageRating: averageRating,
      engineersPerformance: engineersPerformance,
      startDate: start,
      endDate: end,
    );
  }

  Future<CustomerReport> getCustomerReport({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final start = startDate ?? DateTime.now().subtract(const Duration(days: 30));
    final end = endDate ?? DateTime.now();

    final allWorkOrders = await _workOrdersRepository.getAllWorkOrders();
    final filteredOrders = allWorkOrders
        .where((wo) =>
            wo.createdAt.isAfter(start) && wo.createdAt.isBefore(end))
        .toList();

    final customerMap = <int, ({
      String name,
      double totalSpent,
      int visitCount,
      Set<int> vehicleIds
    })>{};

    for (final wo in filteredOrders) {
      final key = wo.customerId;
      final subtotal = wo.totalPrice - wo.discount;
      final tax = subtotal * wo.taxRate;
      final total = subtotal + tax;

      final existing = customerMap[key] ??
          (
            name: 'Customer $key',
            totalSpent: 0.0,
            visitCount: 0,
            vehicleIds: <int>{}
          );

      customerMap[key] = (
        name: existing.name,
        totalSpent: existing.totalSpent + total,
        visitCount: existing.visitCount + 1,
        vehicleIds: {...existing.vehicleIds, wo.vehicleId}
      );
    }

    final topCustomers = customerMap.entries
        .map((e) => CustomerSpending(
              customerId: e.key,
              customerName: e.value.name,
              totalSpent: e.value.totalSpent,
              visitCount: e.value.visitCount,
            ))
        .toList()
      ..sort((a, b) => b.totalSpent.compareTo(a.totalSpent));

    final loyalCustomers = customerMap.entries
        .where((e) => e.value.visitCount >= 3)
        .length;

    final averageSpending = customerMap.isNotEmpty
        ? customerMap.values.fold<double>(0.0, (sum, e) => sum + e.totalSpent) /
            customerMap.length
        : 0.0;

    final returningCustomers = customerMap.entries
        .where((e) => e.value.visitCount > 1)
        .map((e) => ReturningCustomer(
              customerId: e.key,
              customerName: e.value.name,
              vehicleCount: e.value.vehicleIds.length,
              visitCount: e.value.visitCount,
              loyaltyScore: (e.value.visitCount * 20).toDouble(),
            ))
        .toList()
      ..sort((a, b) => b.visitCount.compareTo(a.visitCount));

    return CustomerReport(
      totalCustomers: customerMap.length,
      loyalCustomers: loyalCustomers,
      averageSpending: averageSpending,
      topCustomers: topCustomers,
      returningCustomers: returningCustomers,
      startDate: start,
      endDate: end,
    );
  }
}
