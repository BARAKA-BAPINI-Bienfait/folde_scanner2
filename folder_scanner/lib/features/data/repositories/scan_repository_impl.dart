import 'package:folder_scanner/features/data/services/file_system_service.dart';
import 'package:folder_scanner/features/domain/entities/scan_progress.dart';
import 'package:folder_scanner/features/domain/entities/scan_report.dart';
import 'package:folder_scanner/features/domain/entities/scan_result.dart';
import 'package:folder_scanner/features/domain/entities/signature.dart';
import 'package:folder_scanner/features/domain/repositories/scan_repository.dart';
import 'package:folder_scanner/utils/exceptions.dart';
import 'package:folder_scanner/utils/result.dart';
import 'package:path/path.dart' as p;

class ScanRepositoryImpl extends ScanRepository {
  // Pourcentage minimal de chemins retrouvés pour reconnaître un logiciel
  static const double matchThreshold = 90;

  final FileSystemService fileSystemService;

  ScanRepositoryImpl({required this.fileSystemService});

  @override
  Stream<Result<ScanProgress>> scan({
    required String path,
    required List<Signature> signatures,
  }) async* {
    // 1. Lister les dossiers candidats
    var candidates = <String>[];
    try {
      final listing = await fileSystemService.listCandidateFolders(path: path);
      candidates = (listing as Success<List<String>>).value ?? [];
    } on ScanException catch (e) {
      yield Error(reason: e.reason);
      return;
    }

    final total = candidates.length;
    final results = <ScanResult>[];
    final unreadable = <String>[];
    var unknownCount = 0;

    yield Success(value: ScanProgress(total: total));

    // 2. Analyser les candidats, un par un
    for (var i = 0; i < total; i++) {
      final folder = candidates[i];
      yield Success(
        value: ScanProgress(
          scanned: i,
          total: total,
          currentFolder: p.basename(folder),
        ),
      );

      try {
        final reading = await fileSystemService.readRelativePaths(
          folderPath: folder,
        );
        final foundPaths = (reading as Success<Set<String>>).value ?? {};
        final match = _bestMatch(foundPaths, signatures);
        if (match == null) {
          unknownCount++;
        } else {
          results.add(
            ScanResult(
              signature: match.signature,
              foundPath: folder,
              matchPercent: match.percent,
            ),
          );
        }
      } on ScanException {
        unreadable.add(folder);
      }
    }

    // 3. Dernier événement : le rapport complet
    yield Success(
      value: ScanProgress(
        scanned: total,
        total: total,
        report: ScanReport(
          scannedPath: path,
          scannedAt: DateTime.now(),
          results: results,
          unknownCount: unknownCount,
          unreadablePaths: unreadable,
        ),
      ),
    );
  }

  // La signature qui correspond le mieux, ou null si aucune n'atteint le seuil
  ({Signature signature, double percent})? _bestMatch(
    Set<String> foundPaths,
    List<Signature> signatures,
  ) {
    Signature? best;
    var bestPercent = 0.0;
    for (final signature in signatures) {
      final percent = signature.matchPercent(foundPaths);
      if (percent < matchThreshold) continue;
      final isBetter =
          best == null ||
          percent > bestPercent ||
          (percent == bestPercent &&
              signature.entries.length > best.entries.length);
      if (isBetter) {
        best = signature;
        bestPercent = percent;
      }
    }
    return best == null ? null : (signature: best, percent: bestPercent);
  }
}
