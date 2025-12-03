import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/authorization/authorization_helper.dart';
import '../../../../core/mock/mock_auth_repository.dart';
import '../../../../core/providers/locale_provider.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  late MockUserSession _userSession;
  late List<String> _permissions;

  @override
  void initState() {
    super.initState();
    _userSession = MockAuthRepository.currentSession!;
    _permissions = AuthorizationHelper.getPermissionsForRole(_userSession.role);
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الملف الشخصي'),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileHeader(),
              const SizedBox(height: 24),
              _buildUserInfoSection(),
              const SizedBox(height: 24),
              _buildPermissionsSection(),
              const SizedBox(height: 24),
              _buildActionsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    final roleColors = {
      'Admin': Colors.red,
      'Sales': Colors.blue,
      'Engineer': Colors.orange,
      'Supervisor': Colors.purple,
      'Customer': Colors.green,
    };

    return Center(
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: roleColors[_userSession.role] ?? Colors.grey,
            ),
            child: Icon(
              _getRoleIcon(_userSession.role),
              size: 50,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _userSession.fullName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: roleColors[_userSession.role] ?? Colors.grey,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _getRoleDisplayName(_userSession.role),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'معلومات الحساب',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('البريد الإلكتروني', _userSession.email),
            const SizedBox(height: 12),
            _buildInfoRow('اسم المستخدم', _userSession.username),
            const SizedBox(height: 12),
            _buildInfoRow('رقم المستخدم', '#${_userSession.id}'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildPermissionsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الصلاحيات',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Column(
              children: _permissions
                  .map((permission) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _getPermissionColor(_userSession.role),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                permission,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsSection() {
    return Column(
      children: [
        if (_userSession.role == 'Customer')
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تعديل الملف الشخصي')),
                );
              },
              icon: const Icon(Icons.edit),
              label: const Text('تعديل الملف الشخصي'),
            ),
          ),
        if (_userSession.role == 'Customer')
          const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تغيير كلمة المرور')),
              );
            },
            icon: const Icon(Icons.lock),
            label: const Text('تغيير كلمة المرور'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              _showLogoutDialog();
            },
            icon: const Icon(Icons.logout),
            label: const Text('تسجيل الخروج'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
          ),
        ),
      ],
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من رغبتك في تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              MockAuthRepository.clearSession();
              context.go('/login');
            },
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'Admin':
        return Icons.admin_panel_settings;
      case 'Sales':
        return Icons.trending_up;
      case 'Engineer':
        return Icons.build;
      case 'Supervisor':
        return Icons.verified_user;
      case 'Customer':
        return Icons.person;
      default:
        return Icons.person;
    }
  }

  String _getRoleDisplayName(String role) {
    switch (role) {
      case 'Admin':
        return 'مدير عام';
      case 'Sales':
        return 'مبيعات';
      case 'Engineer':
        return 'مهندس';
      case 'Supervisor':
        return 'مشرف';
      case 'Customer':
        return 'عميل';
      default:
        return role;
    }
  }

  Color _getPermissionColor(String role) {
    switch (role) {
      case 'Admin':
        return Colors.red;
      case 'Sales':
        return Colors.blue;
      case 'Engineer':
        return Colors.orange;
      case 'Supervisor':
        return Colors.purple;
      case 'Customer':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
