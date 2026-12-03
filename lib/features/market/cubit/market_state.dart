import 'package:equatable/equatable.dart';

import '../../../data/models/stock_model.dart';

class MarketState extends Equatable {
  final Map<String, StockModel> stocks;

  const MarketState({required this.stocks});

  MarketState copyWith({Map<String, StockModel>? stocks}) {
    return MarketState(stocks: stocks ?? this.stocks);
  }

  @override
  List<Object?> get props => [stocks];
}
