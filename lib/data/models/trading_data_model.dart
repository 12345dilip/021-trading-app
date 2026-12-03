import 'holding_model.dart';
import 'order_model.dart';

class TradingDataModel {
  final String walletBalance;
  final List<HoldingModel> holdings;
  final List<OrderModel> orders;

  const TradingDataModel({
    required this.walletBalance,
    required this.holdings,
    required this.orders,
  });

  Map<String, dynamic> toJson() => {
    'walletBalance': walletBalance,
    'holdings': holdings.map((e) => e.toJson()).toList(),
    'orders': orders.map((e) => e.toJson()).toList(),
  };

  factory TradingDataModel.fromJson(Map<String, dynamic> json) {
    return TradingDataModel(
      walletBalance: json['walletBalance'] as String,
      holdings: (json['holdings'] as List)
          .map((e) => HoldingModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      orders: (json['orders'] as List)
          .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}
