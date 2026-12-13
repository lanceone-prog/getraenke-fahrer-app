import 'dart:io';
import 'dart:convert';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:http/http.dart' as http;

class OneDriveProvider {
  static const _scopes = ['Files.ReadWrite.AppFolder', 'offline_access'];
  // TODO: Client-ID aus Azure Portal hier eintragen (kein Secret in der App!)
  static const _clientId = 'DEINE-CLIENT-ID-HIER';
  static const _redirectUri = 'msauth://getraenke_zustellung/onedrive';
  String? _token;
  Future<void> init() async {}
  Future<void> login() async {
    final authUrl = Uri.https('login.microsoftonline.com', '/common/oauth2/v2.0/authorize', {
      'client_id': _clientId,
      'response_type': 'code',
      'redirect_uri': _redirectUri,
      'scope': _scopes.join(' '),
    }).toString();
    final result = await FlutterWebAuth2.authenticate(url: authUrl, callbackUrlScheme: 'msauth');
    final code = Uri.parse(result).queryParameters['code'];
    if (code == null) throw Exception('OneDrive Login abgebrochen');
    final tokenRes = await http.post(Uri.parse('https://login.microsoftonline.com/common/oauth2/v2.0/token'), body: {
      'client_id': _clientId, 'grant_type': 'authorization_code', 'code': code, 'redirect_uri': _redirectUri,
    });
    if (tokenRes.statusCode >= 300) throw Exception('OneDrive Token-Fehler: ${tokenRes.statusCode}');
    _token = jsonDecode(tokenRes.body)['access_token'] as String?;
  }
  Future<void> upload(File encFile, String fileName) async {
    final bytes = await encFile.readAsBytes();
    final res = await http.put(Uri.parse('https://graph.microsoft.com/v1.0/me/drive/special/approot:/$fileName:/content'), headers: {'Authorization': 'Bearer $_token'}, body: bytes);
    if (res.statusCode >= 300) throw Exception('OneDrive Fehler: ${res.statusCode}');
  }
  Future<List<String>> list() async {
    final res = await http.get(Uri.parse('https://graph.microsoft.com/v1.0/me/drive/special/approot/children'), headers: {'Authorization': 'Bearer $_token'});
    final data = jsonDecode(res.body);
    return (data['value'] as List).map((e) => e['name'] as String).toList();
  }
  Future<File> download(String fileName, String savePath) async {
    final res = await http.get(Uri.parse('https://graph.microsoft.com/v1.0/me/drive/special/approot:/$fileName:/content'), headers: {'Authorization': 'Bearer $_token'});
    final file = File(savePath); await file.writeAsBytes(res.bodyBytes); return file;
  }
}
