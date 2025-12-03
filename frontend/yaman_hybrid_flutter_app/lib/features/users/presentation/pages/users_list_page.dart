import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/mock/mock_users_repository.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../domain/user_model.dart';

class UsersListPage extends ConsumerStatefulWidget {
  const UsersListPage({super.key});

  @override
  ConsumerState<UsersListPage> createState() => _UsersListPageState();
}

class _UsersListPageState extends ConsumerState<UsersListPage> {
  late MockUsersRepository _repository;
  late List<AppUser> _users;
  late List<AppUser> _filteredUsers;
  String _searchQuery = '';
  String? _selectedRole;
  bool? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _repository = MockUsersRepository();
    _users = _repository.getUsers();
    _filteredUsers = _users;
  }

  void _applyFilters() {
    _filteredUsers = _users.where((user) {
      bool matchesSearch =
          _searchQuery.isEmpty ||
          user.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          user.email.toLowerCase().contains(_searchQuery.toLowerCase());

      bool matchesRole = _selectedRole == null || user.role == _selectedRole;

      bool matchesStatus = _selectedStatus == null || user.isActive == _selectedStatus;

      return matchesSearch && matchesRole && matchesStatus;
    }).toList();

    setState(() {});
  }

  void _deleteUser(String userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذا المستخدم؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          TextButton(
            onPressed: () {
              _repository.deleteUser(userId);
              Navigator.pop(context);
              setState(() {
                _users = _repository.getUsers();
                _applyFilters();
              });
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

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة المستخدمين'),
          elevation: 0,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'بحث عن مستخدم...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onChanged: (value) {
                      _searchQuery = value;
                      _applyFilters();
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String?>(
                          decoration: InputDecoration(
                            labelText: 'الدور',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          initialValue: _selectedRole,
                          items: const [
                            DropdownMenuItem(value: null, child: Text('الكل')),
                            DropdownMenuItem(value: 'admin', child: Text('مسؤول')),
                            DropdownMenuItem(value: 'engineer', child: Text('مهندس')),
                            DropdownMenuItem(value: 'sales', child: Text('مبيعات')),
                            DropdownMenuItem(value: 'supervisor', child: Text('مشرف')),
                            DropdownMenuItem(value: 'customer', child: Text('عميل')),
                          ],
                          onChanged: (value) {
                            _selectedRole = value;
                            _applyFilters();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<bool?>(
                          decoration: InputDecoration(
                            labelText: 'الحالة',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          initialValue: _selectedStatus,
                          items: const [
                            DropdownMenuItem(value: null, child: Text('الكل')),
                            DropdownMenuItem(value: true, child: Text('مفعل')),
                            DropdownMenuItem(value: false, child: Text('موقوف')),
                          ],
                          onChanged: (value) {
                            _selectedStatus = value;
                            _applyFilters();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: _filteredUsers.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.people_outline, size: 48, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text('لا توجد مستخدمين', style: Theme.of(context).textTheme.titleMedium),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = _filteredUsers[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getRoleColor(user.role),
                              child: Text(
                                user.name[0],
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            title: Text(user.name),
                            subtitle: Text('${user.email} • ${user.phone}'),
                            trailing: Wrap(
                              spacing: 4,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _getRoleColor(user.role).withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _getRoleLabel(user.role),
                                    style: TextStyle(
                                      color: _getRoleColor(user.role),
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: user.isActive
                                        ? Colors.green.withValues(alpha: 0.2)
                                        : Colors.red.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    user.isActive ? 'مفعل' : 'موقوف',
                                    style: TextStyle(
                                      color: user.isActive ? Colors.green : Colors.red,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            onTap: () => context.go('/users/${user.id}', extra: user),
                            onLongPress: () => _deleteUser(user.id),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.go('/users/add'),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
