import 'package:equatable/equatable.dart';

class StockModel extends Equatable {
  final String symbol;
  final String name;
  final double lastPrice;
  final double previousPrice;
  final double referencePrice;

  double get change => lastPrice - referencePrice;

  double get changePercentage {
    if (referencePrice == 0) return 0;
    return (change / referencePrice) * 100;
  }

  const StockModel({
    required this.symbol,
    required this.name,
    required this.lastPrice,
    required this.previousPrice,
    required this.referencePrice,
  });

  StockModel copyWith({double? lastPrice, double? previousPrice}) {
    return StockModel(
      symbol: symbol,
      name: name,
      lastPrice: lastPrice ?? this.lastPrice,
      previousPrice: previousPrice ?? this.previousPrice,
      referencePrice: referencePrice,
    );
  }

  @override
  List<Object?> get props => [
    symbol,
    name,
    lastPrice,
    previousPrice,
    referencePrice,
  ];
}
