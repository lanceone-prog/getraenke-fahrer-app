import 'dart:io';
import 'dart:convert';
import 'package:msal_flutter/msal_flutter.dart';
import 'package:http/http.dart' as http;
class OneDriveProvider {
  static const _scopes = ['Files.ReadWrite.AppFolder']; late PublicClientApplication _pca; String? _token;
  Future<void> init() async { _pca = await PublicClientApplication.createPublicClientApplication(configFilePath: 'assets/msal_config.json'); }
  Future<void> login() async { final r = await _pca.acquireToken(scopes: _scopes); _token = r.accessToken; }
  Future<void> upload(File encFile, String fileName) async { final bytes = await encFile.readAsBytes(); final res = await http.put(Uri.parse('https://graph.microsoft.com/v1.0/me/drive/special/approot:/$fileName:/content'), headers: {'Authorization': 'Bearer $_token'}, body: bytes); if (res.statusCode >= 300) throw Exception('OneDrive Fehler: ${res.statusCode}'); }
  Future<List<String>> list() async { final res = await http.get(Uri.parse('https://graph.microsoft.com/v1.0/me/drive/special/approot/children'), headers: {'Authorization': 'Bearer $_token'}); final data = jsonDecode(res.body); return (data['value'] as List).map((e) => e['name'] as String).toList(); }
  Future<File> download(String fileName, String savePath) async { final res = await http.get(Uri.parse('https://graph.microsoft.com/v1.0/me/drive/special/approot:/$fileName:/content'), headers: {'Authorization': 'Bearer $_token'}); final file = File(savePath); await file.writeAsBytes(res.bodyBytes); return file; }
}
