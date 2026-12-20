import 'package:folder_scanner/features/domain/entities/signature.dart';
import 'package:folder_scanner/utils/result.dart';

abstract class DbService {
  FutureResult<List<Signature>> readSignaturesUpdatedSince({DateTime? since});
}
