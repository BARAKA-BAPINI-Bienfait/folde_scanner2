import 'dart:convert';
import 'dart:io';

import 'package:folder_scanner/features/data/services/local/models/signature_local_model.dart';
import 'package:folder_scanner/features/data/services/local_service.dart';
import 'package:folder_scanner/features/domain/entities/signature.dart';
import 'package:folder_scanner/utils/exceptions.dart';
import 'package:folder_scanner/utils/result.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LocalFileService extends LocalService {
  static const _fileName = "signatures.json";

  Future<File> _file() async {
    final directory = await getApplicationSupportDirectory();
    await directory.create(recursive: true);
    return File(p.join(directory.path, _fileName));
  }

  // Contenu décodé du fichier, ou null s'il n'existe pas encore
  Future<Map<String, dynamic>?> _readContent() async {
    final file = await _file();
    if (!await file.exists()) return null;
    final text = await file.readAsString();
    return jsonDecode(text) as Map<String, dynamic>;
  }

  @override
  FutureResult<List<Signature>> readSignatures() async {
    try {
      final content = await _readContent();
      final signatures = <Signature>[];
      if (content != null) {
        for (final map in content["signatures"] as List<dynamic>) {
          signatures.add(
            SignatureLocalModel.fromMap(map: map as Map<String, dynamic>),
          );
        }
      }
      return Success<List<Signature>>(value: signatures);
    } catch (e) {
      throw LocalDataException(
        reason: "La copie locale des signatures est illisible",
      );
    }
  }

  @override
  FutureResult<DateTime?> readLastSync() async {
    try {
      final content = await _readContent();
      final lastSync = content?["last_sync"] as String?;
      return Success<DateTime?>(
        value: lastSync == null ? null : DateTime.parse(lastSync),
      );
    } catch (e) {
      throw LocalDataException(
        reason: "La copie locale des signatures est illisible",
      );
    }
  }

  @override
  FutureResult saveSignatures({
    required List<Signature> signatures,
    required DateTime lastSync,
  }) async {
    try {
      final content = {
        "last_sync": lastSync.toUtc().toIso8601String(),
        "signatures": [
          for (final signature in signatures)
            SignatureLocalModel.fromEntity(signature).toMap(),
        ],
      };
      final text = const JsonEncoder.withIndent("  ").convert(content);

      final file = await _file();
      final temp = File("${file.path}.tmp");
      await temp.writeAsString(text, flush: true);
      await temp.rename(file.path);
      return Success();
    } catch (e) {
      throw LocalDataException(
        reason: "Impossible d'enregistrer la copie locale des signatures",
      );
    }
  }
}
