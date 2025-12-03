import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/mock/mock_users_repository.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../domain/user_model.dart';

class EditUserPage extends ConsumerStatefulWidget {
  final String userId;
  final AppUser? user;

  const EditUserPage({required this.userId, this.user, super.key});

  @override
  ConsumerState<EditUserPage> createState() => _EditUserPageState();
}

class _EditUserPageState extends ConsumerState<EditUserPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _passwordController;
  late MockUsersRepository _repository;
  late AppUser? _currentUser;
  String _selectedRole = 'customer';
  bool _isActive = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _repository = MockUsersRepository();
    _currentUser = widget.user ?? _repository.getUserById(widget.userId);

    if (_currentUser != null) {
      _nameController = TextEditingController(text: _currentUser!.name);
      _phoneController = TextEditingController(text: _currentUser!.phone);
      _passwordController = TextEditingController();
      _selectedRole = _currentUser!.role;
      _isActive = _currentUser!.isActive;
    } else {
      _nameController = TextEditingController();
      _phoneController = TextEditingController();
      _passwordController = TextEditingController();
    }
  }

  void _updateUser() {
    if (_formKey.currentState!.validate() && _currentUser != null) {
      setState(() => _isLoading = true);

      final updatedUser = _currentUser!.copyWith(
        name: _nameController.text,
        phone: _phoneController.text,
        role: _selectedRole,
        isActive: _isActive,
      );

      _repository.updateUser(updatedUser);

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تحديث المستخدم بنجاح')),
      );

      context.go('/users');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    if (_currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تعديل مستخدم')),
        body: const Center(child: Text('المستخدم غير موجود')),
      );
    }

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تعديل مستخدم'),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('البيانات الأساسية', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'الاسم الكامل',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    prefixIcon: const Icon(Icons.person),
                  ),
                  validator: (value) => value?.isEmpty ?? true ? 'الاسم مطلوب' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: _currentUser!.email,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    prefixIcon: const Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'رقم الهاتف',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    prefixIcon: const Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) => value?.isEmpty ?? true ? 'الهاتف مطلوب' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: 'كلمة المرور الجديدة (اختياري)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    prefixIcon: const Icon(Icons.lock),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                Text('الصلاحيات', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedRole,
                  decoration: InputDecoration(
                    labelText: 'الدور',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    prefixIcon: const Icon(Icons.badge),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'admin', child: Text('مسؤول')),
                    DropdownMenuItem(value: 'engineer', child: Text('مهندس')),
                    DropdownMenuItem(value: 'sales', child: Text('مبيعات')),
                    DropdownMenuItem(value: 'supervisor', child: Text('مشرف')),
                    DropdownMenuItem(value: 'customer', child: Text('عميل')),
                  ],
                  onChanged: (value) => setState(() => _selectedRole = value ?? 'customer'),
                ),
                const SizedBox(height: 24),
                Text('الحالة', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('المستخدم مفعل'),
                  value: _isActive,
                  onChanged: (value) => setState(() => _isActive = value),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _updateUser,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('حفظ التغييرات'),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () => context.go('/users'),
                    child: const Text('إلغاء'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
