import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/mock/mock_users_repository.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../domain/user_model.dart';

class UserDetailsPage extends ConsumerStatefulWidget {
  final String userId;
  final AppUser? user;

  const UserDetailsPage({required this.userId, this.user, super.key});

  @override
  ConsumerState<UserDetailsPage> createState() => _UserDetailsPageState();
}

class _UserDetailsPageState extends ConsumerState<UserDetailsPage> {
  late MockUsersRepository _repository;
  late AppUser? _currentUser;

  @override
  void initState() {
    super.initState();
    _repository = MockUsersRepository();
    _currentUser = widget.user ?? _repository.getUserById(widget.userId);
  }

  void _deleteUser() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذا المستخدم؟ هذا الإجراء لا يمكن التراجع عنه.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          TextButton(
            onPressed: () {
              _repository.deleteUser(widget.userId);
              Navigator.pop(context);
              context.go('/users');
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم حذف المستخدم بنجاح')),
              );
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'مسؤول';
      case 'engineer':
        return 'مهندس';
      case 'sales':
        return 'مبيعات';
      case 'supervisor':
        return 'مشرف';
      case 'customer':
        return 'عميل';
      default:
        return role;
    }
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin':
        return Colors.red;
      case 'engineer':
        return Colors.blue;
      case 'sales':
        return Colors.green;
      case 'supervisor':
        return Colors.orange;
      case 'customer':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    if (_currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفاصيل المستخدم')),
        body: const Center(child: Text('المستخدم غير موجود')),
      );
    }

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تفاصيل المستخدم'),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: _getRoleColor(_currentUser!.role),
                      child: Text(
                        _currentUser!.name[0],
                        style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _currentUser!.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getRoleColor(_currentUser!.role).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        _getRoleLabel(_currentUser!.role),
                        style: TextStyle(
                          color: _getRoleColor(_currentUser!.role),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _buildDetailSection('معلومات الاتصال', [
                _buildDetailItem('البريد الإلكتروني', _currentUser!.email, Icons.email),
                _buildDetailItem('رقم الهاتف', _currentUser!.phone, Icons.phone),
              ]),
              const SizedBox(height: 24),
              _buildDetailSection('معلومات الحساب', [
                _buildDetailItem('الحالة', _currentUser!.isActive ? 'مفعل' : 'موقوف', Icons.check_circle),
                _buildDetailItem(
                  'تاريخ الإنشاء',
                  DateFormat('yyyy-MM-dd').format(_currentUser!.createdAt),
                  Icons.calendar_today,
                ),
                if (_currentUser!.lastLogin != null)
                  _buildDetailItem(
                    'آخر دخول',
                    DateFormat('yyyy-MM-dd HH:mm').format(_currentUser!.lastLogin!),
                    Icons.access_time,
                  ),
              ]),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => context.go('/users/${_currentUser!.id}/edit', extra: _currentUser!),
                  icon: const Icon(Icons.edit),
                  label: const Text('تعديل'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _deleteUser,
                  icon: const Icon(Icons.delete),
                  label: const Text('حذف'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () => context.go('/users'),
                  child: const Text('العودة'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...items,
      ],
    );
  }

  Widget _buildDetailItem(String label, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}
