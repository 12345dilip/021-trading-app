import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_021/data/models/order_model.dart';
import 'package:trading_021/data/repositories/trading_repository_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late TradingRepositoryImpl repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    repository = TradingRepositoryImpl(preferences);
  });

  test(
    'buy order deducts wallet, creates holding and persists order',
    () async {
      final data = await repository.executeOrder(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: 2,
        executionPrice: '100.00',
      );

      expect(Decimal.parse(data.walletBalance), Decimal.parse('999800.00'));
      expect(data.holdings.single.symbol, 'TCS');
      expect(data.holdings.single.quantity, 2);
      expect(data.holdings.single.averagePrice, '100.00');
      expect(data.orders.single.side, OrderSide.buy);

      final restored = await repository.getTradingData();
      expect(restored.walletBalance, data.walletBalance);
      expect(restored.holdings, data.holdings);
      expect(restored.orders, data.orders);
    },
  );

  test('additional buy recalculates weighted average cost', () async {
    await repository.executeOrder(
      symbol: 'INFY',
      side: OrderSide.buy,
      quantity: 2,
      executionPrice: '100.00',
    );

    final data = await repository.executeOrder(
      symbol: 'INFY',
      side: OrderSide.buy,
      quantity: 1,
      executionPrice: '110.00',
    );

    expect(data.holdings.single.quantity, 3);
    expect(data.holdings.single.averagePrice, '103.33333333');
  });

  test('sell order credits wallet and reduces holding quantity', () async {
    await repository.executeOrder(
      symbol: 'RELIANCE',
      side: OrderSide.buy,
      quantity: 5,
      executionPrice: '200.00',
    );

    final data = await repository.executeOrder(
      symbol: 'RELIANCE',
      side: OrderSide.sell,
      quantity: 2,
      executionPrice: '210.00',
    );

    expect(data.walletBalance, '999420.00');
    expect(data.holdings.single.quantity, 3);
    expect(data.orders.first.side, OrderSide.sell);
  });

  test('selling all shares removes holding', () async {
    await repository.executeOrder(
      symbol: 'SBIN',
      side: OrderSide.buy,
      quantity: 2,
      executionPrice: '100.00',
    );

    final data = await repository.executeOrder(
      symbol: 'SBIN',
      side: OrderSide.sell,
      quantity: 2,
      executionPrice: '105.00',
    );

    expect(data.holdings, isEmpty);
  });

  test('rejects zero or negative quantity', () async {
    expect(
      () => repository.executeOrder(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: 0,
        executionPrice: '100.00',
      ),
      throwsException,
    );
    expect(
      () => repository.executeOrder(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: -1,
        executionPrice: '100.00',
      ),
      throwsException,
    );
  });

  test('rejects insufficient wallet balance', () async {
    await expectLater(
      repository.executeOrder(
        symbol: 'TCS',
        side: OrderSide.buy,
        quantity: 100000,
        executionPrice: '100.00',
      ),
      throwsException,
    );
  });

  test('rejects selling more shares than held', () async {
    await expectLater(
      repository.executeOrder(
        symbol: 'TCS',
        side: OrderSide.sell,
        quantity: 1,
        executionPrice: '100.00',
      ),
      throwsException,
    );
  });
}
