import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
class NextcloudProvider {
  final _storage = const FlutterSecureStorage(); final _dio = Dio();
  Future<void> login(String url, String user, String appPassword) async { await _storage.write(key: 'nc_url', value: url.replaceAll(RegExp(r'/$'), '')); await _storage.write(key: 'nc_user', value: user); await _storage.write(key: 'nc_pass', value: appPassword); await list(); }
  Future<Map<String,String>> _auth() async { final url = await _storage.read(key: 'nc_url') ?? ''; final user = await _storage.read(key: 'nc_user') ?? ''; final pass = await _storage.read(key: 'nc_pass') ?? ''; return {'url': url, 'auth': base64Encode(utf8.encode('$user:$pass')), 'user': user}; }
  Future<void> upload(File encFile, String fileName) async { final a = await _auth(); await _dio.put('${a['url']}/remote.php/dav/files/${a['user']}/AppBackup/$fileName', data: encFile.openRead(), options: Options(headers: {'Authorization': 'Basic ${a['auth']}'})); }
  Future<List<String>> list() async { final a = await _auth(); try { final res = await _dio.request('${a['url']}/remote.php/dav/files/${a['user']}/AppBackup/', options: Options(method: 'PROPFIND', headers: {'Authorization': 'Basic ${a['auth']}', 'Depth': '1'})); final body = res.data.toString(); final reg = RegExp(r'AppBackup/([^<\s]+)'); return reg.allMatches(body).map((m) => Uri.decodeFull(m.group(1)!).replaceAll('/', '')).where((n) => n.isNotEmpty).toSet().toList(); } catch (_) { return []; } }
  Future<File> download(String fileName, String savePath) async { final a = await _auth(); await _dio.download('${a['url']}/remote.php/dav/files/${a['user']}/AppBackup/$fileName', savePath, options: Options(headers: {'Authorization': 'Basic ${a['auth']}'})); return File(savePath); }
}
