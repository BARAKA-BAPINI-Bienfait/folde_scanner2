class ServerException implements Exception {
  final String reason;

  ServerException({this.reason = ""});
}

class LocalDataException implements Exception {
  final String reason;

  LocalDataException({this.reason = ""});
}

class ScanException implements Exception {
  final String reason;

  ScanException({this.reason = ""});
}
