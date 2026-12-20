import 'package:flutter/foundation.dart';
import 'package:folder_scanner/features/domain/entities/scan_report.dart';

class ScanSession extends ChangeNotifier {
  ScanReport? _report;

  // Le dernier rapport de scan, ou null si aucun scan n'a eu lieu
  ScanReport? get report => _report;
  void setReport(ScanReport report) {
    _report = report;
    notifyListeners();
  }

  void clear() {
    _report = null;
    notifyListeners();
  }
}
