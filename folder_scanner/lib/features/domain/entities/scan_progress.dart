import 'package:equatable/equatable.dart';
import 'package:folder_scanner/features/domain/entities/scan_report.dart';

class ScanProgress extends Equatable {
  final int scanned;
  final int total;
  final String currentFolder;
  final ScanReport? report;

  const ScanProgress({
    this.scanned = 0,
    this.total = 0,
    this.currentFolder = "",
    this.report,
  });

  bool get isDone => report != null;
  double get fraction => total == 0 ? 0 : scanned / total;

  @override
  List<Object?> get props => [scanned, total, currentFolder, report];
}
