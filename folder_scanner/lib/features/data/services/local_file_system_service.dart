import 'dart:io';

import 'package:folder_scanner/features/data/services/file_system_service.dart';
import 'package:folder_scanner/utils/exceptions.dart';
import 'package:folder_scanner/utils/result.dart';
import 'package:path/path.dart' as p;

class LocalFileSystemService extends FileSystemService {
  @override
  FutureResult<List<String>> listCandidateFolders({
    required String path,
  }) async {
    final directory = Directory(path);
    if (!await directory.exists()) {
      throw ScanException(reason: "Le dossier n'existe pas : $path");
    }
    try {
      final folders = <String>[];
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is Directory) folders.add(entity.path);
      }
      folders.sort();
      return Success<List<String>>(value: folders);
    } catch (e) {
      throw ScanException(reason: "Impossible de lire le dossier : $path");
    }
  }

  @override
  FutureResult<Set<String>> readRelativePaths({
    required String folderPath,
  }) async {
    try {
      final directory = Directory(folderPath);

      // Le dossier lui-même doit être lisible (sinon : exception)
      await directory.list().isEmpty;

      // Ses sous-dossiers protégés sont ignorés au lieu de tout arrêter
      final stream = directory
          .list(recursive: true, followLinks: false)
          .handleError((Object e) {}, test: (e) => e is FileSystemException);

      final paths = <String>{};
      await for (final entity in stream) {
        final relative = p.relative(entity.path, from: folderPath);
        paths.add(p.posix.joinAll(p.split(relative)));
      }
      return Success<Set<String>>(value: paths);
    } catch (e) {
      throw ScanException(
        reason: "Impossible de lire le dossier : $folderPath",
      );
    }
  }
}
