import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_driver/driver_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/app.dart';
import 'package:quran/main.dart' show resolveAppDataDirectory;
import 'package:quran/ui/app_scope.dart';

final GlobalKey _rootBoundaryKey = GlobalKey();

Future<void> main() async {
  late final String resolvedRootDir;
  late final AppDependencies deps;
  enableFlutterDriverExtension(
    handler: (payload) async {
      if (payload == 'info') {
        return jsonEncode({
          'rootDir': resolvedRootDir,
          'env': Platform.environment['QURAN_DATA_DIR'],
          'mushaf': deps.settingsStore.settings.mushafType.id,
          'ready': deps.downloadStore.isMushafBundleReady(
            deps.settingsStore.settings.mushafType,
          ),
        });
      }
      if (payload == 'screenshot') {
        final boundary = _rootBoundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
        if (boundary == null) {
          throw StateError('Root RepaintBoundary is not mounted.');
        }
        final image = await boundary.toImage(pixelRatio: 1.5);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData == null) {
          throw StateError('Failed to encode screenshot PNG.');
        }
        return base64Encode(byteData.buffer.asUint8List());
      }
      return '';
    },
  );
  resolvedRootDir = await resolveAppDataDirectory();
  deps = AppDependencies(rootDirectoryPath: resolvedRootDir);
  runApp(
    RepaintBoundary(
      key: _rootBoundaryKey,
      child: QuranApp(deps: deps),
    ),
  );
}
