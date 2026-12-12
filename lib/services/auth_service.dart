import '../models/user_model.dart';

class AuthService {
  // Daftar akun sementara sebelum disambungkan ke database asli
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

  Future<UserModel> login(String identifier, String password) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final cleanIdentifier = identifier.trim().toLowerCase();
    for (final user in _dummyUsers) {
      final matchesEmail = user['email'] == cleanIdentifier;
      final matchesPhone = user['phone'] == identifier.trim();
      if ((matchesEmail || matchesPhone) && user['password'] == password) {
        return UserModel.fromMap(user);
      }
    }

    throw Exception('Email/no handphone/kata sandi salah');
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
    final alreadyExists = _dummyUsers.any((u) => u['email'] == cleanEmail);

    if (alreadyExists) {
      throw Exception('Email sudah terdaftar');
    }

    final newUser = {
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
