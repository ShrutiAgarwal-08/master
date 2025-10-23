// document_service.dart
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

enum DocSource { asset, network }

class DocumentService {
  DocumentService.asset(this.assetPath, {this.fileName = 'document.pdf'})
      : source = DocSource.asset, url = null;

  DocumentService.network(this.url, {this.fileName = 'document.pdf'})
      : source = DocSource.network, assetPath = null;

  final DocSource source;
  final String? assetPath; // e.g. 'assets/docs/sample_doc.pdf'
  final Uri? url;          // e.g. Uri.parse('https://api.example.com/doc/123')
  final String fileName;

  /// Returns a *real* file on disk (in temp dir) ready to open/share.
  Future<File> fetchToFile() async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');

    if (source == DocSource.asset) {
      final data = await rootBundle.load(assetPath!);
      await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
      return file;
    } else {
      final res = await http.get(url!/*, headers: {'Authorization': 'Bearer ...'}*/);
      if (res.statusCode != 200) {
        throw Exception('Download failed (${res.statusCode})');
      }
      await file.writeAsBytes(res.bodyBytes, flush: true);
      return file;
    }
  }
}
