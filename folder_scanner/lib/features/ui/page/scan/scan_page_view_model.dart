import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:folder_scanner/features/domain/entities/scan_progress.dart';
import 'package:folder_scanner/features/domain/entities/signature.dart';
import 'package:folder_scanner/features/domain/repositories/scan_repository.dart';
import 'package:folder_scanner/features/domain/repositories/signature_repository.dart';
import 'package:folder_scanner/features/ui/core/scan_session.dart';
import 'package:folder_scanner/utils/result.dart';

enum SyncStatus { notInitialized, upToDate, localCopy }

class ScanPageViewModel extends ChangeNotifier {
  final SignatureRepository signatureRepository;
  final ScanRepository scanRepository;
  final ScanSession scanSession;

  ScanPageViewModel({
    required this.signatureRepository,
    required this.scanRepository,
    required this.scanSession,
  });

  // --- Signatures ---
  List<Signature> _signatures = [];
  DateTime? lastSync;
  bool isSyncing = false;
  String? syncError;
  bool _initialized = false;
  bool _syncErrorDismissed = false;
  int get signatureCount => _signatures.length;

  SyncStatus get syncStatus {
    if (_signatures.isEmpty) return SyncStatus.notInitialized;
    if (syncError != null) return SyncStatus.localCopy;
    return SyncStatus.upToDate;
  }

  bool get showSyncError =>
      syncError != null && !_syncErrorDismissed && _signatures.isNotEmpty;

  void dismissSyncError() {
    _syncErrorDismissed = true;
    notifyListeners();
  }

  // --- Scan ---
  String? selectedPath = Platform.isWindows ? r"C:\Program Files" : "/opt";
  bool isScanning = false;
  ScanProgress? progress;
  String? scanError;
  bool _cancelRequested = false;

  bool get canSync => !isSyncing && !isScanning;
  bool get canChangeFolder => !isScanning;
  bool get isCancelling => isScanning && _cancelRequested;
  bool get canScan =>
      !isScanning &&
      !isSyncing &&
      selectedPath != null &&
      _signatures.isNotEmpty;

  // Au démarrage : lire la copie locale, puis tenter une mise à jour (une seule fois)
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    await _loadLocal();
    await synchronize();
  }

  // Future<void> synchronize() async {
  //   if (!canSync) return;
  //   isSyncing = true;
  //   notifyListeners();

  //   final result = await signatureRepository.synchronize();
  //   if (result is Error<int>) {
  //     syncError = result.reason;
  //     _syncErrorDismissed = false;
  //   } else {
  //     syncError = null;
  //     await _loadLocal();
  //   }

  //   isSyncing = false;
  //   notifyListeners();
  // }

  Future<void> synchronize() async {
    if (!canSync) return;
    isSyncing = true;
    notifyListeners();

    try {
      final result = await signatureRepository.synchronize();
      if (result is Error<int>) {
        syncError = result.reason;
        _syncErrorDismissed = false;
      } else {
        syncError = null;
        await _loadLocal();
      }
    } catch (e) {
      debugPrint("synchronize : $e");
      syncError = "Erreur inattendue pendant la synchronisation";
      _syncErrorDismissed = false;
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }

  void selectFolder(String path) {
    if (!canChangeFolder) return;
    selectedPath = path;
    scanError = null;
    notifyListeners();
  }

  void clearFolder() {
    if (!canChangeFolder) return;
    selectedPath = null;
    notifyListeners();
  }

  // Renvoie true si le scan est allé au bout et que le rapport est prêt
  Future<bool> startScan() async {
    final path = selectedPath;

    if (!canScan || path == null) return false;

    isScanning = true;
    scanError = null;
    progress = const ScanProgress();
    _cancelRequested = false;
    notifyListeners();

    var completed = false;
    try {
      final stream = scanRepository.scan(path: path, signatures: _signatures);
      await for (final event in stream) {
        if (_cancelRequested) break;
        if (event is Error<ScanProgress>) {
          scanError = event.reason;
          break;
        }
        final current = (event as Success<ScanProgress>).value!;
        final report = current.report;
        if (report != null) {
          scanSession.setReport(report);
          completed = true;
        } else {
          progress = current;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint("startScan : $e");
      scanError = "Erreur inattendue pendant l'analyse";
    } finally {
      isScanning = false;
      progress = null;
      notifyListeners();
    }
    return completed;
  }

  //   var completed = false;
  //   final stream = scanRepository.scan(path: path, signatures: _signatures);
  //   await for (final event in stream) {
  //     if (_cancelRequested) break;
  //     if (event is Error<ScanProgress>) {
  //       scanError = event.reason;
  //       break;
  //     }
  //     final current = (event as Success<ScanProgress>).value!;
  //     final report = current.report;
  //     if (report != null) {
  //       scanSession.setReport(report);
  //       completed = true;
  //     } else {
  //       progress = current;
  //       notifyListeners();
  //     }
  //   }

  //   isScanning = false;
  //   progress = null;
  //   notifyListeners();
  //   return completed;
  // }

  void cancelScan() {
    if (!isScanning) return;
    _cancelRequested = true;
    notifyListeners();
  }

  Future<void> _loadLocal() async {
    final signaturesResult = await signatureRepository.readLocalSignatures();
    if (signaturesResult is Success<List<Signature>>) {
      _signatures = signaturesResult.value ?? [];
    }
    final lastSyncResult = await signatureRepository.readLastSync();
    if (lastSyncResult is Success<DateTime?>) {
      lastSync = lastSyncResult.value;
    }
    notifyListeners();
  }
}
