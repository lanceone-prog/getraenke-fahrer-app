import 'package:flutter/material.dart';
import '../services/cloud_storage_service.dart';
import 'data_exchange_screen.dart';

Future<void> openCloudAdministration(BuildContext context) async {
  if (!await requestAdminAccess(context) || !context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const CloudAdministrationScreen(),
  ));
}

Future<bool> requestAdminAccess(BuildContext context) async {
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Admin-Bereich'),
      content: const TextField(
        obscureText: true,
        decoration: InputDecoration(
          labelText: 'Admin-PIN (4 Ziffern)',
          hintText: '1234',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Abbrechen'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, '1234'),
          child: const Text('OK'),
        ),
      ],
    ),
  );
  return result == '1234';
}

class CloudAdministrationScreen extends StatefulWidget {
  const CloudAdministrationScreen({super.key});

  @override
  State<CloudAdministrationScreen> createState() =>
      _CloudAdministrationScreenState();
}

class _CloudAdministrationScreenState extends State<CloudAdministrationScreen> {
  final _cloudService = CloudStorageService();
  CloudStorageProvider? _selectedProvider;
  bool _isAuthenticating = false;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _initializeProviders();
  }

  void _initializeProviders() {
    // Registriere alle Cloud-Provider
    _cloudService.registerProvider(GoogleDriveProvider());
    _cloudService.registerProvider(GoogleCloudStorageProvider());
    _cloudService.registerProvider(DropboxProvider());
    _cloudService.registerProvider(OneDriveProvider());
    _cloudService.registerProvider(AWSS3Provider());

    _selectedProvider = _cloudService.activeProvider;
  }

  Future<void> _authenticateProvider(CloudStorageProvider provider) async {
    setState(() {
      _isAuthenticating = true;
      _statusMessage = null;
    });

    try {
      final success = await _cloudService.setActiveProvider(provider.name);
      if (success) {
        setState(() {
          _selectedProvider = provider;
          _statusMessage = '✅ ${provider.name} erfolgreich verbunden';
        });
      } else {
        setState(() {
          _statusMessage = '❌ Authentifizierung für ${provider.name} fehlgeschlagen';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Fehler: $e';
      });
    } finally {
      setState(() {
        _isAuthenticating = false;
      });
    }
  }

  Future<void> _disconnect() async {
    await _cloudService.logout();
    setState(() {
      _selectedProvider = null;
      _statusMessage = '✅ Verbindung beendet';
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Cloud-Verwaltung'),
          elevation: 0,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Verbundener Dienst',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_selectedProvider == null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          border: Border.all(color: Colors.amber),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info, color: Colors.amber.shade800),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Kein Cloud-Dienst verbunden',
                                style: TextStyle(
                                  color: Colors.amber.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          border: Border.all(color: Colors.green),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _selectedProvider!.icon,
                              color: Colors.green,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedProvider!.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                  const Text(
                                    'Verbunden',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!_isAuthenticating)
                              ElevatedButton.icon(
                                onPressed: _disconnect,
                                icon: const Icon(Icons.logout),
                                label: const Text('Trennen'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Verfügbare Cloud-Dienste',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ..._cloudService.providers.map((provider) {
              final isActive = _selectedProvider?.name == provider.name;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  color: isActive ? Colors.blue.shade50 : null,
                  child: ListTile(
                    leading: Icon(
                      provider.icon,
                      color: isActive ? Colors.blue : Colors.grey,
                      size: 28,
                    ),
                    title: Text(
                      provider.name,
                      style: TextStyle(
                        fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                        color: isActive ? Colors.blue : null,
                      ),
                    ),
                    subtitle: isActive ? const Text('Verbunden') : null,
                    trailing: _isAuthenticating && isActive
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : isActive
                            ? Icon(Icons.check_circle, color: Colors.green.shade700)
                            : ElevatedButton(
                                onPressed: _isAuthenticating
                                    ? null
                                    : () => _authenticateProvider(provider),
                                child: const Text('Verbinden'),
                              ),
                  ),
                ),
              );
            }).toList(),
            if (_statusMessage != null) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _statusMessage!.startsWith('✅')
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  border: Border.all(
                    color: _statusMessage!.startsWith('✅')
                        ? Colors.green
                        : Colors.red,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _statusMessage!,
                  style: TextStyle(
                    color: _statusMessage!.startsWith('✅')
                        ? Colors.green.shade800
                        : Colors.red.shade800,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tour-Backup & Restore',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Mit dieser Funktion können Sie Ihre Touren in der Cloud sichern und von verschiedenen Geräten abrufen.',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _selectedProvider == null
                            ? null
                            : () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Cloud-Backup wird noch entwickelt...'),
                                  ),
                                );
                              },
                        icon: const Icon(Icons.cloud_upload),
                        label: const Text('Touren als Backup hochladen'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _selectedProvider == null
                            ? null
                            : () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content:
                                        Text('Cloud-Restore wird noch entwickelt...'),
                                  ),
                                );
                              },
                        icon: const Icon(Icons.cloud_download),
                        label: const Text('Touren aus Backup wiederherstellen'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Datenaustausch mit Softdrink2000',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Upload/Download von Touren und Lieferscheinen mit dem Softdrink2000 System.',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => openDataExchange(context),
                        icon: const Icon(Icons.folder_open),
                        label: const Text('Datenaustausch-Manager'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}
