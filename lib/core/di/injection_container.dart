import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/auth/repositories/auth_repository.dart';
import '../../features/auth/viewmodels/auth_viewmodel.dart';

import '../../features/item/models/item_model.dart';
import '../../features/item/models/recently_viewed_model.dart';
import '../../features/item/repositories/item_repository.dart';
import '../../features/item/viewmodels/item_viewmodel.dart';

import '../../features/order/repositories/order_repository.dart';
import '../../features/order/viewmodels/order_viewmodel.dart';

import '../../features/cart/repositories/cart_repository.dart';
import '../../features/cart/viewmodels/cart_viewmodel.dart';

import '../../features/preferences/viewmodels/preferences_viewmodel.dart';

import '../constants/hive_constants.dart';
import '../network/connectivity_service.dart';
import '../network/dio_client.dart';
import '../storage/token_storage.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // ==================== Hive ====================
  await Hive.initFlutter();

  if (!Hive.isAdapterRegistered(HiveConstants.itemModelTypeId)) {
    Hive.registerAdapter(ItemModelAdapter());
  }
  if (!Hive.isAdapterRegistered(HiveConstants.recentlyViewedModelTypeId)) {
    Hive.registerAdapter(RecentlyViewedModelAdapter());
  }

  final itemCacheBox = await Hive.openBox<ItemModel>(HiveConstants.itemCacheBox);
  final cartBox = await Hive.openBox<ItemModel>(HiveConstants.cartBox);
  final recentlyViewedBox = await Hive.openBox<RecentlyViewedModel>(HiveConstants.recentlyViewedBox);
  final preferencesBox = await Hive.openBox(HiveConstants.preferencesBox);

  sl.registerLazySingleton<Box<ItemModel>>(
    () => itemCacheBox,
    instanceName: HiveConstants.itemCacheBoxInstance,
  );
  sl.registerLazySingleton<Box<ItemModel>>(
    () => cartBox,
    instanceName: HiveConstants.cartBoxInstance,
  );
  sl.registerLazySingleton<Box<RecentlyViewedModel>>(() => recentlyViewedBox);
  sl.registerLazySingleton<Box>(() => preferencesBox);

  // ==================== Core ====================
  sl.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());
  sl.registerLazySingleton<TokenStorage>(() => TokenStorage(sl()));
  sl.registerLazySingleton<Dio>(() => DioClient.create(sl()));
  sl.registerLazySingleton<ConnectivityService>(() => ConnectivityService());

  // ==================== Auth (Model / Repository / ViewModel) ====================
  sl.registerLazySingleton(() => AuthRepository(dio: sl(), tokenStorage: sl()));
  sl.registerFactory(() => AuthViewModel(repository: sl()));

  // ==================== Item (Model / Repository / ViewModel) ====================
  sl.registerLazySingleton(() => ItemRepository(
        dio: sl(),
        cacheBox: sl<Box<ItemModel>>(instanceName: HiveConstants.itemCacheBoxInstance),
        recentlyViewedBox: sl(),
      ));
  sl.registerFactory(() => ItemViewModel(repository: sl(), connectivityService: sl()));

  // ==================== Order (Model / Repository / ViewModel) ====================
  sl.registerLazySingleton(() => OrderRepository(dio: sl()));
  sl.registerFactory(() => OrderViewModel(repository: sl()));

  // ==================== Cart (singleton - shared local state, Hive-backed) ====================
  sl.registerLazySingleton(
    () => CartRepository(cartBox: sl<Box<ItemModel>>(instanceName: HiveConstants.cartBoxInstance)),
  );
  sl.registerLazySingleton(() => CartViewModel(repository: sl()));

  // ==================== Preferences (singleton - shared local state) ====================
  sl.registerLazySingleton(() => PreferencesViewModel(box: sl<Box>()));
}
