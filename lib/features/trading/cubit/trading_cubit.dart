import 'package:decimal/decimal.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/order_model.dart';
import '../../../data/repositories/trading_repository_impl.dart';
import 'trading_state.dart';

class TradingCubit extends Cubit<TradingState> {
  final TradingRepositoryImpl _repository;

  TradingCubit(this._repository) : super(const TradingState());

  Future<void> loadTradingData() async {
    try {
      emit(state.copyWith(isLoading: true, clearError: true));

      final data = await _repository.getTradingData();

      emit(
        TradingState(
          walletBalance: data.walletBalance,
          holdings: data.holdings,
          orders: data.orders,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> submitOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
    required double currentLtp,
  }) async {
    if (state.isSubmitting) return;

    if (quantity <= 0) {
      emit(state.copyWith(errorMessage: 'Enter a valid quantity'));
      return;
    }

    if (!currentLtp.isFinite || currentLtp <= 0) {
      emit(state.copyWith(errorMessage: 'Invalid stock price'));
      return;
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearLastOrder: true,
      ),
    );

    try {
      final price = Decimal.parse(currentLtp.toStringAsFixed(2));

      final updated = await _repository.executeOrder(
        symbol: symbol,
        side: side,
        quantity: quantity,
        executionPrice: price.toStringAsFixed(2),
      );

      emit(
        TradingState(
          walletBalance: updated.walletBalance,
          holdings: updated.holdings,
          orders: updated.orders,
          lastExecutedOrder: updated.orders.first,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  void clearError() {
    emit(state.copyWith(clearError: true));
  }
}
