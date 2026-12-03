import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../models/holding_model.dart';
import '../models/order_model.dart';
import '../models/trading_data_model.dart';

class TradingRepositoryImpl {
  final SharedPreferences _preferences;

  static const String _storageKey = 'trading_data';

  final Uuid _uuid = const Uuid();

  TradingRepositoryImpl(this._preferences);

  Decimal _money(String value) => Decimal.parse(value);

  String _formatMoney(Decimal value) => value.toStringAsFixed(2);

  Future<TradingDataModel> getTradingData() async {
    final jsonString = _preferences.getString(_storageKey);

    if (jsonString == null) {
      return TradingDataModel(
        walletBalance: AppConstants.initialWalletBalance.toStringAsFixed(2),
        holdings: const [],
        orders: const [],
      );
    }

    try {
      return TradingDataModel.fromJson(
        jsonDecode(jsonString) as Map<String, dynamic>,
      );
    } catch (_) {
      throw Exception('Unable to read trading data');
    }
  }

  Future<void> _save(TradingDataModel data) async {
    final encoded = jsonEncode(data.toJson());

    final success = await _preferences.setString(_storageKey, encoded);

    if (!success) {
      throw Exception('Unable to save trading data');
    }
  }

  Future<TradingDataModel> executeOrder({
    required String symbol,
    required OrderSide side,
    required int quantity,
    required String executionPrice,
  }) async {
    if (quantity <= 0) {
      throw Exception('Quantity must be greater than zero');
    }

    final price = _money(executionPrice);

    if (price <= Decimal.zero) {
      throw Exception('Invalid stock price');
    }

    final data = await getTradingData();

    final orderValue = price * Decimal.fromInt(quantity);

    var balance = _money(data.walletBalance);

    final holdings = List<HoldingModel>.of(data.holdings);

    final orders = List<OrderModel>.of(data.orders);

    final index = holdings.indexWhere((holding) => holding.symbol == symbol);

    if (side == OrderSide.buy) {
      if (balance < orderValue) {
        throw Exception('Insufficient wallet balance');
      }

      balance -= orderValue;

      if (index == -1) {
        holdings.add(
          HoldingModel(
            symbol: symbol,
            quantity: quantity,
            averagePrice: _formatMoney(price),
          ),
        );
      } else {
        final existing = holdings[index];

        final oldInvestment =
            _money(existing.averagePrice) * Decimal.fromInt(existing.quantity);

        final newQuantity = existing.quantity + quantity;

        final newInvestment = oldInvestment + orderValue;

        // Keep additional precision for cost basis. The UI can still display
        // currency to two decimal places, while later buys retain accuracy.
        final newAveragePrice = Decimal.parse(
          (newInvestment / Decimal.fromInt(newQuantity))
              .toDecimal(scaleOnInfinitePrecision: 8)
              .toStringAsFixed(8),
        );

        holdings[index] = HoldingModel(
          symbol: symbol,
          quantity: newQuantity,
          averagePrice: newAveragePrice.toStringAsFixed(8),
        );
      }
    } else {
      if (index == -1 || holdings[index].quantity < quantity) {
        throw Exception('Insufficient stock quantity');
      }

      final existing = holdings[index];

      final remaining = existing.quantity - quantity;

      if (remaining == 0) {
        holdings.removeAt(index);
      } else {
        holdings[index] = HoldingModel(
          symbol: symbol,
          quantity: remaining,
          averagePrice: existing.averagePrice,
        );
      }

      balance += orderValue;
    }

    final order = OrderModel(
      id: _uuid.v4(),
      symbol: symbol,
      side: side,
      quantity: quantity,
      executionPrice: _formatMoney(price),
      orderValue: _formatMoney(orderValue),
      createdAt: DateTime.now(),
    );

    orders.insert(0, order);

    final updatedData = TradingDataModel(
      walletBalance: _formatMoney(balance),
      holdings: holdings,
      orders: orders,
    );

    // Save the complete transaction before returning success.
    await _save(updatedData);

    return updatedData;
  }
}
