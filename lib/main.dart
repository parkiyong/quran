import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'ui/app_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final rootDir = await _resolveAppDataDirectory();
  final deps = AppDependencies(rootDirectoryPath: rootDir);
  runApp(QuranApp(deps: deps));
}

Future<String> _resolveAppDataDirectory() async {
  try {
    final dir = await getApplicationSupportDirectory();
    return p.join(dir.path, 'quran_data');
  } catch (_) {
    final fallback = p.join(Directory.systemTemp.path, 'quran_data');
    Directory(fallback).createSync(recursive: true);
    return fallback;
  }
}
