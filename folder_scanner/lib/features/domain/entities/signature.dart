import 'package:equatable/equatable.dart';
import 'package:folder_scanner/features/domain/entities/signature_entry.dart';
import 'package:folder_scanner/features/domain/entities/vulnerability.dart';

class Signature extends Equatable {
  final int id;
  final String softwareName;
  final String version;
  final bool isActive;
  final DateTime? updatedAt;
  final List<SignatureEntry> entries;
  final List<Vulnerability> vulnerabilities;

  const Signature({
    this.id = 0,
    this.softwareName = "",
    this.version = "",
    this.isActive = true,
    this.updatedAt,
    this.entries = const [],
    this.vulnerabilities = const [],
  });

  bool get hasVulnerabilities => vulnerabilities.isNotEmpty;

  // Pourcentage (0 à 100) des chemins de la signature retrouvés dans [foundPaths]
  double matchPercent(Set<String> foundPaths) {
    if (entries.isEmpty) return 0;
    final found = entries.where((e) => foundPaths.contains(e.path)).length;
    return found / entries.length * 100;
  }

  @override
  List<Object?> get props => [id];
}
