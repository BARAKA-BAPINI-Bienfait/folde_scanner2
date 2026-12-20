import 'package:folder_scanner/features/domain/entities/signature_entry.dart';

class SignatureEntryLocalModel extends SignatureEntry {
  const SignatureEntryLocalModel({super.path, super.type});

  factory SignatureEntryLocalModel.fromEntity(SignatureEntry entry) {
    return SignatureEntryLocalModel(path: entry.path, type: entry.type);
  }

  factory SignatureEntryLocalModel.fromMap({
    required Map<String, dynamic> map,
  }) {
    return SignatureEntryLocalModel(
      path: map["path"] as String,
      type: EntryType.values.byName(map["type"] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {"path": path, "type": type.name};
  }
}
