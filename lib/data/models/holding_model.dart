import 'package:equatable/equatable.dart';

class HoldingModel extends Equatable {
  final String symbol;
  final int quantity;
  final String averagePrice;

  const HoldingModel({
    required this.symbol,
    required this.quantity,
    required this.averagePrice,
  });

  Map<String, dynamic> toJson() => {
    'symbol': symbol,
    'quantity': quantity,
    'averagePrice': averagePrice,
  };

  factory HoldingModel.fromJson(Map<String, dynamic> json) {
    return HoldingModel(
      symbol: json['symbol'] as String,
      quantity: json['quantity'] as int,
      averagePrice: json['averagePrice'] as String,
    );
  }

  @override
  List<Object?> get props => [symbol, quantity, averagePrice];
}
