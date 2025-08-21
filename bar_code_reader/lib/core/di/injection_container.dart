import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../../data/repositories/product_repository_impl.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/get_product_info.dart';
import '../../presentation/blocs/barcode_scanner/barcode_scanner_bloc.dart';
import '../../presentation/blocs/product/product_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // BLoCs
  sl.registerFactory(() => BarcodeScannerBloc());
  sl.registerFactory(() => ProductBloc(getProductInfo: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetProductInfo(sl()));

  // Repository
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(httpClient: sl()),
  );

  // External
  sl.registerLazySingleton(() => http.Client());
}
