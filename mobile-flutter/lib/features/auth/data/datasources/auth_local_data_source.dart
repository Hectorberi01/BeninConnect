import 'dart:convert';

import 'package:beninconnect/core/storage/local_key_value_store.dart';
import 'package:beninconnect/core/storage/secure_key_value_store.dart';
import 'package:beninconnect/features/users/data/models/user_model.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';

/// Jeton (trousseau) et dernier profil connu (ouverture hors ligne).
class AuthLocalDataSource {
  AuthLocalDataSource(this._secure, this._local);

  static const _tokenKey = 'beninconnect.token';
  static const _userKey = 'beninconnect.lastUser';

  final SecureKeyValueStore _secure;
  final LocalKeyValueStore _local;

  Future<String?> readToken() => _secure.read(_tokenKey);

  Future<void> saveToken(String token) => _secure.write(_tokenKey, token);

  Future<void> deleteToken() => _secure.delete(_tokenKey);

  User? readCachedUser() {
    final raw = _local.readString(_userKey);
    if (raw == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } catch (_) {
      return null;
    }
  }

  Future<void> cacheUser(User user) =>
      _local.writeString(_userKey, jsonEncode(UserModel.toJson(user)));

  Future<void> deleteCachedUser() => _local.remove(_userKey);
}
