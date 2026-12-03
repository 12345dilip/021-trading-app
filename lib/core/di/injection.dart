import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/services/mock_market_feed.dart';
import '../../data/repositories/market_repository_impl.dart';
import '../../data/repositories/watchlist_repository_impl.dart';

import '../../features/market/cubit/market_cubit.dart';
import '../../features/watchlist/cubit/watchlist_cubit.dart';

import '../../data/repositories/trading_repository_impl.dart';
import '../../features/trading/cubit/trading_cubit.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  final preferences = await SharedPreferences.getInstance();

  getIt.registerSingleton<SharedPreferences>(preferences);

  getIt.registerLazySingleton<MockMarketFeed>(
    () => MockMarketFeed()..initialize(),
  );

  getIt.registerLazySingleton<MarketRepositoryImpl>(
    () => MarketRepositoryImpl(getIt<MockMarketFeed>()),
  );

  getIt.registerLazySingleton<MarketCubit>(
    () => MarketCubit(getIt<MarketRepositoryImpl>()),
  );

  getIt.registerLazySingleton<WatchlistRepositoryImpl>(
    () => WatchlistRepositoryImpl(getIt<SharedPreferences>()),
  );

  getIt.registerFactory<WatchlistCubit>(
    () => WatchlistCubit(getIt<WatchlistRepositoryImpl>()),
  );

  getIt.registerLazySingleton<TradingRepositoryImpl>(
    () => TradingRepositoryImpl(getIt<SharedPreferences>()),
  );

  getIt.registerFactory<TradingCubit>(
    () => TradingCubit(getIt<TradingRepositoryImpl>()),
  );
}
