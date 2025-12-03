class MockCustomer {
  final int id;
  final String fullName;
  final String phone;
  final String email;
  final String idNumber;
  final DateTime createdAt;

  MockCustomer({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.email,
    required this.idNumber,
    required this.createdAt,
  });
}

class MockVehicle {
  final int id;
  final int customerId;
  final String brand;
  final String model;
  final String year;
  final String plateNumber;
  final String color;
  final String category;
  final int mileage;

  MockVehicle({
    required this.id,
    required this.customerId,
    required this.brand,
    required this.model,
    required this.year,
    required this.plateNumber,
    required this.color,
    required this.category,
    required this.mileage,
  });
}

class MockEngineer {
  final int id;
  final String fullName;
  final String specialty;
  final String phone;
  final bool isAvailable;

  MockEngineer({
    required this.id,
    required this.fullName,
    required this.specialty,
    required this.phone,
    required this.isAvailable,
  });
}

class MockService {
  final int id;
  final String name;
  final double estimatedPrice;
  final int estimatedTimeMinutes;
  final String category;

  MockService({
    required this.id,
    required this.name,
    required this.estimatedPrice,
    required this.estimatedTimeMinutes,
    required this.category,
  });
}

class VehicleInspectionData {
  final Map<String, bool> exterior;
  final Map<String, bool> interior;
  final Map<String, String> windshieldAndSeats;
  final Map<String, String> mechanical;
  final Map<String, String> tires;
  final List<String> inspectionPhotos;
  final bool inspectorApproved;

  VehicleInspectionData({
    required this.exterior,
    required this.interior,
    required this.windshieldAndSeats,
    required this.mechanical,
    required this.tires,
    required this.inspectionPhotos,
    required this.inspectorApproved,
  });

  Map<String, dynamic> toJson() => {
    'exterior': exterior,
    'interior': interior,
    'windshieldAndSeats': windshieldAndSeats,
    'mechanical': mechanical,
    'tires': tires,
    'inspectionPhotos': inspectionPhotos,
    'inspectorApproved': inspectorApproved,
  };

  factory VehicleInspectionData.empty() => VehicleInspectionData(
    exterior: {
      'scratches': false,
      'dents': false,
      'lightsWorking': false,
    },
    interior: {
      'dashboardOK': false,
      'acWorking': false,
    },
    windshieldAndSeats: {
      'windshieldCondition': 'Good',
      'seatsCondition': 'Good',
    },
    mechanical: {
      'engineOilLevel': 'Good',
      'coolantLevel': 'Good',
      'beltsCondition': 'Good',
      'batteryVoltageStatus': 'Good',
    },
    tires: {
      'frontLeftTire': 'Good',
      'frontRightTire': 'Good',
      'rearLeftTire': 'Good',
      'rearRightTire': 'Good',
      'spareTireCondition': 'Good',
    },
    inspectionPhotos: [],
    inspectorApproved: false,
  );
}

class MockInspection {
  final int id;
  final int customerId;
  final int vehicleId;
  final String notes;
  final List<String> attachments;
  final List<InspectionServiceItem> services;
  final DateTime createdAt;
  final String status;
  final VehicleInspectionData? vehicleInspection;

