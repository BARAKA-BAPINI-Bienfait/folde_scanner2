import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:folder_scanner/features/data/repositories/scan_repository_impl.dart';
import 'package:folder_scanner/features/data/repositories/signature_repository_impl.dart';
import 'package:folder_scanner/features/data/services/db_service.dart';
import 'package:folder_scanner/features/data/services/file_system_service.dart';
import 'package:folder_scanner/features/data/services/local/local_file_service.dart';
import 'package:folder_scanner/features/data/services/local_file_system_service.dart';
import 'package:folder_scanner/features/data/services/local_service.dart';
import 'package:folder_scanner/features/data/services/supabase/supabase_service.dart';
import 'package:folder_scanner/features/domain/repositories/scan_repository.dart';
import 'package:folder_scanner/features/domain/repositories/signature_repository.dart';
import 'package:folder_scanner/features/ui/core/app_navigation.dart';
import 'package:folder_scanner/features/ui/core/scan_session.dart';
import 'package:folder_scanner/features/ui/page/results/results_page_view_model.dart';
import 'package:folder_scanner/features/ui/page/scan/scan_page_view_model.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> initSl() async {
  final sl = GetIt.instance;
  await dotenv.load();
  final supabaseUrl = dotenv.get("supabase_url");
  final supabaseKey = dotenv.get("supabase_key");
  final supabase = await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseKey,
  );

  sl.registerSingleton<SupabaseClient>(supabase.client);

  // Services
  sl.registerSingleton<DbService>(SupabaseService(supabaseClient: sl()));
  sl.registerSingleton<LocalService>(LocalFileService());
  sl.registerSingleton<FileSystemService>(LocalFileSystemService());

  // Repositories
  sl.registerSingleton<SignatureRepository>(
    SignatureRepositoryImpl(dbService: sl(), localService: sl()),
  );
  sl.registerSingleton<ScanRepository>(
    ScanRepositoryImpl(fileSystemService: sl()),
  );

  // Session et navigation
  sl.registerSingleton<ScanSession>(ScanSession());
  sl.registerSingleton<AppNavigation>(AppNavigation());

  // ViewModels
  sl.registerSingleton<ScanPageViewModel>(
    ScanPageViewModel(
      signatureRepository: sl(),
      scanRepository: sl(),
      scanSession: sl(),
    ),
  );
  sl.registerSingleton<ResultsPageViewModel>(
    ResultsPageViewModel(scanSession: sl()),
  );
}
