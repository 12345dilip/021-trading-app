import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_021/data/models/stock_model.dart';

import '../../../data/repositories/market_repository_impl.dart';
import 'market_state.dart';

class MarketCubit extends Cubit<MarketState> {
  final MarketRepositoryImpl _repository;

  StreamSubscription? _subscription;

  MarketCubit(this._repository)
    : super(
        MarketState(
          stocks: {
            for (final stock in _repository.getAllStocks()) stock.symbol: stock,
          },
        ),
      );

  void startMarket() {
    _subscription ??= _repository.priceUpdates.listen((ticks) {
      if (ticks.isEmpty) return;

      // Apply all stock prices from this timer frame together. This keeps
      // the Cubit to one state emission per frame, even at 50-100 Hz.
      final updatedStocks = Map<String, StockModel>.of(state.stocks);

      for (final tick in ticks) {
        final currentStock = updatedStocks[tick.symbol];
        if (currentStock == null) continue;

        updatedStocks[tick.symbol] = currentStock.copyWith(
          previousPrice: currentStock.lastPrice,
          lastPrice: tick.price,
        );
      }

      emit(MarketState(stocks: Map.unmodifiable(updatedStocks)));
    });

    _repository.startMarket();
  }

  void changeTickRate(int ticksPerSecond) {
    _repository.updateTickRate(ticksPerSecond);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
