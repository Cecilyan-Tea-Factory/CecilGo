// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:convert';
import 'dart:html' as html;

import 'package:flutter/services.dart';

/// Triggers a browser CSV file download for [fileName] and copies [csvContent]
/// to the clipboard when running on Flutter Web.
Future<String> exportCsvReport({
  required String fileName,
  required String csvContent,
}) async {
  await Clipboard.setData(ClipboardData(text: csvContent));
  try {
    final bytes = utf8.encode(csvContent);
    final blob = html.Blob([bytes], 'text/csv;charset=utf-8');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..download = fileName
      ..style.display = 'none';
    html.document.body?.children.add(anchor);
    anchor.click();
    anchor.remove();
    html.Url.revokeObjectUrl(url);
  } catch (_) {
    // Clipboard fallback already succeeded.
  }
  return fileName;
}
