import 'package:flutter_test/flutter_test.dart';
import 'package:folder_scanner/features/data/repositories/scan_repository_impl.dart';
import 'package:folder_scanner/features/data/services/file_system_service.dart';
import 'package:folder_scanner/features/domain/entities/scan_progress.dart';
import 'package:folder_scanner/features/domain/entities/scan_report.dart';
import 'package:folder_scanner/features/domain/entities/scan_result.dart';
import 'package:folder_scanner/features/domain/entities/signature.dart';
import 'package:folder_scanner/features/domain/entities/signature_entry.dart';
import 'package:folder_scanner/features/domain/entities/vulnerability.dart';
import 'package:folder_scanner/utils/exceptions.dart';
import 'package:folder_scanner/utils/result.dart';
import 'package:mocktail/mocktail.dart';

class MockFileSystemService extends Mock implements FileSystemService {}

void main() {
  late MockFileSystemService mockFileSystemService;
  late ScanRepositoryImpl scanRepositoryImpl;

  const root = "/test";

  // Les 10 chemins de FakeApache 2.4.49, et les 12 de la 2.4.51
  const apachePaths = [
    "bin",
    "bin/httpd.exe",
    "conf",
    "conf/httpd.conf",
    "modules",
    "modules/mod_ssl.so",
    "modules/mod_rewrite.so",
    "logs",
    "htdocs",
    "htdocs/index.html",
  ];
  const apacheFixedPaths = [
    ...apachePaths,
    "conf/security.conf",
    "modules/mod_security_fix.so",
  ];

  List<SignatureEntry> entriesOf(List<String> paths) => [
    for (final path in paths) SignatureEntry(path: path),
  ];

  final apache249 = Signature(
    id: 1,
    softwareName: "FakeApache",
    version: "2.4.49",
    entries: entriesOf(apachePaths),
    vulnerabilities: const [
      Vulnerability(cveId: "CVE-2021-41773", severity: Severity.critical),
    ],
  );
  final apache251 = Signature(
    id: 2,
    softwareName: "FakeApache",
    version: "2.4.51",
    entries: entriesOf(apacheFixedPaths),
  );
  final signatures = [apache249, apache251];

  // Les sous-dossiers du dossier scanné
  void stubFolders(List<String> folders) {
    when(() => mockFileSystemService.listCandidateFolders(path: root))
        .thenAnswer((_) async => Success<List<String>>(value: folders));
  }

  // Les chemins que contient un dossier
  void stubPaths(String folder, Iterable<String> paths) {
    when(() => mockFileSystemService.readRelativePaths(folderPath: folder))
        .thenAnswer((_) async => Success<Set<String>>(value: paths.toSet()));
  }

  Future<List<Result<ScanProgress>>> runScan() =>
      scanRepositoryImpl.scan(path: root, signatures: signatures).toList();

  ScanReport reportOf(List<Result<ScanProgress>> events) =>
      (events.last as Success<ScanProgress>).value!.report!;

  ScanProgress progressAt(List<Result<ScanProgress>> events, int index) =>
      (events[index] as Success<ScanProgress>).value!;

  setUpAll(() {
    registerFallbackValue("");
  });

  setUp(() {
    mockFileSystemService = MockFileSystemService();
    scanRepositoryImpl = ScanRepositoryImpl(
      fileSystemService: mockFileSystemService,
    );
  });

  group("scan", () {
    test("should emit the progress, then a final report", () async {
      stubFolders(["$root/Apache24", "$root/Documents"]);
      stubPaths("$root/Apache24", apachePaths);
      stubPaths("$root/Documents", ["notes.txt"]);

      final events = await runScan();

      // le total, un message par dossier, puis le rapport
      expect(events.length, 4);
      expect(progressAt(events, 0).total, 2);
      expect(progressAt(events, 1).currentFolder, "Apache24");
      expect(progressAt(events, 1).scanned, 0);
      expect(progressAt(events, 2).currentFolder, "Documents");
      expect(progressAt(events, 2).scanned, 1);
      expect(progressAt(events, 3).isDone, true);
      expect(progressAt(events, 3).scanned, 2);

      final report = reportOf(events);
      expect(report.scannedPath, root);
      expect(report.results.length, 1);
      expect(report.results.single.softwareName, "FakeApache");
      expect(report.results.single.version, "2.4.49");
      expect(report.results.single.status, ScanStatus.vulnerable);
      expect(report.results.single.matchPercent, 100);
      expect(report.results.single.foundPath, "$root/Apache24");
      expect(report.unknownCount, 1);
      expect(report.unreadablePaths, isEmpty);
    });

    test(
      "should choose the longest signature when two match at 100 %",
      () async {
        stubFolders(["$root/ApacheNouveau"]);
        stubPaths("$root/ApacheNouveau", apacheFixedPaths);

        final report = reportOf(await runScan());

        expect(report.results.length, 1);
        expect(report.results.single.version, "2.4.51");
        expect(report.results.single.status, ScanStatus.safe);
        expect(report.results.single.matchPercent, 100);
      },
    );

    test("should accept a folder exactly at the threshold", () async {
      stubFolders(["$root/ApacheAbime"]);
      stubPaths(
        "$root/ApacheAbime",
        apachePaths.where((path) => path != "modules/mod_rewrite.so"),
      );

      final report = reportOf(await runScan());

      expect(report.results.length, 1);
      expect(report.results.single.version, "2.4.49");
      expect(report.results.single.matchPercent, closeTo(90, 0.001));
      expect(report.results.single.status, ScanStatus.vulnerable);
    });

    test("should count as unknown a folder under the threshold", () async {
      stubFolders(["$root/Incomplet"]);
      stubPaths("$root/Incomplet", apachePaths.take(8));

      final report = reportOf(await runScan());

      expect(report.results, isEmpty);
      expect(report.unknownCount, 1);
    });

    test("should list unreadable folders and keep scanning", () async {
      stubFolders(["$root/Protege", "$root/Apache24"]);
      when(
        () => mockFileSystemService.readRelativePaths(
          folderPath: "$root/Protege",
        ),
      ).thenThrow(ScanException(reason: "refusé"));
      stubPaths("$root/Apache24", apachePaths);

      final report = reportOf(await runScan());

      expect(report.unreadablePaths, ["$root/Protege"]);
      expect(report.results.length, 1);
      expect(report.unknownCount, 0);
    });

    test("should return Error when the folder does not exist", () async {
      when(() => mockFileSystemService.listCandidateFolders(path: root))
          .thenThrow(ScanException(reason: "Le dossier n'existe pas : $root"));

      final events = await runScan();

      expect(events.length, 1);
      expect(events.single, isA<Error<ScanProgress>>());
      expect(
        (events.single as Error<ScanProgress>).reason,
        "Le dossier n'existe pas : $root",
      );
    });

    test("should stop analysing when the subscription is cancelled", () async {
      stubFolders(["$root/A", "$root/B", "$root/C"]);

      final events = await scanRepositoryImpl
          .scan(path: root, signatures: signatures)
          .take(2)
          .toList();

      expect(events.length, 2);
      verifyNever(
        () => mockFileSystemService.readRelativePaths(
          folderPath: any(named: "folderPath"),
        ),
      );
    });
  });
}
