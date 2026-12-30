import 'dart:io';

import 'package:flutter/services.dart';

/// Writes [csvContent] to the platform temp directory as [fileName] and copies
/// it to the clipboard as a quick-share fallback on Android/iOS.
Future<String> exportCsvReport({
  required String fileName,
  required String csvContent,
}) async {
  await Clipboard.setData(ClipboardData(text: csvContent));
  try {
    final file = File('${Directory.systemTemp.path}/$fileName');
    await file.writeAsString(csvContent, flush: true);
    return file.path;
  } catch (_) {
    return fileName;
  }
}
