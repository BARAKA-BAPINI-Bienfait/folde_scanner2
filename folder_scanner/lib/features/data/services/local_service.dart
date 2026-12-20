import 'package:folder_scanner/features/domain/entities/signature.dart';
import 'package:folder_scanner/utils/result.dart';

abstract class LocalService {
  FutureResult<List<Signature>> readSignatures();
  FutureResult<DateTime?> readLastSync();
  FutureResult saveSignatures({
    required List<Signature> signatures,
    required DateTime lastSync,
  });
}
