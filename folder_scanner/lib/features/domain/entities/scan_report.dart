import 'package:equatable/equatable.dart';
import 'package:folder_scanner/features/domain/entities/scan_result.dart';

class ScanReport extends Equatable {
  final String scannedPath;
  final DateTime? scannedAt;
  final List<ScanResult> results;
  final int unknownCount;
  final List<String> unreadablePaths;

  const ScanReport({
    this.scannedPath = "",
    this.scannedAt,
    this.results = const [],
    this.unknownCount = 0,
    this.unreadablePaths = const [],
  });

  int get vulnerableCount => results.where((r) => r.isVulnerable).length;
  int get safeCount => results.length - vulnerableCount;
  int get unreadableCount => unreadablePaths.length;
  bool get hasUnreadable => unreadablePaths.isNotEmpty;

  // Vulnérables d'abord, du plus grave au moins grave ; les sains à la fin
  List<ScanResult> get sortedResults {
    final sorted = [...results];
    sorted.sort((a, b) {
      final severityA = a.highestSeverity?.index ?? -1;
      final severityB = b.highestSeverity?.index ?? -1;
      return severityB.compareTo(severityA);
    });
    return sorted;
  }

  @override
  List<Object?> get props => [
    scannedPath,
    scannedAt,
    results,
    unknownCount,
    unreadablePaths,
  ];
}
