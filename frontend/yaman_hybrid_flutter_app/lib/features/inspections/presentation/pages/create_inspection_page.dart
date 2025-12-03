import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:yaman_hybrid_flutter_app/core/mock/mock_inspections_repository.dart';
import 'package:yaman_hybrid_flutter_app/core/providers/locale_provider.dart';
import 'package:yaman_hybrid_flutter_app/shared/widgets/custom_text_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateInspectionPage extends ConsumerStatefulWidget {
  const CreateInspectionPage({super.key});

  @override
  ConsumerState<CreateInspectionPage> createState() =>
      _CreateInspectionPageState();
}

class _CreateInspectionPageState extends ConsumerState<CreateInspectionPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final _repository = MockInspectionsRepository();

  MockCustomer? _selectedCustomer;
  MockVehicle? _selectedVehicle;
  final List<InspectionServiceItem> _selectedServices = [];
  final List<String> _attachments = [];

  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _customerEmailController = TextEditingController();
  final _customerIdController = TextEditingController();

  final _vehicleBrandController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _vehicleYearController = TextEditingController();
  final _vehiclePlateController = TextEditingController();
  final _vehicleColorController = TextEditingController();
  final _vehicleMileageController = TextEditingController();

  final _notesController = TextEditingController();

  String? _selectedServiceId;
  double? _selectedServicePrice;
  int? _selectedServiceTime;
  MockEngineer? _selectedEngineer;

  List<MockCustomer> _customers = [];
  List<MockVehicle> _vehicleOptions = [];
  List<MockEngineer> _engineers = [];
  List<MockService> _services = [];

  bool _isLoadingData = true;

  final Map<String, bool> _exteriorChecks = {
    'scratches': false,
    'dents': false,
    'lightsWorking': false,
  };

  final Map<String, bool> _interiorChecks = {
    'dashboardOK': false,
    'acWorking': false,
  };

  final Map<String, String> _windshieldAndSeatsChecks = {
    'windshieldCondition': 'جيد',
    'seatsCondition': 'جيد',
  };

  final Map<String, String> _mechanicalChecks = {
    'engineOilLevel': 'جيد',
    'coolantLevel': 'جيد',
    'beltsCondition': 'جيد',
    'batteryVoltageStatus': 'جيد',
  };

  final Map<String, String> _tiresChecks = {
    'frontLeftTire': 'جيد',
    'frontRightTire': 'جيد',
    'rearLeftTire': 'جيد',
    'rearRightTire': 'جيد',
    'spareTireCondition': 'جيد',
  };

  final List<String> _inspectionPhotos = [];
  bool _inspectorApproved = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final customers = await _repository.getCustomers();
    final engineers = await _repository.getEngineers();
    final services = await _repository.getServices();

    if (mounted) {
      setState(() {
        _customers = customers;
        _engineers = engineers;
        _services = services;
        _isLoadingData = false;
      });
    }
  }

  Future<void> _loadCustomerVehicles() async {
    if (_selectedCustomer == null) return;
    final vehicles = await _repository.getCustomerVehicles(_selectedCustomer!.id);
    if (mounted) {
      setState(() {
        _vehicleOptions = vehicles;
        _selectedVehicle = null;
      });
    }
  }

  void _addService() {
    if (_selectedServiceId == null || _selectedEngineer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء اختيار الخدمة والمهندس'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final service = _services.firstWhere(
      (s) => s.id.toString() == _selectedServiceId,
    );

    final item = InspectionServiceItem(
      serviceId: service.id,
      serviceName: service.name,
      price: _selectedServicePrice ?? service.estimatedPrice,
      timeMinutes: _selectedServiceTime ?? service.estimatedTimeMinutes,
      assignedEngineerId: _selectedEngineer?.id,
      assignedEngineerName: _selectedEngineer?.fullName,
    );

    setState(() {
      _selectedServices.add(item);
      _selectedServiceId = null;
      _selectedEngineer = null;
      _selectedServicePrice = null;
      _selectedServiceTime = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تمت إضافة الخدمة بنجاح'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _removeService(int index) {
    setState(() {
      _selectedServices.removeAt(index);
    });
  }

  Future<void> _submitInspection() async {
    if (_selectedCustomer == null) {
      _showErrorSnackBar('الرجاء اختيار عميل');
      return;
    }
    if (_selectedVehicle == null) {
      _showErrorSnackBar('الرجاء اختيار سيارة');
      return;
    }
    if (_selectedServices.isEmpty) {
      _showErrorSnackBar('الرجاء إضافة خدمة واحدة على الأقل');
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      final vehicleInspection = VehicleInspectionData(
        exterior: _exteriorChecks,
        interior: _interiorChecks,
        windshieldAndSeats: _windshieldAndSeatsChecks,
        mechanical: _mechanicalChecks,
        tires: _tiresChecks,
        inspectionPhotos: _inspectionPhotos,
        inspectorApproved: _inspectorApproved,
      );

      await _repository.createInspection(
        customerId: _selectedCustomer!.id,
        vehicleId: _selectedVehicle!.id,
        notes: _notesController.text,
        attachments: _attachments,
        services: _selectedServices,
        vehicleInspection: vehicleInspection,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إرسال الفحص للمبيعات بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) context.go('/inspections');
        });
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        _showErrorSnackBar('فشل إرسال الفحص: $e');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _customerEmailController.dispose();
    _customerIdController.dispose();
    _vehicleBrandController.dispose();
    _vehicleModelController.dispose();
    _vehicleYearController.dispose();
    _vehiclePlateController.dispose();
    _vehicleColorController.dispose();
    _vehicleMileageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    if (_isLoadingData) {
      return Scaffold(
        appBar: AppBar(title: const Text('إنشاء فحص جديد')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إنشاء فحص جديد'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(icon: Icon(Icons.person), text: 'العميل'),
              Tab(icon: Icon(Icons.directions_car), text: 'السيارة'),
              Tab(icon: Icon(Icons.checklist), text: 'فحص المركبة'),
              Tab(icon: Icon(Icons.description), text: 'الملاحظات'),
              Tab(icon: Icon(Icons.build), text: 'الخدمات'),
              Tab(icon: Icon(Icons.send), text: 'الإرسال'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildCustomerTab(),
            _buildVehicleTab(),
            _buildVehicleInspectionTab(),
            _buildNotesTab(),
            _buildServicesTab(),
            _buildSubmitTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'اختر عميل موجود',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<MockCustomer>(
            initialValue: _selectedCustomer,
            items: _customers.map((customer) {
              return DropdownMenuItem(
                value: customer,
                child: Text(customer.fullName),
              );
            }).toList(),
            onChanged: (customer) {
              setState(() {
                _selectedCustomer = customer;
              });
              _loadCustomerVehicles();
            },
            decoration: InputDecoration(
              labelText: 'اسم العميل',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'أو إضافة عميل جديد',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _customerNameController,
            labelText: 'الاسم الكامل',
            prefixIcon: Icons.person,
            validator: (value) =>
            value?.isEmpty ?? true ? 'الاسم مطلوب' : null,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _customerPhoneController,
            labelText: 'رقم الهاتف',
            prefixIcon: Icons.phone,
            validator: (value) =>
            value?.isEmpty ?? true ? 'الهاتف مطلوب' : null,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _customerEmailController,
            labelText: 'البريد الإلكتروني',
            prefixIcon: Icons.email,
            validator: (value) =>
            value?.isEmpty ?? true ? 'البريد مطلوب' : null,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _customerIdController,
            labelText: 'رقم الهوية',
            prefixIcon: Icons.badge,
            validator: (value) =>
            value?.isEmpty ?? true ? 'رقم الهوية مطلوب' : null,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                final newCustomer = await _repository.addCustomer(
                  fullName: _customerNameController.text,
                  phone: _customerPhoneController.text,
                  email: _customerEmailController.text,
                  idNumber: _customerIdController.text,
                );

                if (mounted) {
                  setState(() {
                    _customers.add(newCustomer);
                    _selectedCustomer = newCustomer;
                    _customerNameController.clear();
                    _customerPhoneController.clear();
                    _customerEmailController.clear();
                    _customerIdController.clear();
                  });
                  _loadCustomerVehicles();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تمت إضافة العميل بنجاح'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('إضافة عميل جديد'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_vehicleOptions.isNotEmpty) ...[
            Text(
              'اختر سيارة من قائمة العميل',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<MockVehicle>(
              initialValue: _selectedVehicle,
              items: _vehicleOptions.map((vehicle) {
                return DropdownMenuItem(
                  value: vehicle,
                  child: Text('${vehicle.brand} ${vehicle.model} - ${vehicle.plateNumber}'),
                );
              }).toList(),
              onChanged: (vehicle) {
                setState(() {
                  _selectedVehicle = vehicle;
                });
              },
              decoration: InputDecoration(
                labelText: 'السيارة',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.directions_car),
              ),
            ),
            const SizedBox(height: 24),
          ],
          Text(
            'أو إضافة سيارة جديدة',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: _vehicleBrandController,
            labelText: 'الماركة',
            prefixIcon: Icons.badge,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _vehicleModelController,
            labelText: 'الموديل',
            prefixIcon: Icons.directions_car,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _vehicleYearController,
            labelText: 'سنة الصنع',
            prefixIcon: Icons.calendar_today,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _vehiclePlateController,
            labelText: 'رقم اللوحة',
            prefixIcon: Icons.numbers,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _vehicleColorController,
            labelText: 'اللون',
            prefixIcon: Icons.palette,
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _vehicleMileageController,
            labelText: 'عدد الكيلومترات',
            prefixIcon: Icons.speed,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _selectedCustomer == null
                  ? null
                  : () async {
                final newVehicle = await _repository.addVehicle(
                  customerId: _selectedCustomer!.id,
                  brand: _vehicleBrandController.text,
                  model: _vehicleModelController.text,
                  year: _vehicleYearController.text,
                  plateNumber: _vehiclePlateController.text,
                  color: _vehicleColorController.text,
                  category: 'سيارة',
                  mileage: int.tryParse(_vehicleMileageController.text) ?? 0,
                );

                if (mounted) {
                  setState(() {
                    _vehicleOptions.add(newVehicle);
                    _selectedVehicle = newVehicle;
                    _vehicleBrandController.clear();
                    _vehicleModelController.clear();
                    _vehicleYearController.clear();
                    _vehiclePlateController.clear();
                    _vehicleColorController.clear();
                    _vehicleMileageController.clear();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تمت إضافة السيارة بنجاح'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('إضافة سيارة جديدة'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleInspectionTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInspectionSection(
            'فحص خارجي',
            Icons.visibility,
            [
              _buildCheckboxItem('الخدوش', 'scratches', _exteriorChecks),
              _buildCheckboxItem('الصدمات', 'dents', _exteriorChecks),
              _buildCheckboxItem('الأضواء تعمل', 'lightsWorking', _exteriorChecks),
              _buildConditionDropdown('حالة الزجاج الأمامي', 'windshieldCondition', _windshieldAndSeatsChecks),
            ],
          ),
          const SizedBox(height: 24),
          _buildInspectionSection(
            'فحص داخلي',
            Icons.dashboard,
            [
              _buildCheckboxItem('لوحة التحكم سليمة', 'dashboardOK', _interiorChecks),
              _buildCheckboxItem('المكيف يعمل', 'acWorking', _interiorChecks),
              _buildConditionDropdown('حالة المقاعد', 'seatsCondition', _windshieldAndSeatsChecks),
            ],
          ),
          const SizedBox(height: 24),
          _buildInspectionSection(
            'فحص ميكانيكي أساسي',
            Icons.engineering,
            [
              _buildMechanicalDropdown('مستوى زيت المحرك', 'engineOilLevel'),
              _buildMechanicalDropdown('مستوى المياه', 'coolantLevel'),
              _buildMechanicalDropdown('حالة السيور والبكرات', 'beltsCondition'),
              _buildMechanicalDropdown('حالة البطارية', 'batteryVoltageStatus'),
            ],
          ),
          const SizedBox(height: 24),
          _buildInspectionSection(
            'فحص الإطارات',
            Icons.toys,
            [
              _buildTireDropdown('الإطار الأمامي الأيسر', 'frontLeftTire'),
              _buildTireDropdown('الإطار الأمامي الأيمن', 'frontRightTire'),
              _buildTireDropdown('الإطار الخلفي الأيسر', 'rearLeftTire'),
              _buildTireDropdown('الإطار الخلفي الأيمن', 'rearRightTire'),
              _buildTireDropdown('الإطار الاحتياطي', 'spareTireCondition'),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'صور الفحص (${_inspectionPhotos.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          if (_inspectionPhotos.isNotEmpty)
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _inspectionPhotos.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Stack(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.image,
                            color: Colors.grey[600],
                            size: 40,
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _inspectionPhotos.removeAt(index);
                              });
                            },
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _inspectionPhotos.add('صورة_${DateTime.now().millisecondsSinceEpoch}.jpg');
                  });
                },
                icon: const Icon(Icons.add_a_photo),
                label: const Text('إضافة صورة قبل'),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _inspectionPhotos.add('صورة_${DateTime.now().millisecondsSinceEpoch}.jpg');
                  });
                },
                icon: const Icon(Icons.add_a_photo),
                label: const Text('إضافة صورة بعد'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          CheckboxListTile(
            value: _inspectorApproved,
            onChanged: (value) {
              setState(() {
                _inspectorApproved = value ?? false;
              });
            },
            title: const Text('تم فحص المركبة بشكل كامل وتم تسجيل الملاحظات'),
            subtitle: const Text('أؤكد أن جميع الفحوصات قد تمت بنجاح'),
          ),
        ],
      ),
    );
  }

  Widget _buildInspectionSection(String title, IconData icon, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckboxItem(String label, String key, Map<String, bool> map) {
    return CheckboxListTile(
      value: map[key] ?? false,
      onChanged: (value) {
        setState(() {
          map[key] = value ?? false;
        });
      },
      title: Text(label),
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildConditionDropdown(String label, String key, Map<String, String> map) {
    final conditions = ['جيد', 'متوسط', 'ضعيف', 'يحتاج استبدال'];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        initialValue: map[key] ?? 'جيد',
        items: conditions.map((condition) {
          return DropdownMenuItem(
            value: condition,
            child: Text(condition),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            if (value != null) map[key] = value;
          });
        },
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
    );
  }

  Widget _buildMechanicalDropdown(String label, String key) {
    final conditions = ['جيد', 'متوسط', 'ضعيف', 'يحتاج استبدال'];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        initialValue: _mechanicalChecks[key] ?? 'جيد',
        items: conditions.map((condition) {
          return DropdownMenuItem(
            value: condition,
            child: Text(condition),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            if (value != null) _mechanicalChecks[key] = value;
          });
        },
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
    );
  }

  Widget _buildTireDropdown(String label, String key) {
    final conditions = ['جيد', 'متوسط', 'ضعيف', 'يحتاج استبدال'];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        initialValue: _tiresChecks[key] ?? 'جيد',
        items: conditions.map((condition) {
          return DropdownMenuItem(
            value: condition,
            child: Text(condition),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            if (value != null) _tiresChecks[key] = value;
          });
        },
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
    );
  }

  Widget _buildNotesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ملاحظات الفحص',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            maxLines: 8,
            decoration: InputDecoration(
              labelText: 'أدخل ملاحظاتك حول الفحص',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Icons.description),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'المرفقات (${_attachments.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          if (_attachments.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _attachments.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.attach_file),
                  title: Text(_attachments[index]),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        _attachments.removeAt(index);
                      });
                    },
                  ),
                );
              },
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _attachments.add('صورة_${DateTime.now().millisecondsSinceEpoch}.jpg');
                  });
                },
                icon: const Icon(Icons.image),
                label: const Text('إضافة صورة'),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _attachments.add('فيديو_${DateTime.now().millisecondsSinceEpoch}.mp4');
                  });
                },
                icon: const Icon(Icons.videocam),
                label: const Text('إضافة فيديو'),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _attachments.add('تقرير_${DateTime.now().millisecondsSinceEpoch}.pdf');
                  });
                },
                icon: const Icon(Icons.description),
                label: const Text('إضافة PDF'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServicesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'إضافة خدمات',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _selectedServiceId,
            items: _services.map((service) {
              return DropdownMenuItem(
                value: service.id.toString(),
                child: Text('${service.name} - ${service.estimatedPrice.toStringAsFixed(2)} ريال'),
              );
            }).toList(),
            onChanged: (serviceId) {
              setState(() {
                _selectedServiceId = serviceId;
                if (serviceId != null) {
                  final service = _services.firstWhere(
                    (s) => s.id.toString() == serviceId,
                  );
                  _selectedServicePrice = service.estimatedPrice;
                  _selectedServiceTime = service.estimatedTimeMinutes;
                }
              });
            },
            decoration: InputDecoration(
              labelText: 'اختر خدمة',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Icons.build),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<MockEngineer>(
            initialValue: _selectedEngineer,
            items: _engineers.map((engineer) {
              return DropdownMenuItem(
                value: engineer,
                child: Text('${engineer.fullName} (${engineer.specialty})'),
              );
            }).toList(),
            onChanged: (engineer) {
              setState(() {
                _selectedEngineer = engineer;
              });
            },
            decoration: InputDecoration(
              labelText: 'اختر المهندس',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _addService,
              icon: const Icon(Icons.add),
              label: const Text('إضافة الخدمة'),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'الخدمات المضافة (${_selectedServices.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _selectedServices.length,
            itemBuilder: (context, index) {
              final service = _selectedServices[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.build, color: Colors.blue),
                  title: Text(service.serviceName),
                  subtitle: Text(
                    '${service.price.toStringAsFixed(2)} ريال • ${service.timeMinutes} دقيقة\n${service.assignedEngineerName}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _removeService(index),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitTab() {
    final totalPrice = _selectedServices.fold<double>(
      0,
      (sum, service) => sum + service.price,
    );
    final totalTime = _selectedServices.fold<int>(
      0,
      (sum, service) => sum + service.timeMinutes,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ملخص الفحص',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryRow(
                    'العميل',
                    _selectedCustomer?.fullName ?? 'لم يتم الاختيار',
                  ),
                  const Divider(),
                  _buildSummaryRow(
                    'السيارة',
                    _selectedVehicle != null
                        ? '${_selectedVehicle!.brand} ${_selectedVehicle!.model}'
                        : 'لم يتم الاختيار',
                  ),
                  const Divider(),
                  _buildSummaryRow(
                    'عدد الخدمات',
                    _selectedServices.length.toString(),
                  ),
                  const Divider(),
                  _buildSummaryRow(
                    'إجمالي السعر',
                    '${totalPrice.toStringAsFixed(2)} ريال',
                    isHighlight: true,
                  ),
                  const Divider(),
                  _buildSummaryRow(
                    'الوقت المتوقع',
                    '$totalTime دقيقة',
                  ),
                  const Divider(),
                  _buildSummaryRow(
                    'المرفقات',
                    _attachments.length.toString(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _selectedCustomer == null ||
                  _selectedVehicle == null ||
                  _selectedServices.isEmpty
                  ? null
                  : _submitInspection,
              icon: const Icon(Icons.send),
              label: const Text(
                'إرسال الفحص للمبيعات',
                style: TextStyle(fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
              color: isHighlight ? Colors.green : null,
            ),
          ),
        ],
      ),
    );
  }
}
