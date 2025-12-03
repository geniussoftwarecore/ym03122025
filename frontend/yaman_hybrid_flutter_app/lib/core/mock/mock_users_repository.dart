import '../../features/users/domain/user_model.dart';

class MockUsersRepository {
  static final List<AppUser> _mockUsers = [
    AppUser(
      id: '1',
      name: 'أحمد محمد',
      email: 'ahmed@example.com',
      phone: '0551234567',
      role: 'admin',
      isActive: true,
      createdAt: DateTime(2024, 1, 1),
      lastLogin: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    AppUser(
      id: '2',
      name: 'محمود علي',
      email: 'mahmoud@example.com',
      phone: '0552345678',
      role: 'engineer',
      isActive: true,
      createdAt: DateTime(2024, 1, 15),
      lastLogin: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    AppUser(
      id: '3',
      name: 'سارة خالد',
      email: 'sarah@example.com',
      phone: '0553456789',
      role: 'sales',
      isActive: true,
      createdAt: DateTime(2024, 2, 1),
      lastLogin: DateTime.now().subtract(const Duration(days: 1)),
    ),
    AppUser(
      id: '4',
      name: 'عمر حسن',
      email: 'omar@example.com',
      phone: '0554567890',
      role: 'supervisor',
      isActive: true,
      createdAt: DateTime(2024, 2, 10),
      lastLogin: DateTime.now().subtract(const Duration(hours: 12)),
    ),
    AppUser(
      id: '5',
      name: 'فاطمة أحمد',
      email: 'fatima@example.com',
      phone: '0555678901',
      role: 'engineer',
      isActive: false,
      createdAt: DateTime(2024, 3, 1),
      lastLogin: DateTime(2024, 11, 15),
    ),
    AppUser(
      id: '6',
      name: 'علي محمود',
      email: 'ali@example.com',
      phone: '0556789012',
      role: 'customer',
      isActive: true,
      createdAt: DateTime(2024, 3, 10),
      lastLogin: DateTime.now().subtract(const Duration(hours: 3)),
    ),
  ];

  List<AppUser> getUsers() {
    return List.from(_mockUsers);
  }

  AppUser? getUserById(String id) {
    try {
      return _mockUsers.firstWhere((user) => user.id == id);
    } catch (e) {
      return null;
    }
  }

  void addUser(AppUser user) {
    _mockUsers.add(user);
  }

  void updateUser(AppUser user) {
    final index = _mockUsers.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      _mockUsers[index] = user;
    }
  }

  void deleteUser(String id) {
    _mockUsers.removeWhere((user) => user.id == id);
  }

  List<AppUser> getUsersByRole(String role) {
    return _mockUsers.where((user) => user.role == role).toList();
  }

  List<AppUser> searchUsers(String query) {
    return _mockUsers
        .where((user) =>
            user.name.contains(query) ||
            user.email.contains(query) ||
            user.phone.contains(query))
        .toList();
  }
}
