import 'package:folder_scanner/features/data/services/local/models/signature_entry_local_model.dart';
import 'package:folder_scanner/features/data/services/local/models/vulnerability_local_model.dart';
import 'package:folder_scanner/features/domain/entities/signature.dart';

class SignatureLocalModel extends Signature {
  const SignatureLocalModel({
    super.id,
    super.softwareName,
    super.version,
    super.isActive,
    super.updatedAt,
    super.entries,
    super.vulnerabilities,
  });

  factory SignatureLocalModel.fromEntity(Signature signature) {
    return SignatureLocalModel(
      id: signature.id,
      softwareName: signature.softwareName,
      version: signature.version,
      isActive: signature.isActive,
      updatedAt: signature.updatedAt,
      entries: [
        for (final entry in signature.entries)
          SignatureEntryLocalModel.fromEntity(entry),
      ],
      vulnerabilities: [
        for (final vulnerability in signature.vulnerabilities)
          VulnerabilityLocalModel.fromEntity(vulnerability),
      ],
    );
  }

  factory SignatureLocalModel.fromMap({required Map<String, dynamic> map}) {
    final updatedAt = map["updated_at"] as String?;
    return SignatureLocalModel(
      id: map["id"] as int,
      softwareName: map["software"] as String,
      version: map["version"] as String,
      isActive: map["is_active"] as bool,
      updatedAt: updatedAt == null ? null : DateTime.parse(updatedAt),
      entries: [
        for (final entry in map["entries"] as List<dynamic>)
          SignatureEntryLocalModel.fromMap(map: entry as Map<String, dynamic>),
      ],
      vulnerabilities: [
        for (final vulnerability in map["vulnerabilities"] as List<dynamic>)
          VulnerabilityLocalModel.fromMap(
            map: vulnerability as Map<String, dynamic>,
          ),
      ],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "software": softwareName,
      "version": version,
      "is_active": isActive,
      "updated_at": updatedAt?.toUtc().toIso8601String(),
      "entries": [
        for (final entry in entries)
          SignatureEntryLocalModel.fromEntity(entry).toMap(),
      ],
      "vulnerabilities": [
        for (final vulnerability in vulnerabilities)
          VulnerabilityLocalModel.fromEntity(vulnerability).toMap(),
      ],
    };
  }
}
