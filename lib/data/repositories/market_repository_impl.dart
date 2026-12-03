import '../models/market_tick_model.dart';
import '../models/stock_model.dart';
import '../services/mock_market_feed.dart';

class MarketRepositoryImpl {
  final MockMarketFeed _feed;

  MarketRepositoryImpl(this._feed);

  List<StockModel> getAllStocks() {
    return _feed.stocks;
  }

  StockModel? getStock(String symbol) {
    return _feed.getStock(symbol);
  }

  Stream<List<MarketTickModel>> get priceUpdates {
    return _feed.ticks;
  }

  void startMarket({int ticksPerSecond = 1}) {
    _feed.start(ticksPerSecond: ticksPerSecond);
  }

  void updateTickRate(int rate) {
    _feed.setTickRate(rate);
  }

  void stopMarket() {
    _feed.stop();
  }
}
