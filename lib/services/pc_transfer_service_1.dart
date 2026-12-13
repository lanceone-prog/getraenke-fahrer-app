import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:path_provider/path_provider.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
class PcTransferService {
  HttpServer? _server; String pin = ''; String url = '';
  String generatePin() { pin = (1000 + Random.secure().nextInt(9000)).toString(); return pin; }
  Future<String> start() async {
    generatePin(); final appDir = await getApplicationDocumentsDirectory(); final transferDir = Directory('${appDir.path}/pc_transfer'); if (!await transferDir.exists()) await transferDir.create(recursive: true);
    final router = Router();
    bool checkAuth(Request req) => req.headers['authorization'] == 'Basic ${base64Encode(utf8.encode('app:$pin'))}';
    Response unauthorized() => Response(401, headers: {'WWW-Authenticate': 'Basic realm="Meine App"'}, body: 'PIN erforderlich');
    router.get('/', (Request req) {
      if (!checkAuth(req)) return unauthorized();
      final files = transferDir.listSync().whereType<File>().toList(); String rows = '';
      for (var f in files) { final name = f.path.split(Platform.pathSeparator).last; rows += '<li><a href="/download/${Uri.encodeComponent(name)}">$name</a> - <a href="/delete/${Uri.encodeComponent(name)}">Loeschen</a></li>'; }
      if (rows.isEmpty) rows = '<li><i>Noch keine Dateien</i></li>';
      return Response.ok('<!DOCTYPE html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Meine App - PC Transfer</title><style>body{font-family:system-ui;padding:24px;max-width:700px;margin:auto}.box{border:1px solid #ddd;border-radius:12px;padding:16px;margin:16px 0}button{padding:10px 16px;border-radius:8px;border:0;background:#2563eb;color:#fff;font-size:16px}</style></head><body><h1>Meine App - Datei-Austausch mit Windows-PC</h1><p>PIN geschuetzt. Nur wer die PIN aus der App kennt, hat Zugriff.</p><div class="box"><h2>Dateien in der App</h2><ul>$rows</ul></div><div class="box"><h2>Upload zum Handy</h2><form method="POST" action="/upload" enctype="multipart/form-data"><input type="file" name="file" required><br><br><button>Hochladen</button></form></div></body></html>', headers: {'Content-Type': 'text/html; charset=utf-8'});
    });
    router.get('/download/<name>', (Request req, String name) async { if (!checkAuth(req)) return unauthorized(); final decoded = Uri.decodeComponent(name); final file = File('${transferDir.path}/$decoded'); if (!await file.exists()) return Response.notFound('Nicht gefunden'); return Response.ok(file.openRead(), headers: {'Content-Disposition': 'attachment; filename="$decoded"'}); });
    router.get('/delete/<name>', (Request req, String name) async { if (!checkAuth(req)) return unauthorized(); final file = File('${transferDir.path}/${Uri.decodeComponent(name)}'); if (await file.exists()) await file.delete(); return Response.movedPermanently('/'); });
    router.post('/upload', (Request req) async {
      if (!checkAuth(req)) return unauthorized();
      final bytes = await req.read().expand((e) => e).toList(); final text = latin1.decode(bytes, allowInvalid: true);
      final m = RegExp(r'filename="([^"]+)"').firstMatch(text); if (m == null) return Response(400, body: 'Keine Datei');
      final fileName = m.group(1)!.split(Platform.pathSeparator).last.split('/').last;
      int start = -1; for (int i = 0; i < bytes.length - 3; i++) { if (bytes[i] == 13 && bytes[i+1] == 10 && bytes[i+2] == 13 && bytes[i+3] == 10) { start = i + 4; break; } }
      if (start == -1) return Response(400, body: 'Upload-Fehler');
      final boundary = (req.headers['content-type'] ?? '').split('boundary=').last; final bBytes = utf8.encode('--$boundary'); int end = bytes.length;
      for (int i = bytes.length - bBytes.length - 10; i >= start; i--) { bool match = true; for (int j = 0; j < bBytes.length; j++) { if (bytes[i+j] != bBytes[j]) { match = false; break; } } if (match) { end = i - 2; break; } }
      await File('${transferDir.path}/$fileName').writeAsBytes(bytes.sublist(start, end)); return Response.movedPermanently('/');
    });
    final handler = Pipeline().addMiddleware(logRequests()).addHandler(router);
    _server = await shelf_io.serve(handler, InternetAddress.anyIPv4, 8080);
    final ip = await _getWifiIp(); url = 'http://$ip:8080'; return url;
  }
  Future<String> _getWifiIp() async { for (var iface in await NetworkInterface.list()) { for (var addr in iface.addresses) { if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) return addr.address; } } return 'localhost'; }
  Future<void> stop() async { await _server?.close(force: true); _server = null; }
  bool get isRunning => _server != null;
}
