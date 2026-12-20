import 'package:equatable/equatable.dart';

enum EntryType { file, folder }

class SignatureEntry extends Equatable {
  // Chemin relatif au dossier du logiciel, séparateur "/", sans "/" au début
  final String path;
  final EntryType type;

  const SignatureEntry({this.path = "", this.type = EntryType.file});

  @override
  List<Object?> get props => [path, type];
}
