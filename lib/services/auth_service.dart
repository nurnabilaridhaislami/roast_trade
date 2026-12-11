import '../models/user_model.dart';

class AuthService {
  // Akun sementara sebelum disambungkan ke database.
  final List<Map<String, Object>> _dummyUsers = [
    {
      'id': 1,
      'name': 'Nabila',
      'email': 'nabila@roasttrade.com',
      'password': '123456',
      'phone': '081234567890',
      'address': 'Banjarmasin, Kalimantan Selatan',
    },
  ];

  Future<UserModel> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final cleanEmail = email.trim().toLowerCase();

    for (final user in _dummyUsers) {
      if (user['email'] == cleanEmail && user['password'] == password) {
        return UserModel.fromMap(user);
      }
    }

    throw Exception('Email atau password salah');
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final cleanEmail = email.trim().toLowerCase();
    final alreadyExists = _dummyUsers.any(
      (user) => user['email'] == cleanEmail,
    );

    if (alreadyExists) {
      throw Exception('Email sudah terdaftar');
    }

    final newUser = <String, Object>{
      'id': _dummyUsers.length + 1,
      'name': name.trim(),
      'email': cleanEmail,
      'password': password,
      'phone': phone ?? '',
      'address': address ?? '',
    };

    _dummyUsers.add(newUser);
    return UserModel.fromMap(newUser);
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }
}
