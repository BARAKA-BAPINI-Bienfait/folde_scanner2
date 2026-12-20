import 'package:folder_scanner/utils/result.dart';

abstract class FileSystemService {
  FutureResult<List<String>> listCandidateFolders({required String path});
  FutureResult<Set<String>> readRelativePaths({required String folderPath});
}
