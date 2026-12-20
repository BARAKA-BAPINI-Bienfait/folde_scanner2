import 'package:folder_scanner/features/domain/entities/scan_progress.dart';
import 'package:folder_scanner/features/domain/entities/signature.dart';
import 'package:folder_scanner/utils/result.dart';

abstract class ScanRepository {
  Stream<Result<ScanProgress>> scan({
    required String path,
    required List<Signature> signatures,
  });
}
