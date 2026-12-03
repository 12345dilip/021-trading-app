import 'package:equatable/equatable.dart';

import '../../../data/models/holding_model.dart';
import '../../../data/models/order_model.dart';

class TradingState extends Equatable {
  final String walletBalance;
  final List<HoldingModel> holdings;
  final List<OrderModel> orders;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final OrderModel? lastExecutedOrder;

  const TradingState({
    this.walletBalance = '0.00',
    this.holdings = const [],
    this.orders = const [],
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.lastExecutedOrder,
  });

  TradingState copyWith({
    String? walletBalance,
    List<HoldingModel>? holdings,
    List<OrderModel>? orders,
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    OrderModel? lastExecutedOrder,
    bool clearError = false,
    bool clearLastOrder = false,
  }) {
    return TradingState(
      walletBalance: walletBalance ?? this.walletBalance,
      holdings: holdings ?? this.holdings,
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      lastExecutedOrder: clearLastOrder
          ? null
          : lastExecutedOrder ?? this.lastExecutedOrder,
    );
  }

  @override
  List<Object?> get props => [
    walletBalance,
    holdings,
    orders,
    isLoading,
    isSubmitting,
    errorMessage,
    lastExecutedOrder,
  ];
}