  MockInspection({
    required this.id,
    required this.customerId,
    required this.vehicleId,
    required this.notes,
    required this.attachments,
    required this.services,
    required this.createdAt,
    required this.status,
    this.vehicleInspection,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'customerId': customerId,
    'vehicleId': vehicleId,
    'notes': notes,
    'attachments': attachments,
    'services': services.map((s) => s.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'status': status,
    'vehicleInspection': vehicleInspection?.toJson(),
  };
}

class InspectionServiceItem {
  final int serviceId;
  final String serviceName;
  final double price;
  final int timeMinutes;
  final int? assignedEngineerId;
  final String? assignedEngineerName;

  InspectionServiceItem({
    required this.serviceId,
    required this.serviceName,
    required this.price,
    required this.timeMinutes,
    this.assignedEngineerId,
    this.assignedEngineerName,
  });

  Map<String, dynamic> toJson() => {
    'serviceId': serviceId,
    'serviceName': serviceName,
    'price': price,
    'timeMinutes': timeMinutes,
    'assignedEngineerId': assignedEngineerId,
    'assignedEngineerName': assignedEngineerName,
  };
}

class MockInspectionsRepository {
  static int _nextInspectionId = 1;
  static int _nextCustomerId = 6;
  static int _nextVehicleId = 6;

  static final List<MockCustomer> mockCustomers = [
    MockCustomer(
      id: 1,
      fullName: 'أحمد محمد علي',
      phone: '+966551234567',
      email: 'ahmed@example.com',
      idNumber: '1234567890',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    MockCustomer(
      id: 2,
      fullName: 'فاطمة سالم محمود',
      phone: '+966552234567',
      email: 'fatima@example.com',
      idNumber: '1234567891',
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
    MockCustomer(
      id: 3,
      fullName: 'عبدالله إبراهيم حسن',
      phone: '+966553234567',
      email: 'abdullah@example.com',
      idNumber: '1234567892',
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    MockCustomer(
      id: 4,
      fullName: 'نور أحمد ياسين',
      phone: '+966554234567',
      email: 'noor@example.com',
      idNumber: '1234567893',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
    MockCustomer(
      id: 5,
      fullName: 'محمود عمر محمود',
      phone: '+966555234567',
      email: 'mahmoud@example.com',
      idNumber: '1234567894',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];

  static final List<MockVehicle> mockVehicles = [
    MockVehicle(
      id: 1,
      customerId: 1,
      brand: 'Toyota',
      model: 'Camry',
      year: '2022',
      plateNumber: 'ج ب ج 1234',
      color: 'فضي',
      category: 'سيدان',
      mileage: 15000,
    ),
    MockVehicle(
      id: 2,
      customerId: 1,
      brand: 'Honda',
      model: 'CR-V',
      year: '2021',
      plateNumber: 'ج ب ج 5678',
      color: 'أسود',
      category: 'رياضي',
      mileage: 22000,
    ),
    MockVehicle(
      id: 3,
      customerId: 2,
      brand: 'BMW',
      model: 'X5',
      year: '2023',
      plateNumber: 'ج ب ج 9012',
      color: 'أحمر',
      category: 'سيارة دفع رباعي',
      mileage: 8000,
    ),
    MockVehicle(
      id: 4,
      customerId: 3,
      brand: 'Nissan',
      model: 'Altima',
      year: '2020',
      plateNumber: 'ج ب ج 3456',
      color: 'أبيض',
      category: 'سيدان',
      mileage: 35000,
    ),
    MockVehicle(
      id: 5,
      customerId: 4,
      brand: 'Ford',
      model: 'Mustang',
      year: '2019',
      plateNumber: 'ج ب ج 7890',
      color: 'أزرق',
      category: 'رياضي',
      mileage: 42000,
    ),
  ];

  static final List<MockEngineer> mockEngineers = [
    MockEngineer(
      id: 1,
      fullName: 'محمد عبدالله الشمري',
      specialty: 'كهرباء السيارات',
      phone: '+966561234567',
      isAvailable: true,
    ),
    MockEngineer(
      id: 2,
      fullName: 'سلطان محمد الدوسري',
      specialty: 'ميكانيكا محرك',
      phone: '+966562234567',
      isAvailable: true,
    ),
    MockEngineer(
      id: 3,
      fullName: 'خالد إبراهيم العتيبي',
      specialty: 'فحص شامل',
      phone: '+966563234567',
      isAvailable: false,
    ),
    MockEngineer(
      id: 4,
      fullName: 'علي محمود السبيعي',
      specialty: 'صيانة هيكل',
      phone: '+966564234567',
      isAvailable: true,
    ),
    MockEngineer(
      id: 5,
      fullName: 'يوسف أحمد القحطاني',
      specialty: 'فحص ديزل',
      phone: '+966565234567',
      isAvailable: true,
    ),
  ];

  static final List<MockService> mockServices = [
    MockService(
      id: 1,
      name: 'فحص كهرباء',
      estimatedPrice: 250.0,
      estimatedTimeMinutes: 30,
      category: 'كهرباء',
    ),
    MockService(
      id: 2,
      name: 'صيانة محرك',
      estimatedPrice: 500.0,
      estimatedTimeMinutes: 120,
      category: 'ميكانيكا',
    ),
    MockService(
      id: 3,
      name: 'تغيير الزيت',
      estimatedPrice: 150.0,
      estimatedTimeMinutes: 45,
      category: 'صيانة دورية',
    ),
    MockService(
      id: 4,
      name: 'فحص الفرامل',
      estimatedPrice: 300.0,
      estimatedTimeMinutes: 60,
      category: 'أمان',
    ),
    MockService(
      id: 5,
      name: 'تصليح هيكل',
      estimatedPrice: 800.0,
      estimatedTimeMinutes: 180,
      category: 'هيكل',
    ),
    MockService(
      id: 6,
      name: 'فحص شامل',
      estimatedPrice: 1200.0,
      estimatedTimeMinutes: 240,
      category: 'فحص عام',
    ),
  ];

  static final List<MockInspection> mockInspections = [];

  Future<List<MockCustomer>> getCustomers() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return mockCustomers;
  }

  Future<List<MockVehicle>> getCustomerVehicles(int customerId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockVehicles.where((v) => v.customerId == customerId).toList();
  }

  Future<List<MockEngineer>> getEngineers() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockEngineers;
  }

  Future<List<MockService>> getServices() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockServices;
  }

  Future<MockInspection> createInspection({
    required int customerId,
    required int vehicleId,
    required String notes,
    required List<String> attachments,
    required List<InspectionServiceItem> services,
    VehicleInspectionData? vehicleInspection,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    final inspection = MockInspection(
      id: _nextInspectionId++,
      customerId: customerId,
      vehicleId: vehicleId,
      notes: notes,
      attachments: attachments,
      services: services,
      createdAt: DateTime.now(),
      status: 'pending',
      vehicleInspection: vehicleInspection,
    );

    mockInspections.add(inspection);
    return inspection;
  }

  Future<List<MockInspection>> getInspections() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockInspections;
  }

  Future<MockCustomer> addCustomer({
    required String fullName,
    required String phone,
    required String email,
    required String idNumber,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    final customer = MockCustomer(
      id: _nextCustomerId++,
      fullName: fullName,
      phone: phone,
      email: email,
      idNumber: idNumber,
      createdAt: DateTime.now(),
    );

    mockCustomers.add(customer);
    return customer;
  }

  Future<MockVehicle> addVehicle({
    required int customerId,
    required String brand,
    required String model,
    required String year,
    required String plateNumber,
    required String color,
    required String category,
    int mileage = 0,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    final vehicle = MockVehicle(
      id: _nextVehicleId++,
      customerId: customerId,
      brand: brand,
      model: model,
      year: year,
      plateNumber: plateNumber,
      color: color,
      category: category,
      mileage: mileage,
    );

    mockVehicles.add(vehicle);
    return vehicle;
  }
}
