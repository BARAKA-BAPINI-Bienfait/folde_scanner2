import 'package:equatable/equatable.dart';
import 'package:folder_scanner/features/domain/entities/signature.dart';
import 'package:folder_scanner/features/domain/entities/vulnerability.dart';

enum ScanStatus { vulnerable, safe }

class ScanResult extends Equatable {
  final Signature signature;
  final String foundPath;
  final double matchPercent;

  const ScanResult({
    this.signature = const Signature(),
    this.foundPath = "",
    this.matchPercent = 0,
  });

  String get softwareName => signature.softwareName;
  String get version => signature.version;
  List<Vulnerability> get vulnerabilities => signature.vulnerabilities;

  ScanStatus get status =>
      signature.hasVulnerabilities ? ScanStatus.vulnerable : ScanStatus.safe;
  bool get isVulnerable => status == ScanStatus.vulnerable;

  // null pour un logiciel sain : aucune faille, donc aucune gravité
  Severity? get highestSeverity {
    if (vulnerabilities.isEmpty) return null;
    return vulnerabilities
        .map((v) => v.severity)
        .reduce((a, b) => a.index >= b.index ? a : b);
  }

  // Les failles de la plus grave à la moins grave
  List<Vulnerability> get sortedVulnerabilities {
    final sorted = [...vulnerabilities];
    sorted.sort((a, b) => b.severity.index.compareTo(a.severity.index));
    return sorted;
  }

  @override
  List<Object?> get props => [signature, foundPath];
}
