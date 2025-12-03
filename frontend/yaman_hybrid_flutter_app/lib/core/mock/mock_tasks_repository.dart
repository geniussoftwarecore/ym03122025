class MockTask {
  final int id;
  final int workOrderId;
  final int serviceId;
  final String serviceName;
  final int? engineerId;
  final String? engineerName;
  String status;
  final double price;
  final int estimatedTimeMinutes;
  final List<String> beforeImages;
  final List<String> afterImages;
  String notes;
  DateTime? startedAt;
  DateTime? completedAt;
  final DateTime createdAt;

  MockTask({
    required this.id,
    required this.workOrderId,
    required this.serviceId,
    required this.serviceName,
    this.engineerId,
    this.engineerName,
    this.status = 'pending',
    required this.price,
    required this.estimatedTimeMinutes,
    this.beforeImages = const [],
    this.afterImages = const [],
    this.notes = '',
    this.startedAt,
    this.completedAt,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'workOrderId': workOrderId,
    'serviceId': serviceId,
    'serviceName': serviceName,
    'engineerId': engineerId,
    'engineerName': engineerName,
    'status': status,
    'price': price,
    'estimatedTimeMinutes': estimatedTimeMinutes,
    'beforeImages': beforeImages,
    'afterImages': afterImages,
    'notes': notes,
    'startedAt': startedAt?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };
}

class MockTasksRepository {
  static int _nextTaskId = 1;
  static final List<MockTask> mockTasks = [];

  Future<List<MockTask>> getTasksForEngineer(int engineerId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockTasks
        .where((t) => t.engineerId == engineerId)
        .toList()
      ..sort((a, b) {
        const statusOrder = {'pending': 0, 'in_progress': 1, 'completed': 2};
        return (statusOrder[a.status] ?? 3)
            .compareTo(statusOrder[b.status] ?? 3);
      });
  }

  Future<List<MockTask>> getAllTasks() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockTasks;
  }

  Future<MockTask?> getTaskById(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return mockTasks.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<List<MockTask>> getTasksForWorkOrder(int workOrderId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockTasks.where((t) => t.workOrderId == workOrderId).toList();
  }

  Future<MockTask?> updateTaskStatus(int id, String newStatus) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final task = mockTasks.firstWhere((t) => t.id == id);
      task.status = newStatus;

      if (newStatus == 'in_progress' && task.startedAt == null) {
        task.startedAt = DateTime.now();
      } else if (newStatus == 'completed') {
        task.completedAt = DateTime.now();
      }

      return task;
    } catch (e) {
      return null;
    }
  }

  Future<MockTask?> uploadBeforeImage(int id, String imagePath) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final task = mockTasks.firstWhere((t) => t.id == id);
      task.beforeImages.add(imagePath);
      return task;
    } catch (e) {
      return null;
    }
  }

  Future<MockTask?> uploadAfterImage(int id, String imagePath) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final task = mockTasks.firstWhere((t) => t.id == id);
      task.afterImages.add(imagePath);
      return task;
    } catch (e) {
      return null;
    }
  }

  Future<MockTask?> saveNotes(int id, String note) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final task = mockTasks.firstWhere((t) => t.id == id);
      task.notes = note;
      return task;
    } catch (e) {
      return null;
    }
  }

  Future<void> createTasksFromWorkOrder(dynamic workOrder) async {
    await Future.delayed(const Duration(milliseconds: 300));
    for (final service in workOrder.services) {
      final task = MockTask(
        id: _nextTaskId++,
        workOrderId: workOrder.id,
        serviceId: service.id,
        serviceName: service.name,
        engineerId: service.engineerId,
        engineerName: service.engineerName,
        status: 'pending',
        price: service.price,
        estimatedTimeMinutes: service.estimatedTimeMinutes,
        beforeImages: [],
        afterImages: [],
        notes: '',
        createdAt: DateTime.now(),
      );
      mockTasks.add(task);
    }
  }

  Future<int> getCompletedTasksCount(int workOrderId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockTasks
        .where((t) => t.workOrderId == workOrderId && t.status == 'completed')
        .length;
  }

  Future<int> getTotalTasksCount(int workOrderId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockTasks.where((t) => t.workOrderId == workOrderId).length;
  }
}
