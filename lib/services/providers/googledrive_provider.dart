import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
class GoogleDriveProvider {
  static const _scopes = ['https://www.googleapis.com/auth/drive.appdata'];
  final _googleSignIn = GoogleSignIn(scopes: _scopes); drive.DriveApi? _api;
  Future<void> login() async { final account = await _googleSignIn.signIn(); if (account == null) throw Exception('Google Login abgebrochen'); final auth = await account.authentication; final client = authenticatedClient(http.Client(), AccessCredentials(AccessToken('Bearer', auth.accessToken!, DateTime.now().add(const Duration(hours: 1)).toUtc()), null, _scopes)); _api = drive.DriveApi(client); }
  Future<void> upload(File encFile, String fileName) async { final media = drive.Media(encFile.openRead(), await encFile.length()); await _api!.files.create(drive.File(name: fileName, parents: ['appDataFolder']), uploadMedia: media); }
  Future<List<String>> list() async { final res = await _api!.files.list(spaces: 'appDataFolder'); return res.files?.map((f) => f.name ?? '').toList() ?? []; }
  Future<File> download(String fileName, String savePath) async { final res = await _api!.files.list(spaces: 'appDataFolder', q: "name='$fileName'"); final id = res.files!.first.id!; final media = await _api!.files.get(id, downloadOptions: drive.DownloadOptions.fullMedia) as drive.Media; final file = File(savePath); final sink = file.openWrite(); await media.stream.pipe(sink); await sink.close(); return file; }
}
