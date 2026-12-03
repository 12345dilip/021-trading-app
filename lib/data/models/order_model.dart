import 'package:equatable/equatable.dart';

enum OrderSide { buy, sell }

class OrderModel extends Equatable {
  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final String executionPrice;
  final String orderValue;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPrice,
    required this.orderValue,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'symbol': symbol,
    'side': side.name,
    'quantity': quantity,
    'executionPrice': executionPrice,
    'orderValue': orderValue,
    'createdAt': createdAt.toIso8601String(),
  };

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: OrderSide.values.byName(json['side'] as String),
      quantity: json['quantity'] as int,
      executionPrice: json['executionPrice'] as String,
      orderValue: json['orderValue'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
    id,
    symbol,
    side,
    quantity,
    executionPrice,
    orderValue,
    createdAt,
  ];
}
