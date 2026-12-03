import 'dart:async';
import 'dart:math';

import '../models/market_tick_model.dart';
import '../models/stock_model.dart';
import '../../core/constants/stock_constants.dart';

class MockMarketFeed {
  final Random _random = Random();

  final Map<String, StockModel> _stocks = {};

  final StreamController<List<MarketTickModel>> _controller =
      StreamController<List<MarketTickModel>>.broadcast();

  Timer? _timer;

  Stream<List<MarketTickModel>> get ticks => _controller.stream;

  List<StockModel> get stocks => _stocks.values.toList();

  StockModel? getStock(String symbol) => _stocks[symbol];

  void initialize() {
    for (final stock in StockConstants.stocks) {
      final symbol = stock['symbol'] as String;
      final price = (stock['price'] as num).toDouble();

      _stocks[symbol] = StockModel(
        symbol: symbol,
        name: stock['name'] as String,
        lastPrice: price,
        previousPrice: price,
        referencePrice: price,
      );
    }
  }

  void start({int ticksPerSecond = 1}) {
    final safeTicksPerSecond = ticksPerSecond.clamp(1, 100);

    _timer?.cancel();

    final interval = Duration(
      milliseconds: (1000 / safeTicksPerSecond).round(),
    );

    _timer = Timer.periodic(interval, (_) {
      _generateTicks();
    });
  }

  void _generateTicks() {
    final batch = <MarketTickModel>[];

    for (final symbol in _stocks.keys.toList()) {
      final current = _stocks[symbol]!;

      final movement = (_random.nextDouble() - 0.5) * current.lastPrice * 0.002;

      final newPrice = double.parse(
        (current.lastPrice + movement).toStringAsFixed(2),
      );

      final updated = current.copyWith(
        previousPrice: current.lastPrice,
        lastPrice: newPrice,
      );

      _stocks[symbol] = updated;

      batch.add(
        MarketTickModel(
          symbol: symbol,
          price: newPrice,
          timestamp: DateTime.now(),
        ),
      );
    }

    if (batch.isNotEmpty) {
      _controller.add(List.unmodifiable(batch));
    }
  }

  void setTickRate(int ticksPerSecond) {
    start(ticksPerSecond: ticksPerSecond);
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> dispose() async {
    stop();
    await _controller.close();
  }
}
