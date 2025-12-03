class MockUserSession {
  final int id;
  final String fullName;
  final String username;
  final String email;
  final String role;
  final String token;

  MockUserSession({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.role,
    required this.token,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'username': username,
        'email': email,
        'role': role,
        'token': token,
      };
}

class MockAuthException implements Exception {
  final String message;
  MockAuthException(this.message);

  @override
  String toString() => message;
}

class MockAuthRepository {
  static MockUserSession? _currentSession;
  static int _nextUserId = 6;

  static final List<Map<String, dynamic>> _mockUsers = [
    {
      'id': 1,
      'fullName': 'Admin User',
      'username': 'admin',
      'password': '123456',
      'role': 'Admin',
      'email': 'admin@test.com',
    },
    {
      'id': 2,
      'fullName': 'Sales Manager',
      'username': 'sales',
      'password': '123456',
      'role': 'Sales',
      'email': 'sales@test.com',
    },
    {
      'id': 3,
      'fullName': 'Eng. Ahmed',
      'username': 'engineer',
      'password': '123456',
      'role': 'Engineer',
      'email': 'engineer@test.com',
    },
    {
      'id': 4,
      'fullName': 'Supervisor User',
      'username': 'supervisor',
      'password': '123456',
      'role': 'Supervisor',
      'email': 'supervisor@test.com',
    },
    {
      'id': 5,
      'fullName': 'Customer User',
      'username': 'customer',
      'password': '123456',
      'role': 'Customer',
      'email': 'customer@test.com',
    },
  ];

  Future<MockUserSession> login(String username, String password) async {
    await Future.delayed(const Duration(seconds: 2));

    final user = _mockUsers.firstWhere(
      (u) => u['username'] == username && u['password'] == password,
      orElse: () => throw MockAuthException('Invalid credentials'),
    );

    _currentSession = MockUserSession(
      id: user['id'] as int,
      fullName: user['fullName'] as String,
      username: user['username'] as String,
      email: user['email'] as String,
      role: user['role'] as String,
      token: 'mock-token-${user['id']}',
    );

    return _currentSession!;
  }

  Future<MockUserSession> register({
    required String fullName,
    required String email,
    required String phone,
    required String username,
    required String password,
    String role = 'Customer',
  }) async {
    await Future.delayed(const Duration(seconds: 2));

    if (_mockUsers.any((u) => u['username'] == username)) {
      throw MockAuthException('اسم المستخدم موجود بالفعل');
    }

    if (_mockUsers.any((u) => u['email'] == email)) {
      throw MockAuthException('البريد الإلكتروني موجود بالفعل');
    }

    const userRole = 'Customer';

    final newUser = {
      'id': _nextUserId++,
      'fullName': fullName,
      'username': username,
      'password': password,
      'role': userRole,
      'email': email,
      'phone': phone,
    };

    _mockUsers.add(newUser);

    _currentSession = MockUserSession(
      id: newUser['id'] as int,
      fullName: newUser['fullName'] as String,
      username: newUser['username'] as String,
      email: newUser['email'] as String,
      role: userRole,
      token: 'mock-token-${newUser['id']}',
    );

    return _currentSession!;
  }

  Future<void> logout() async {
    _currentSession = null;
    await Future.delayed(const Duration(milliseconds: 500));
  }

  MockUserSession? getCurrentUser() => _currentSession;

  bool isLoggedIn() => _currentSession != null;

  static MockUserSession? get currentSession => _currentSession;

  static void clearSession() {
    _currentSession = null;
  }
}
