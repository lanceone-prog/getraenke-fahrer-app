import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'crypto_service.dart';
import 'providers/firebase_provider.dart';
import 'providers/nextcloud_provider.dart';
import 'providers/googledrive_provider.dart';
import 'providers/onedrive_provider.dart';
enum CloudProvider { firebase, nextcloud, googleDrive, onedrive }
class CloudService {
  final _crypto = CryptoService();
  final firebase = FirebaseProvider(); final nextcloud = NextcloudProvider(); final googleDrive = GoogleDriveProvider(); final onedrive = OneDriveProvider();
  String label(CloudProvider p) { switch (p) { case CloudProvider.firebase: return 'Firebase'; case CloudProvider.nextcloud: return 'Nextcloud'; case CloudProvider.googleDrive: return 'Google Drive (nur App-Ordner)'; case CloudProvider.onedrive: return 'OneDrive (nur App-Ordner)'; } }
  Future<void> exportFile(File file, String masterPassword, CloudProvider provider) async {
    final dir = await getTemporaryDirectory(); final encPath = '${dir.path}/${file.path.split(Platform.pathSeparator).last}.enc';
    final encFile = await _crypto.encryptFile(file, masterPassword, encPath); final fileName = encFile.path.split(Platform.pathSeparator).last;
    switch (provider) { case CloudProvider.firebase: await firebase.upload(encFile, fileName); break; case CloudProvider.nextcloud: await nextcloud.upload(encFile, fileName); break; case CloudProvider.googleDrive: await googleDrive.upload(encFile, fileName); break; case CloudProvider.onedrive: await onedrive.upload(encFile, fileName); break; }
    await encFile.delete();
  }
  Future<File> importFile(String encFileName, String masterPassword, CloudProvider provider) async {
    final appDir = await getApplicationDocumentsDirectory(); final tempDir = await getTemporaryDirectory(); final encPath = '${tempDir.path}/$encFileName'; late File encFile;
    switch (provider) { case CloudProvider.firebase: encFile = await firebase.download(encFileName, encPath); break; case CloudProvider.nextcloud: encFile = await nextcloud.download(encFileName, encPath); break; case CloudProvider.googleDrive: encFile = await googleDrive.download(encFileName, encPath); break; case CloudProvider.onedrive: encFile = await onedrive.download(encFileName, encPath); break; }
    final outPath = '${appDir.path}/${encFileName.replaceAll('.enc', '')}'; final decrypted = await _crypto.decryptFile(encFile, masterPassword, outPath); await encFile.delete(); return decrypted;
  }
  Future<List<String>> listFiles(CloudProvider provider) async { switch (provider) { case CloudProvider.firebase: return firebase.list(); case CloudProvider.nextcloud: return nextcloud.list(); case CloudProvider.googleDrive: return googleDrive.list(); case CloudProvider.onedrive: return onedrive.list(); } }
}
