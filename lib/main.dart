import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';

import 'features/market/cubit/market_cubit.dart';
import 'features/watchlist/cubit/watchlist_cubit.dart';
import 'features/watchlist/pages/watchlist_screen.dart';
import 'features/trading/cubit/trading_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupDependencies();

  runApp(const TradingApp());
}

class TradingApp extends StatelessWidget {
  const TradingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<MarketCubit>()..startMarket()),
        BlocProvider(create: (_) => getIt<WatchlistCubit>()..loadWatchlists()),
        BlocProvider(create: (_) => getIt<TradingCubit>()..loadTradingData()),
      ],
      child: MaterialApp(
        title: '021 Trading',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const WatchlistScreen(),
      ),
    );
  }
}
