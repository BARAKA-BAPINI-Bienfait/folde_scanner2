import 'package:folder_scanner/features/domain/entities/signature_entry.dart';

class SignatureEntrySupabaseModel extends SignatureEntry {
  const SignatureEntrySupabaseModel({super.path, super.type});

  factory SignatureEntrySupabaseModel.fromMap({
    required Map<String, dynamic> map,
  }) {
    return SignatureEntrySupabaseModel(
      path: map["path"] as String,
      type: EntryType.values.byName(map["type"] as String),
    );
  }
}
