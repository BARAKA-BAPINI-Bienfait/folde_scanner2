import 'package:flutter_test/flutter_test.dart';
import 'package:folder_scanner/features/data/repositories/signature_repository_impl.dart';
import 'package:folder_scanner/features/data/services/db_service.dart';
import 'package:folder_scanner/features/data/services/local_service.dart';
import 'package:folder_scanner/features/domain/entities/signature.dart';
import 'package:folder_scanner/utils/exceptions.dart';
import 'package:folder_scanner/utils/result.dart';
import 'package:mocktail/mocktail.dart';

class MockDbService extends Mock implements DbService {}

class MockLocalService extends Mock implements LocalService {}

void main() {
  late MockDbService mockDbService;
  late MockLocalService mockLocalService;
  late SignatureRepositoryImpl signatureRepositoryImpl;

  List<Signature>? savedSignatures;
  DateTime? savedLastSync;

  final day1 = DateTime.utc(2026, 12, 10);
  final day2 = DateTime.utc(2026, 12, 15);
  final apache249 = Signature(
    id: 1,
    softwareName: "FakeApache",
    version: "2.4.49",
    updatedAt: day1,
  );
  final nginx118 = Signature(
    id: 2,
    softwareName: "FakeNginx",
    version: "1.18",
    updatedAt: day2,
  );

  void stubLocal({DateTime? lastSync, List<Signature> signatures = const []}) {
    when(() => mockLocalService.readLastSync())
        .thenAnswer((_) async => Success<DateTime?>(value: lastSync));
    when(() => mockLocalService.readSignatures())
        .thenAnswer((_) async => Success<List<Signature>>(value: signatures));
  }

  // Supabase renvoie ces signatures (modifiées après [since])
  void stubRemote({DateTime? since, required List<Signature> signatures}) {
    when(() => mockDbService.readSignaturesUpdatedSince(since: since))
        .thenAnswer((_) async => Success<List<Signature>>(value: signatures));
  }

  void stubSave() {
    when(
      () => mockLocalService.saveSignatures(
        signatures: any(named: "signatures"),
        lastSync: any(named: "lastSync"),
      ),
    ).thenAnswer((invocation) async {
      savedSignatures =
          invocation.namedArguments[#signatures] as List<Signature>;
      savedLastSync = invocation.namedArguments[#lastSync] as DateTime;
      return Success();
    });
  }

  setUpAll(() {
    registerFallbackValue(<Signature>[]);
    registerFallbackValue(DateTime.utc(2026));
  });

  setUp(() {
    mockDbService = MockDbService();
    mockLocalService = MockLocalService();
    signatureRepositoryImpl = SignatureRepositoryImpl(
      dbService: mockDbService,
      localService: mockLocalService,
    );
    savedSignatures = null;
    savedLastSync = null;
  });

  group("readLocalSignatures", () {
    test("should return Success", () async {
      when(
        () => mockLocalService.readSignatures(),
      ).thenAnswer((_) async => Success<List<Signature>>(value: [apache249]));
      final result = await signatureRepositoryImpl.readLocalSignatures();
      expect(result, Success<List<Signature>>(value: [apache249]));
    });

    test("should return Error", () async {
      when(() => mockLocalService.readSignatures())
          .thenThrow(LocalDataException(reason: "illisible"));
      final result = await signatureRepositoryImpl.readLocalSignatures();
      expect(result, Error<List<Signature>>(reason: "illisible"));
    });
  });

  group("readLastSync", () {
    test("should return Success with the date", () async {
      when(() => mockLocalService.readLastSync())
          .thenAnswer((_) async => Success<DateTime?>(value: day1));
      final result = await signatureRepositoryImpl.readLastSync();
      expect(result, Success<DateTime?>(value: day1));
    });

    test("should return Success with null on first launch", () async {
      when(() => mockLocalService.readLastSync())
          .thenAnswer((_) async => Success<DateTime?>(value: null));
      final result = await signatureRepositoryImpl.readLastSync();
      expect(result, Success<DateTime?>(value: null));
    });

    test("should return Error", () async {
      when(() => mockLocalService.readLastSync())
          .thenThrow(LocalDataException(reason: "illisible"));
      final result = await signatureRepositoryImpl.readLastSync();
      expect(result, Error<DateTime?>(reason: "illisible"));
    });
  });

  group("synchronize", () {
    test(
      "should return Success(0) and write nothing when nothing is new",
      () async {
        stubLocal(lastSync: day1);
        stubRemote(since: day1, signatures: []);
        final result = await signatureRepositoryImpl.synchronize();
        expect(result, Success<int>(value: 0));
        verifyNever(
          () => mockLocalService.saveSignatures(
            signatures: any(named: "signatures"),
            lastSync: any(named: "lastSync"),
          ),
        );
      },
    );

    test("should download everything on first launch", () async {
      stubLocal(lastSync: null);
      stubRemote(since: null, signatures: [apache249, nginx118]);
      stubSave();
      final result = await signatureRepositoryImpl.synchronize();
      expect(result, Success<int>(value: 2));
      expect(savedSignatures, [apache249, nginx118]);
      // la nouvelle date est la plus récente reçue de Supabase
      expect(savedLastSync, day2);
    });

    test("should replace a modified signature", () async {
      final modified = Signature(
        id: 1,
        softwareName: "FakeApache",
        version: "2.4.50",
        updatedAt: day2,
      );
      stubLocal(lastSync: day1, signatures: [apache249]);
      stubRemote(since: day1, signatures: [modified]);
      stubSave();
      final result = await signatureRepositoryImpl.synchronize();
      expect(result, Success<int>(value: 1));
      expect(savedSignatures!.length, 1);
      expect(savedSignatures!.single.version, "2.4.50");
    });

    test("should remove an inactive signature from the local copy", () async {
      final deactivated = Signature(
        id: 2,
        softwareName: "FakeNginx",
        version: "1.18",
        isActive: false,
        updatedAt: day2,
      );
      stubLocal(lastSync: day1, signatures: [apache249, nginx118]);
      stubRemote(since: day1, signatures: [deactivated]);
      stubSave();
      final result = await signatureRepositoryImpl.synchronize();
      expect(result, Success<int>(value: 1));
      expect(savedSignatures, [apache249]);
    });

    test(
      "should return Error and write nothing when the server fails",
      () async {
        stubLocal(lastSync: day1);
        when(() => mockDbService.readSignaturesUpdatedSince(since: day1))
            .thenThrow(ServerException(reason: "serveur"));
        final result = await signatureRepositoryImpl.synchronize();
        expect(result, Error<int>(reason: "serveur"));
        verifyNever(
          () => mockLocalService.saveSignatures(
            signatures: any(named: "signatures"),
            lastSync: any(named: "lastSync"),
          ),
        );
      },
    );

    test("should return Error when the local copy is unreadable", () async {
      when(() => mockLocalService.readLastSync())
          .thenThrow(LocalDataException(reason: "illisible"));
      final result = await signatureRepositoryImpl.synchronize();
      expect(result, Error<int>(reason: "illisible"));
    });

    test("should return Error when the writing fails", () async {
      stubLocal(lastSync: null);
      stubRemote(since: null, signatures: [apache249]);
      when(
        () => mockLocalService.saveSignatures(
          signatures: any(named: "signatures"),
          lastSync: any(named: "lastSync"),
        ),
      ).thenThrow(LocalDataException(reason: "écriture"));
      final result = await signatureRepositoryImpl.synchronize();
      expect(result, Error<int>(reason: "écriture"));
    });
  });
}
