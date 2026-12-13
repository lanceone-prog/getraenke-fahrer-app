import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
class CryptoService {
  static const _storage = FlutterSecureStorage();
  static const _saltKey = 'master_salt_v1';
  static const _checkKey = 'master_check_v1';
  Future<void> setMasterPassword(String password) async {
    String? salt = await _storage.read(key: _saltKey);
    salt ??= DateTime.now().millisecondsSinceEpoch.toString();
    await _storage.write(key: _saltKey, value: salt);
    final key = await _keyFromPassword(password, salt);
    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));
    final check = encrypter.encrypt('OK', iv: enc.IV.fromLength(16));
    await _storage.write(key: _checkKey, value: check.base64);
  }
  Future<bool> hasMasterPassword() async => await _storage.read(key: _checkKey) != null;
  Future<bool> checkMasterPassword(String password) async {
    try {
      final salt = await _storage.read(key: _saltKey);
      final checkBase64 = await _storage.read(key: _checkKey);
      if (salt == null || checkBase64 == null) return false;
      final key = await _keyFromPassword(password, salt);
      final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));
      return encrypter.decrypt64(checkBase64, iv: enc.IV.fromLength(16)) == 'OK';
    } catch (_) { return false; }
  }
  Future<enc.Key> _keyFromPassword(String password, String salt) async {
    List<int> bytes = utf8.encode(password + salt);
    for (int i = 0; i < 10000; i++) { bytes = sha256.convert(bytes).bytes; }
    return enc.Key(Uint8List.fromList(bytes));
  }
  Future<enc.Key> getKey(String password) async { final salt = await _storage.read(key: _saltKey) ?? 'default'; return _keyFromPassword(password, salt); }
  Future<File> encryptFile(File input, String password, String outputPath) async {
    final key = await getKey(password); final iv = enc.IV.fromSecureRandom(16);
    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));
    final encrypted = encrypter.encryptBytes(await input.readAsBytes(), iv: iv);
    final out = File(outputPath); await out.writeAsBytes([...iv.bytes, ...encrypted.bytes]); return out;
  }
  Future<File> decryptFile(File input, String password, String outputPath) async {
    final key = await getKey(password); final all = await input.readAsBytes();
    final iv = enc.IV(Uint8List.fromList(all.sublist(0, 16))); final data = all.sublist(16);
    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));
    final decrypted = encrypter.decryptBytes(enc.Encrypted(Uint8List.fromList(data)), iv: iv);
    final out = File(outputPath); await out.writeAsBytes(decrypted); return out;
  }
}
