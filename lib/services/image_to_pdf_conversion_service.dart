import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:image/image.dart' as img;

Future<String> saveImageLocally(File image) async {
  final directory = await getApplicationDocumentsDirectory();
  log("Path: ${directory.path}");
  final newPath =
      '${directory.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
  await image.copy(newPath);
  return newPath;
}

Future<File> mergeImagesToPdf(List<File> images, String username) async {
  final pdf = pw.Document();
  int smallFilesCount = 0;
  //as it is image
  // for (var img in images) {
  //   final imageBytes = await img.readAsBytes();
  //   final image = pw.MemoryImage(imageBytes);
  //
  //   pdf.addPage(
  //     pw.Page(
  //       build: (pw.Context context) => pw.Center(
  //         child: pw.Image(image, fit: pw.BoxFit.contain),
  //       ),
  //     ),
  //   );
  // }

  //compress every image
  // for (var imgFile in images) {
  //   final imageBytes = await imgFile.readAsBytes();
  //
  //   // Decode the image
  //   img.Image? decoded = img.decodeImage(imageBytes);
  //   if (decoded != null) {
  //     // Resize (example: max width = 800px, preserving aspect ratio)
  //     img.Image resized = img.copyResize(decoded, width: 900);
  //
  //     // Re-encode as JPEG with compression
  //     final compressedBytes = img.encodeJpg(resized, quality: 80);
  //
  //     final image = pw.MemoryImage(compressedBytes);
  //
  //     pdf.addPage(
  //       pw.Page(
  //         build: (pw.Context context) => pw.Center(
  //           child: pw.Image(image, fit: pw.BoxFit.contain),
  //         ),
  //       ),
  //     );
  //   }
  // }

  for (var imgFile in images) {
    final imageBytes = await imgFile.readAsBytes();

    // Check file size in KB
    final sizeInKB = imageBytes.lengthInBytes / 1024;
log('$sizeInKB');
    img.Image? decoded = img.decodeImage(imageBytes);
    if (decoded != null) {
      final Uint8List finalBytes;

      if (sizeInKB < 50) {
        // If < 10 KB → use original bytes
        smallFilesCount++;
        finalBytes = Uint8List.fromList(imageBytes);
      } else {
        // Resize & compress
        img.Image resized = img.copyResize(decoded, width: 900);
        finalBytes = Uint8List.fromList(img.encodeJpg(resized, quality: 80));
      }
      final image = pw.MemoryImage(finalBytes);

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) =>
              pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
        ),
      );
    }
  }

  log('Small files: $smallFilesCount');
  final directory = await getApplicationDocumentsDirectory();
  log("Path: ${directory.path}");
  final pdfPath = '${directory.path}/${username}_merged.pdf';
  final pdfFile = File(pdfPath);
  await pdfFile.writeAsBytes(await pdf.save());
  return pdfFile;
}
