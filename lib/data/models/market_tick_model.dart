class MarketTickModel {
  final String symbol;
  final double price;
  final DateTime timestamp;

  const MarketTickModel({
    required this.symbol,
    required this.price,
    required this.timestamp,
  });
}
