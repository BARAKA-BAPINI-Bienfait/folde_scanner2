import 'package:folder_scanner/features/data/services/db_service.dart';
import 'package:folder_scanner/features/data/services/local_service.dart';
import 'package:folder_scanner/features/domain/entities/signature.dart';
import 'package:folder_scanner/features/domain/repositories/signature_repository.dart';
import 'package:folder_scanner/utils/exceptions.dart';
import 'package:folder_scanner/utils/result.dart';

class SignatureRepositoryImpl extends SignatureRepository {
  final DbService dbService;
  final LocalService localService;

  SignatureRepositoryImpl({
    required this.dbService,
    required this.localService,
  });

  @override
  FutureResult<List<Signature>> readLocalSignatures() async {
    try {
      return await localService.readSignatures();
    } on LocalDataException catch (e) {
      return Error(reason: e.reason);
    }
  }

  @override
  FutureResult<DateTime?> readLastSync() async {
    try {
      return await localService.readLastSync();
    } on LocalDataException catch (e) {
      return Error(reason: e.reason);
    }
  }

  @override
  FutureResult<int> synchronize() async {
    try {
      // 1. Où en est la copie locale ?
      final lastSyncResult = await localService.readLastSync();
      final lastSync = (lastSyncResult as Success<DateTime?>).value;

      // 2. Qu'est-ce qui a changé sur le serveur depuis ?
      final remoteResult = await dbService.readSignaturesUpdatedSince(
        since: lastSync,
      );
      final received = (remoteResult as Success<List<Signature>>).value ?? [];
      if (received.isEmpty) return Success<int>(value: 0);

      // 3. Fusionner avec la copie locale (clé : id de la signature)
      final localResult = await localService.readSignatures();
      final local = (localResult as Success<List<Signature>>).value ?? [];
      final merged = {for (final s in local) s.id: s};
      for (final signature in received) {
        if (signature.isActive) {
          merged[signature.id] = signature;
        } else {
          merged.remove(signature.id);
        }
      }

      // 4. Nouvelle date : la plus récente reçue du serveur
      final dates = received.map((s) => s.updatedAt).whereType<DateTime>();
      final newLastSync = dates.isEmpty
          ? DateTime.now().toUtc()
          : dates.reduce((a, b) => a.isAfter(b) ? a : b);

      // 5. Écrire la nouvelle copie, en une seule fois
      await localService.saveSignatures(
        signatures: merged.values.toList(),
        lastSync: newLastSync,
      );
      return Success<int>(value: received.length);
    } on ServerException catch (e) {
      return Error(reason: e.reason);
    } on LocalDataException catch (e) {
      return Error(reason: e.reason);
    }
  }
}
