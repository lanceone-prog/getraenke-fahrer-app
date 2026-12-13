import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Service für Datenaustausch zwischen App und Softdrink2000
/// Via WLAN/Cloud/USB

class DataExchangeService {
  static final DataExchangeService _instance = DataExchangeService._internal();

  factory DataExchangeService() {
    return _instance;
  }

  DataExchangeService._internal();

  late Directory _uploadDir;
  late Directory _downloadDir;
  late Directory _archiveDir;

  bool _isInitialized = false;

  /// Initialisiere die Ordnerstruktur
  Future<void> initialize() async {
    if (_isInitialized) return;

    final appDocDir = await getApplicationDocumentsDirectory();
    final appTransferDir = Directory('${appDocDir.path}/app_transfer');

    // Erstelle Verzeichnisse
    _uploadDir = Directory('${appTransferDir.path}/upload');
    _downloadDir = Directory('${appTransferDir.path}/download');
    _archiveDir = Directory('${appTransferDir.path}/archive');

    // Sichere dass die Verzeichnisse existieren
    await _uploadDir.create(recursive: true);
    await _downloadDir.create(recursive: true);
    await _archiveDir.create(recursive: true);

    _isInitialized = true;
  }

  // Getter für die Verzeichnisse
  Directory get uploadDir => _uploadDir;
  Directory get downloadDir => _downloadDir;
  Directory get archiveDir => _archiveDir;

  /// Rufe alle zu uploadenden Dateien ab
  Future<List<FileSystemEntity>> getUploadFiles() async {
    await initialize();
    return _uploadDir.listSync();
  }

  /// Rufe alle heruntergeladenen Dateien ab
  Future<List<FileSystemEntity>> getDownloadFiles() async {
    await initialize();
    return _downloadDir.listSync();
  }

  /// Speichere eine Datei im Upload-Ordner
  /// (z.B. exportierte Touren von der App)
  Future<File> saveToUploadFolder(String fileName, String content) async {
    await initialize();
    final file = File('${_uploadDir.path}/$fileName');
    return file.writeAsString(content);
  }

  /// Speichere eine binäre Datei im Upload-Ordner
  Future<File> saveBinaryToUploadFolder(
      String fileName, List<int> bytes) async {
    await initialize();
    final file = File('${_uploadDir.path}/$fileName');
    return file.writeAsBytes(bytes);
  }

  /// Lese eine Datei aus dem Download-Ordner
  /// (z.B. Touren aus Softdrink2000)
  Future<String> readFromDownloadFolder(String fileName) async {
    await initialize();
    final file = File('${_downloadDir.path}/$fileName');
    if (await file.exists()) {
      return file.readAsString();
    }
    throw FileSystemException('Datei nicht gefunden: $fileName');
  }

  /// Lese alle Dateien aus dem Download-Ordner
  Future<Map<String, String>> readAllDownloadFiles() async {
    await initialize();
    final result = <String, String>{};

    final files = _downloadDir.listSync();
    for (final entity in files) {
      if (entity is File && entity.path.endsWith('.json')) {
        final fileName = entity.path.split('/').last;
        try {
          final content = await entity.readAsString();
          result[fileName] = content;
        } catch (e) {
          // Skip files that can't be read
        }
      }
    }

    return result;
  }

  /// Verschiebe eine hochgeladene Datei ins Archiv
  /// (Nach erfolgreicher Verarbeitung)
  Future<void> archiveUploadFile(String fileName) async {
    await initialize();
    final sourceFile = File('${_uploadDir.path}/$fileName');
    final targetFile = File('${_archiveDir.path}/$fileName');

    if (await sourceFile.exists()) {
      await sourceFile.rename(targetFile.path);
    }
  }

  /// Lösche eine Datei
  Future<void> deleteFile(String fileName, {required String folder}) async {
    await initialize();
    late Directory dir;
    switch (folder) {
      case 'upload':
        dir = _uploadDir;
        break;
      case 'download':
        dir = _downloadDir;
        break;
      case 'archive':
        dir = _archiveDir;
        break;
    }

    final file = File('${dir.path}/$fileName');
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Teile eine Datei (für Dateitransfer via WhatsApp, Email, etc.)
  Future<void> shareFile(String fileName, {required String folder}) async {
    await initialize();
    late Directory dir;
    switch (folder) {
      case 'upload':
        dir = _uploadDir;
        break;
      case 'download':
        dir = _downloadDir;
        break;
      case 'archive':
        dir = _archiveDir;
        break;
    }

    final file = File('${dir.path}/$fileName');
    if (await file.exists()) {
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Softdrink2000 Datenaustausch: $fileName',
      );
    }
  }

  /// Hole die Größe eines Ordners
  Future<int> getFolderSize(Directory dir) async {
    int size = 0;
    final files = dir.listSync(recursive: true);
    for (final file in files) {
      if (file is File) {
        size += await file.length();
      }
    }
    return size;
  }

  /// Formatiere die Größe lesbar
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  /// Leere alle Verzeichnisse
  Future<void> clearAllFolders() async {
    await initialize();
    await _uploadDir.delete(recursive: true);
    await _downloadDir.delete(recursive: true);
    await _archiveDir.delete(recursive: true);
    await _uploadDir.create(recursive: true);
    await _downloadDir.create(recursive: true);
    await _archiveDir.create(recursive: true);
  }
}
