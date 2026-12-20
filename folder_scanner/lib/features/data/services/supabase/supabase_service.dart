import 'package:flutter/foundation.dart';
import 'package:folder_scanner/features/data/services/db_service.dart';
import 'package:folder_scanner/features/data/services/supabase/models/signature_supabase_model.dart';
import 'package:folder_scanner/features/domain/entities/signature.dart';
import 'package:folder_scanner/utils/exceptions.dart';
import 'package:folder_scanner/utils/result.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService extends DbService {
  final SupabaseClient supabaseClient;

  SupabaseService({required this.supabaseClient});

  @override
  FutureResult<List<Signature>> readSignaturesUpdatedSince({
    DateTime? since,
  }) async {
    try {
      var query = supabaseClient.from("signatures").select('''
        id,
        is_active,
        updated_at,
        software_versions (
          version,
          softwares ( name ),
          version_vulnerabilities (
            vulnerabilities ( id, cve_id, severity, description )
          )
        ),
        signature_entries ( path, type )
      ''');

      if (since != null) {
        query = query.gt("updated_at", since.toUtc().toIso8601String());
      }

      //final responseList = await query.order("updated_at");
      final responseList = await query
          .order("updated_at")
          .timeout(const Duration(seconds: 20));

      final signatures = <Signature>[];
      for (final map in responseList) {
        signatures.add(SignatureSupabaseModel.fromMap(map: map));
      }
      return Success(value: signatures);
    } catch (e) {
      debugPrint("readSignaturesUpdatedSince : $e");
      throw ServerException(
        reason: "Impossible de lire les signatures sur le serveur",
      );
    }
  }
}
