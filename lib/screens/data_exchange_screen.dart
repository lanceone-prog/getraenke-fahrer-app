import 'package:flutter/material.dart';
import 'dart:io';
import '../services/data_exchange_service.dart';

Future<void> openDataExchange(BuildContext context) async {
  await Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const DataExchangeScreen(),
  ));
}

class DataExchangeScreen extends StatefulWidget {
  const DataExchangeScreen({super.key});

  @override
  State<DataExchangeScreen> createState() => _DataExchangeScreenState();
}

class _DataExchangeScreenState extends State<DataExchangeScreen> {
  final _exchangeService = DataExchangeService();
  int _selectedTabIndex = 0;
  late Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = _exchangeService.initialize();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Datenaustausch Softdrink2000'),
          elevation: 0,
        ),
        body: FutureBuilder<void>(
          future: _initFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              children: [
                // Tab-Leiste
                Material(
                  color: Colors.grey.shade100,
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTabIndex = 0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: _selectedTabIndex == 0
                                      ? Colors.blue
                                      : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                            ),
                            child: Column(
                              children: [
                                const Icon(Icons.cloud_upload, size: 24),
                                const SizedBox(height: 4),
                                const Text(
                                  'Upload',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTabIndex = 1),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: _selectedTabIndex == 1
                                      ? Colors.blue
                                      : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                            ),
                            child: Column(
                              children: [
                                const Icon(Icons.cloud_download, size: 24),
                                const SizedBox(height: 4),
                                const Text(
                                  'Download',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTabIndex = 2),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: _selectedTabIndex == 2
                                      ? Colors.blue
                                      : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                            ),
                            child: Column(
                              children: [
                                const Icon(Icons.archive, size: 24),
                                const SizedBox(height: 4),
                                const Text(
                                  'Archiv',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Tab-Inhalt
                Expanded(
                  child: _selectedTabIndex == 0
                      ? _buildUploadTab()
                      : _selectedTabIndex == 1
                          ? _buildDownloadTab()
                          : _buildArchiveTab(),
                ),
              ],
            );
          },
        ),
      );

  /// Upload-Tab: Daten zur Cloud/Softdrink2000 hochladen
  Widget _buildUploadTab() {
    return FutureBuilder<List<FileSystemEntity>>(
      future: _exchangeService.getUploadFiles(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final files = snapshot.data ?? [];

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Zu uploaden',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Hier werden die exportierten Touren und Tagesabschlüsse angezeigt, die zur Verarbeitung in Softdrink2000 hochgeladen werden können.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (files.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.cloud_upload, size: 64, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    Text(
                      'Keine Dateien zum Hochladen',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Exportieren Sie Touren aus der App, um sie hier zu sehen.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              ...files.map((file) {
                final fileName = file.path.split('/').last;
                return _buildFileCard(
                  fileName: fileName,
                  folder: 'upload',
                  onTap: () => _showFileOptions(fileName, 'upload'),
                );
              }).toList(),
          ],
        );
      },
    );
  }

  /// Download-Tab: Daten von Softdrink2000 herunterladen
  Widget _buildDownloadTab() {
    return FutureBuilder<List<FileSystemEntity>>(
      future: _exchangeService.getDownloadFiles(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final files = snapshot.data ?? [];

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Von Softdrink2000',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Hier werden Touren und Lieferscheine angezeigt, die von Softdrink2000 importiert werden können.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (files.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.cloud_download,
                        size: 64, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    Text(
                      'Keine Dateien zum Herunterladen',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kopieren Sie Dateien von Softdrink2000 hierher.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              ...files.map((file) {
                final fileName = file.path.split('/').last;
                return _buildFileCard(
                  fileName: fileName,
                  folder: 'download',
                  onTap: () => _showFileOptions(fileName, 'download'),
                );
              }).toList(),
          ],
        );
      },
    );
  }

  /// Archiv-Tab: Verarbeitete Dateien
  Widget _buildArchiveTab() {
    return FutureBuilder<List<FileSystemEntity>>(
      future: _exchangeService.archiveDir.list().toList(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final files = snapshot.data ?? [];

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Archiv (verarbeitete Dateien)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Verarbeitete Dateien werden automatisch ins Archiv verschoben.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (files.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.archive, size: 64, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    Text(
                      'Archiv ist leer',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              )
            else
              ...files.map((file) {
                if (file is! File) return const SizedBox.shrink();
                final fileName = file.path.split('/').last;
                return _buildFileCard(
                  fileName: fileName,
                  folder: 'archive',
                  onTap: () => _showFileOptions(fileName, 'archive'),
                );
              }).toList(),
          ],
        );
      },
    );
  }

  /// Datei-Karte mit Optionen
  Widget _buildFileCard({
    required String fileName,
    required String folder,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          Icons.insert_drive_file,
          color: Colors.blue.shade600,
        ),
        title: Text(fileName),
        subtitle: Text(folder),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: onTap,
        ),
      ),
    );
  }

  /// Datei-Optionen-Dialog
  void _showFileOptions(String fileName, String folder) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              fileName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Teilen (WhatsApp/Email)'),
              onTap: () async {
                Navigator.pop(ctx);
                await _exchangeService.shareFile(fileName, folder: folder);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Löschen'),
              onTap: () async {
                Navigator.pop(ctx);
                await _exchangeService.deleteFile(fileName, folder: folder);
                setState(() {});
              },
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Abbrechen'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get placeholder => 'TODO';
}
