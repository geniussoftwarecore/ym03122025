class MockQuoteService {
  final int serviceId;
  final String serviceName;
  double price;
  int timeMinutes;

  MockQuoteService({
    required this.serviceId,
    required this.serviceName,
    required this.price,
    required this.timeMinutes,
  });

  Map<String, dynamic> toJson() => {
    'serviceId': serviceId,
    'serviceName': serviceName,
    'price': price,
    'timeMinutes': timeMinutes,
  };

  factory MockQuoteService.fromJson(Map<String, dynamic> json) => MockQuoteService(
    serviceId: json['serviceId'] as int,
    serviceName: json['serviceName'] as String,
    price: json['price'] as double,
    timeMinutes: json['timeMinutes'] as int,
  );
}

class MockQuote {
  final int id;
  final int inspectionId;
  final int customerId;
  final int vehicleId;
  final List<MockQuoteService> services;
  double totalPrice;
  double discount;
  double vat;
  String status;
  final DateTime createdAt;
  DateTime? sentAt;
  DateTime? approvedAt;

  MockQuote({
    required this.id,
    required this.inspectionId,
    required this.customerId,
    required this.vehicleId,
    required this.services,
    required this.totalPrice,
    this.discount = 0.0,
    this.vat = 0.0,
    this.status = 'pending',
    required this.createdAt,
    this.sentAt,
    this.approvedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'inspectionId': inspectionId,
    'customerId': customerId,
    'vehicleId': vehicleId,
    'services': services.map((s) => s.toJson()).toList(),
    'totalPrice': totalPrice,
    'discount': discount,
    'vat': vat,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
    'sentAt': sentAt?.toIso8601String(),
    'approvedAt': approvedAt?.toIso8601String(),
  };

  factory MockQuote.fromJson(Map<String, dynamic> json) => MockQuote(
    id: json['id'] as int,
    inspectionId: json['inspectionId'] as int,
    customerId: json['customerId'] as int,
    vehicleId: json['vehicleId'] as int,
    services: (json['services'] as List<dynamic>)
        .map((s) => MockQuoteService.fromJson(s as Map<String, dynamic>))
        .toList(),
    totalPrice: json['totalPrice'] as double,
    discount: json['discount'] as double? ?? 0.0,
    vat: json['vat'] as double? ?? 0.0,
    status: json['status'] as String? ?? 'pending',
    createdAt: DateTime.parse(json['createdAt'] as String),
    sentAt: json['sentAt'] != null ? DateTime.parse(json['sentAt'] as String) : null,
    approvedAt: json['approvedAt'] != null ? DateTime.parse(json['approvedAt'] as String) : null,
  );
}

class MockQuotesRepository {
  static int _nextQuoteId = 1;
  static final List<MockQuote> mockQuotes = [];

  Future<MockQuote> addQuote({
    required int inspectionId,
    required int customerId,
    required int vehicleId,
    required List<MockQuoteService> services,
    double discount = 0.0,
    double vat = 0.0,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    double subtotal = services.fold(0.0, (sum, service) => sum + service.price);
    double total = (subtotal - discount) + vat;

    final quote = MockQuote(
      id: _nextQuoteId++,
      inspectionId: inspectionId,
      customerId: customerId,
      vehicleId: vehicleId,
      services: services,
      totalPrice: total,
      discount: discount,
      vat: vat,
      status: 'pending',
      createdAt: DateTime.now(),
    );

    mockQuotes.add(quote);
    return quote;
  }

  Future<MockQuote?> updateQuote(
    int id, {
    List<MockQuoteService>? services,
    double? discount,
    double? vat,
    String? status,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final index = mockQuotes.indexWhere((q) => q.id == id);
    if (index == -1) return null;

    final quote = mockQuotes[index];

    if (services != null) quote.services.clear();
    if (services != null) quote.services.addAll(services);
    if (discount != null) quote.discount = discount;
    if (vat != null) quote.vat = vat;
    if (status != null) quote.status = status;

    double subtotal = quote.services.fold(0.0, (sum, service) => sum + service.price);
    quote.totalPrice = (subtotal - quote.discount) + quote.vat;

    return quote;
  }

  Future<MockQuote?> getQuote(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockQuotes.firstWhere(
      (q) => q.id == id,
      orElse: () => throw Exception('Quote not found'),
    );
  }

  Future<List<MockQuote>> getQuotesByStatus(String status) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockQuotes.where((q) => q.status == status).toList();
  }

  Future<List<MockQuote>> getQuotesByInspectionId(int inspectionId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockQuotes.where((q) => q.inspectionId == inspectionId).toList();
  }

  Future<List<MockQuote>> getAllQuotes() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockQuotes;
  }

  Future<MockQuote?> linkQuoteToInspection(int inspectionId, int quoteId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final quote = mockQuotes.firstWhere(
      (q) => q.id == quoteId,
      orElse: () => throw Exception('Quote not found'),
    );

    if (quote.inspectionId != inspectionId) {
      throw Exception('Quote does not belong to this inspection');
    }

    return quote;
  }

  Future<MockQuote?> sendQuote(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final quote = mockQuotes.firstWhere(
      (q) => q.id == id,
      orElse: () => throw Exception('Quote not found'),
    );

    quote.status = 'sent';
    quote.sentAt = DateTime.now();

    return quote;
  }

  Future<MockQuote?> approveQuote(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final quote = mockQuotes.firstWhere(
      (q) => q.id == id,
      orElse: () => throw Exception('Quote not found'),
    );

    quote.status = 'approved';
    quote.approvedAt = DateTime.now();

    return quote;
  }

  Future<MockQuote?> rejectQuote(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final quote = mockQuotes.firstWhere(
      (q) => q.id == id,
      orElse: () => throw Exception('Quote not found'),
    );

    quote.status = 'rejected';

    return quote;
  }

  Future<void> deleteQuote(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));

    mockQuotes.removeWhere((q) => q.id == id);
  }
}
