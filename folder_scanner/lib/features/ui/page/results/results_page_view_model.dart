import 'package:flutter/foundation.dart';
import 'package:folder_scanner/features/domain/entities/scan_report.dart';
import 'package:folder_scanner/features/domain/entities/scan_result.dart';
import 'package:folder_scanner/features/ui/core/scan_session.dart';

enum ResultFilter { all, vulnerable, safe }

class ResultsPageViewModel extends ChangeNotifier {
  final ScanSession scanSession;

  ResultsPageViewModel({required this.scanSession}) {
    scanSession.addListener(_onNewReport);
  }

  ResultFilter filter = ResultFilter.all;
  ScanResult? _selected;

  //Le rapport
  ScanReport? get report => scanSession.report;
  bool get hasReport => report != null;
  bool get isEmpty => report != null && report!.results.isEmpty;

  //Les compteurs (cartes du haut et badge de la barre latérale)
  int get resultCount => report?.results.length ?? 0;
  int get vulnerableCount => report?.vulnerableCount ?? 0;
  int get safeCount => report?.safeCount ?? 0;
  int get unknownCount => report?.unknownCount ?? 0;
  int get unreadableCount => report?.unreadableCount ?? 0;
  bool get hasUnreadable => report?.hasUnreadable ?? false;
  List<String> get unreadablePaths => report?.unreadablePaths ?? const [];

  //La liste filtrée, vulnérables d'abord
  List<ScanResult> get visibleResults {
    final sorted = report?.sortedResults ?? const <ScanResult>[];
    switch (filter) {
      case ResultFilter.all:
        return sorted;
      case ResultFilter.vulnerable:
        return sorted.where((r) => r.isVulnerable).toList();
      case ResultFilter.safe:
        return sorted.where((r) => !r.isVulnerable).toList();
    }
  }

  //Le logiciel dont le détail est affichee
  ScanResult? get selectedResult {
    final visible = visibleResults;
    if (visible.isEmpty) return null;
    if (_selected != null && visible.contains(_selected)) return _selected;
    return visible.first;
  }

  void setFilter(ResultFilter newFilter) {
    filter = newFilter;
    notifyListeners();
  }

  void select(ScanResult result) {
    _selected = result;
    notifyListeners();
  }

  // Un nouveau scan vient de se terminer : on repart de zéro
  void _onNewReport() {
    filter = ResultFilter.all;
    _selected = null;
    notifyListeners();
  }
}
