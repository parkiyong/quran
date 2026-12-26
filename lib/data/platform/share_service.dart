import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../storage/quran_file_manager.dart';

class ShareService {
  ShareService(this._fileManager);

  final QuranFileManager _fileManager;

  Future<void> copyToClipboard(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  Future<void> shareText(String text, {String? subject}) =>
      SharePlus.instance.share(ShareParams(text: text, subject: subject));

  Future<String> sharePngImage(
    Uint8List pngBytes,
    String fileName, {
    String? caption,
  }) async {
    final filePath = p.join(_fileManager.tempDir, fileName);
    await File(filePath).writeAsBytes(pngBytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(filePath)], text: caption),
    );
    return filePath;
  }
}
