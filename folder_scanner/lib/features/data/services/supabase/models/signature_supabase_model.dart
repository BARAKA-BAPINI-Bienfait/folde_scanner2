import 'package:folder_scanner/features/data/services/supabase/models/signature_entry_supabase_model.dart';
import 'package:folder_scanner/features/data/services/supabase/models/vulnerability_supabase_model.dart';
import 'package:folder_scanner/features/domain/entities/signature.dart';

class SignatureSupabaseModel extends Signature {
  const SignatureSupabaseModel({
    super.id,
    super.softwareName,
    super.version,
    super.isActive,
    super.updatedAt,
    super.entries,
    super.vulnerabilities,
  });

  factory SignatureSupabaseModel.fromMap({required Map<String, dynamic> map}) {
    final versionMap = map["software_versions"] as Map<String, dynamic>;
    final softwareMap = versionMap["softwares"] as Map<String, dynamic>;
    final entriesList = map["signature_entries"] as List<dynamic>;
    final linksList = versionMap["version_vulnerabilities"] as List<dynamic>;

    return SignatureSupabaseModel(
      id: map["id"] as int,
      softwareName: softwareMap["name"] as String,
      version: versionMap["version"] as String,
      isActive: map["is_active"] as bool,
      updatedAt: DateTime.parse(map["updated_at"] as String),
      entries: [
        for (final entry in entriesList)
          SignatureEntrySupabaseModel.fromMap(
            map: entry as Map<String, dynamic>,
          ),
      ],
      vulnerabilities: [
        for (final link in linksList)
          VulnerabilitySupabaseModel.fromMap(
            map:
                (link as Map<String, dynamic>)["vulnerabilities"]
                    as Map<String, dynamic>,
          ),
      ],
    );
  }
}
