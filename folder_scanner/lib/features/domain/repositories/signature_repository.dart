import 'package:folder_scanner/features/domain/entities/signature.dart';
import 'package:folder_scanner/utils/result.dart';

abstract class SignatureRepository {
  FutureResult<List<Signature>> readLocalSignatures();
  FutureResult<DateTime?> readLastSync();
  FutureResult<int> synchronize();
}
