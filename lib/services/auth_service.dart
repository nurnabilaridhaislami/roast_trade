import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../models/user_model.dart';
import 'database_helper.dart';

class AuthService {
  final DatabaseHelper _database = DatabaseHelper.instance;

  static const _iterations = 120000;
  final Pbkdf2 _passwordAlgorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: _iterations,
    bits: 256,
  );

  Future<UserModel> login(String identifier, String password) async {
    final user = await _database.loginUser(identifier);
    if (user == null || !await _verifyPassword(password, user['password'] as String)) {
      throw Exception('Email/no handphone/kata sandi salah');
    }

    final userId = (user['id'] as num).toInt();
    if (!(user['password'] as String).startsWith('pbkdf2\$')) {
      await _database.updatePassword(userId, await _hashPassword(password));
    }
    await _database.saveSession(userId);
    return UserModel.fromMap(user);
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPhone = phone?.trim() ?? '';
    if ((await _database.loginUser(cleanEmail)) != null ||
        (cleanPhone.isNotEmpty &&
            await _database.loginUser(cleanPhone) != null)) {
      throw Exception('Email atau nomor handphone sudah terdaftar');
    }

    final userId = await _database.registerUser({
      'name': name.trim(),
      'email': cleanEmail,
      'password': await _hashPassword(password),
      'phone': cleanPhone.isEmpty ? null : cleanPhone,
      'address': address?.trim() ?? '',
      'role': 'customer',
    });
    await _database.saveSession(userId);
    return UserModel(
      id: userId,
      name: name.trim(),
      email: cleanEmail,
      phone: cleanPhone,
      address: address?.trim() ?? '',
      role: 'customer',
    );
  }

  Future<UserModel?> restoreSession() async {
    final user = await _database.getSessionUser();
    return user == null ? null : UserModel.fromMap(user);
  }

  Future<UserModel> updateProfile({
    required int userId,
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPhone = phone.trim();
    final emailOwner = await _database.loginUser(cleanEmail);
    if (emailOwner != null && emailOwner['id'] != userId) {
      throw Exception('Email sudah digunakan akun lain');
    }
    if (cleanPhone.isNotEmpty) {
      final phoneOwner = await _database.loginUser(cleanPhone);
      if (phoneOwner != null && phoneOwner['id'] != userId) {
        throw Exception('Nomor handphone sudah digunakan akun lain');
      }
    }

    await _database.updateUserProfile(userId, {
      'name': name.trim(),
      'email': cleanEmail,
      'phone': cleanPhone.isEmpty ? null : cleanPhone,
      'address': address.trim(),
    });
    final updatedUser = await _database.getSessionUser();
    if (updatedUser == null) throw Exception('Sesi akun tidak ditemukan.');
    return UserModel.fromMap(updatedUser);
  }

  Future<UserModel> verifyAccountForPasswordReset({
    required String email,
    required String verificationValue,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanVerification = verificationValue.trim();
    if (cleanEmail.isEmpty || cleanVerification.isEmpty) {
      throw Exception('Email dan data verifikasi wajib diisi.');
    }

    final user = await _database.getUserByEmail(cleanEmail);
    if (user == null) {
      throw Exception('Akun dengan email tersebut tidak ditemukan.');
    }

    final storedPhone = (user['phone'] as String?)?.trim() ?? '';
    final storedName = (user['name'] as String?)?.trim() ?? '';
    final matched = storedPhone.isNotEmpty
        ? cleanVerification == storedPhone
        : cleanVerification.toLowerCase() == storedName.toLowerCase();

    if (!matched) {
      throw Exception(
        storedPhone.isNotEmpty
            ? 'Nomor handphone tidak sesuai dengan akun tersebut.'
            : 'Nama lengkap tidak sesuai dengan akun tersebut.',
      );
    }

    return UserModel.fromMap(user);
  }

  Future<void> resetPassword({
    required int userId,
    required String newPassword,
  }) async {
    if (newPassword.length < 6) {
      throw Exception('Kata sandi baru minimal 6 karakter.');
    }
    final hash = await _hashPassword(newPassword);
    final updated = await _database.updatePassword(userId, hash);
    if (updated != 1) {
      throw Exception('Gagal memperbarui kata sandi akun.');
    }
  }

  Future<void> logout() => _database.clearSession();

  Future<String> _hashPassword(String password) async {
    final salt = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    final digest = await _derivePassword(password, salt);
    return 'pbkdf2\$${base64Encode(salt)}\$${base64Encode(digest)}';
  }

  Future<bool> _verifyPassword(String password, String storedValue) async {
    final parts = storedValue.split('\$');
    if (parts.length != 3 || parts.first != 'pbkdf2') {
      return storedValue == password;
    }
    final salt = base64Decode(parts[1]);
    final expected = base64Decode(parts[2]);
    final actual = await _derivePassword(password, salt);
    if (actual.length != expected.length) return false;
    var difference = 0;
    for (var index = 0; index < actual.length; index++) {
      difference |= actual[index] ^ expected[index];
    }
    return difference == 0;
  }

  Future<List<int>> _derivePassword(String password, List<int> salt) async {
    final key = await _passwordAlgorithm.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    return key.extractBytes();
  }
}
