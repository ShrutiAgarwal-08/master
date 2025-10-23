import 'dart:io';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

String _mimeFromName(String name) {
  final ext = name.split('.').last.toLowerCase();
  switch (ext) {
    case 'pdf': return 'application/pdf';
    case 'doc': return 'application/msword';
    case 'docx': return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    case 'xls': return 'application/vnd.ms-excel';
    case 'xlsx': return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
    default: return 'application/octet-stream';
  }
}

Future<void> openFile(File file) => OpenFilex.open(file.path);

Future<void> shareFile(File file, {String? filename, String? message}) async {
  final name = filename ?? file.uri.pathSegments.last;
  final mime = _mimeFromName(name);
  final x = XFile(file.path, name: name, mimeType: mime);
  await Share.shareXFiles([x], text: message);
}
