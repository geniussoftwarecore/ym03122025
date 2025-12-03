class WorkOrderService {
  final int id;
  final int serviceId;
  final String name;
  final double price;
  final int estimatedTimeMinutes;
  final int? engineerId;
  final String? engineerName;
  String status;
  final List<String> beforeImages;
  final List<String> afterImages;
  final DateTime createdAt;
  DateTime? completedAt;
  String? engineerNotes;
  String? rejectionReason;
  bool isApprovedBySupervisor;

  WorkOrderService({
    required this.id,
    required this.serviceId,
    required this.name,
    required this.price,
    required this.estimatedTimeMinutes,
    this.engineerId,
    this.engineerName,
    this.status = 'pending',
    required this.beforeImages,
    required this.afterImages,
    required this.createdAt,
    this.completedAt,
    this.engineerNotes,
    this.rejectionReason,
    this.isApprovedBySupervisor = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'serviceId': serviceId,
    'name': name,
    'price': price,
    'estimatedTimeMinutes': estimatedTimeMinutes,
    'engineerId': engineerId,
    'engineerName': engineerName,
    'status': status,
    'beforeImages': beforeImages,
    'afterImages': afterImages,
    'createdAt': createdAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'engineerNotes': engineerNotes,
    'rejectionReason': rejectionReason,
    'isApprovedBySupervisor': isApprovedBySupervisor,
  };
}

class MockWorkOrder {
  final int id;
  final String workOrderNumber;
  final int inspectionId;
  final int customerId;
  final int vehicleId;
  final List<WorkOrderService> services;
  final double totalPrice;
  String status;
  final DateTime createdAt;
  DateTime? startedAt;
  DateTime? completedAt;
  DateTime? supervisorReviewedAt;
  DateTime? deliveredAt;
  String? notes;
  String? supervisorNotes;
  String? signatureImage;
  double discount;
  double taxRate;

  MockWorkOrder({
    required this.id,
    required this.workOrderNumber,
    required this.inspectionId,
    required this.customerId,
    required this.vehicleId,
    required this.services,
    required this.totalPrice,
    this.status = 'pending',
    required this.createdAt,
    this.startedAt,
    this.completedAt,
    this.supervisorReviewedAt,
    this.deliveredAt,
    this.notes,
    this.supervisorNotes,
    this.signatureImage,
    this.discount = 0.0,
    this.taxRate = 0.15,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'workOrderNumber': workOrderNumber,
    'inspectionId': inspectionId,
    'customerId': customerId,
    'vehicleId': vehicleId,
    'services': services.map((s) => s.toJson()).toList(),
    'totalPrice': totalPrice,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
    'startedAt': startedAt?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'supervisorReviewedAt': supervisorReviewedAt?.toIso8601String(),
    'deliveredAt': deliveredAt?.toIso8601String(),
    'notes': notes,
    'supervisorNotes': supervisorNotes,
    'signatureImage': signatureImage,
    'discount': discount,
    'taxRate': taxRate,
  };
}

class MockWorkOrdersRepository {
  static int _nextWorkOrderId = 1;
  static final List<MockWorkOrder> mockWorkOrders = [];

  Future<MockWorkOrder> addWorkOrder({
    required int inspectionId,
    required int customerId,
    required int vehicleId,
    required List<WorkOrderService> services,
    required double totalPrice,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final workOrderNumber = '#WO${_nextWorkOrderId.toString().padLeft(4, '0')}';
    final workOrder = MockWorkOrder(
      id: _nextWorkOrderId++,
      workOrderNumber: workOrderNumber,
      inspectionId: inspectionId,
      customerId: customerId,
      vehicleId: vehicleId,
      services: services,
      totalPrice: totalPrice,
      status: 'pending',
      createdAt: DateTime.now(),
    );

    mockWorkOrders.add(workOrder);
    return workOrder;
  }

  Future<List<MockWorkOrder>> getAllWorkOrders() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockWorkOrders;
  }

  Future<MockWorkOrder?> getWorkOrderById(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return mockWorkOrders.firstWhere((w) => w.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<List<MockWorkOrder>> getWorkOrdersByStatus(String status) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockWorkOrders.where((w) => w.status == status).toList();
  }

  Future<List<MockWorkOrder>> getOrdersForSupervisor() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockWorkOrders.where((w) => w.status == 'waiting_supervisor').toList();
  }

  Future<MockWorkOrder?> updateWorkOrderStatus(int id, String newStatus) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final index = mockWorkOrders.indexWhere((w) => w.id == id);
      if (index == -1) return null;

      final workOrder = mockWorkOrders[index];
      workOrder.status = newStatus;

      if (newStatus == 'in_progress') {
        workOrder.startedAt = DateTime.now();
      } else if (newStatus == 'completed') {
        workOrder.completedAt = DateTime.now();
      } else if (newStatus == 'waiting_supervisor') {
        workOrder.completedAt = DateTime.now();
      } else if (newStatus == 'delivered') {
        workOrder.deliveredAt = DateTime.now();
      }

      return workOrder;
    } catch (e) {
      return null;
    }
  }

  Future<WorkOrderService?> updateServiceStatus(
    int workOrderId,
    int serviceId,
    String newStatus,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final workOrder = mockWorkOrders.firstWhere((w) => w.id == workOrderId);
      final service = workOrder.services.firstWhere((s) => s.id == serviceId);
      service.status = newStatus;

      if (newStatus == 'completed') {
        service.completedAt = DateTime.now();
      }

      return service;
    } catch (e) {
      return null;
    }
  }

  Future<WorkOrderService?> addBeforeImage(
    int workOrderId,
    int serviceId,
    String imagePath,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final workOrder = mockWorkOrders.firstWhere((w) => w.id == workOrderId);
      final service = workOrder.services.firstWhere((s) => s.id == serviceId);
      service.beforeImages.add(imagePath);
      return service;
    } catch (e) {
      return null;
    }
  }

  Future<WorkOrderService?> addAfterImage(
    int workOrderId,
    int serviceId,
    String imagePath,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final workOrder = mockWorkOrders.firstWhere((w) => w.id == workOrderId);
      final service = workOrder.services.firstWhere((s) => s.id == serviceId);
      service.afterImages.add(imagePath);
      return service;
    } catch (e) {
      return null;
    }
  }

  Future<MockWorkOrder?> updateWorkOrderNotes(int id, String notes) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final workOrder = mockWorkOrders.firstWhere((w) => w.id == id);
      workOrder.notes = notes;
      return workOrder;
    } catch (e) {
      return null;
    }
  }

  Future<MockWorkOrder?> approveBysupervisor(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final workOrder = mockWorkOrders.firstWhere((w) => w.id == id);
      workOrder.status = 'ready_for_delivery';
      workOrder.supervisorReviewedAt = DateTime.now();
      return workOrder;
    } catch (e) {
      return null;
    }
  }

  Future<MockWorkOrder?> rejectBysupervisor(int id, String reason) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final workOrder = mockWorkOrders.firstWhere((w) => w.id == id);
      workOrder.status = 'in_progress';
      workOrder.notes = 'رفض من المشرف: $reason';
      return workOrder;
    } catch (e) {
      return null;
    }
  }

  Future<List<MockWorkOrder>> searchWorkOrders(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final lowerQuery = query.toLowerCase();
    return mockWorkOrders
        .where(
          (w) =>
              w.workOrderNumber.toLowerCase().contains(lowerQuery) ||
              w.id.toString().contains(lowerQuery),
        )
        .toList();
  }

  Future<MockWorkOrder?> deliverWorkOrder(int id, String signatureImage) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final workOrder = mockWorkOrders.firstWhere((w) => w.id == id);
      workOrder.status = 'delivered';
      workOrder.signatureImage = signatureImage;
      workOrder.deliveredAt = DateTime.now();
      return workOrder;
    } catch (e) {
      return null;
    }
  }

  Future<MockWorkOrder?> createWorkOrderFromQuote(int quoteId, dynamic quote) async {
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      final workOrderServices = quote.services.map<WorkOrderService>((service) {
        return WorkOrderService(
          id: _nextWorkOrderId,
          serviceId: service.serviceId,
          name: service.serviceName,
          price: service.price,
          estimatedTimeMinutes: service.timeMinutes,
          engineerName: null,
          status: 'pending',
          beforeImages: [],
          afterImages: [],
          createdAt: DateTime.now(),
        );
      }).toList();

      final workOrderNumber = '#WO${_nextWorkOrderId.toString().padLeft(4, '0')}';
      final workOrder = MockWorkOrder(
        id: _nextWorkOrderId++,
        workOrderNumber: workOrderNumber,
        inspectionId: quote.inspectionId,
        customerId: quote.customerId,
        vehicleId: quote.vehicleId,
        services: workOrderServices,
        totalPrice: quote.totalPrice,
        status: 'pending',
        createdAt: DateTime.now(),
        discount: quote.discount,
        taxRate: 0.15,
      );

      mockWorkOrders.add(workOrder);
      return workOrder;
    } catch (e) {
      return null;
    }
  }

  Future<WorkOrderService?> approveService(int workOrderId, int serviceId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final workOrder = mockWorkOrders.firstWhere((w) => w.id == workOrderId);
      final service = workOrder.services.firstWhere((s) => s.id == serviceId);
      service.isApprovedBySupervisor = true;
      return service;
    } catch (e) {
      return null;
    }
  }

  Future<WorkOrderService?> rejectService(int workOrderId, int serviceId, String reason) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final workOrder = mockWorkOrders.firstWhere((w) => w.id == workOrderId);
      final service = workOrder.services.firstWhere((s) => s.id == serviceId);
      service.status = 'in_progress';
      service.rejectionReason = reason;
      service.isApprovedBySupervisor = false;
      return service;
    } catch (e) {
      return null;
    }
  }

  Future<MockWorkOrder?> saveSupervisorNotes(int id, String notes) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final workOrder = mockWorkOrders.firstWhere((w) => w.id == id);
      workOrder.supervisorNotes = notes;
      return workOrder;
    } catch (e) {
      return null;
    }
  }
}
