import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/holding_model.dart';
import '../../../data/models/stock_model.dart';
import '../../market/cubit/market_cubit.dart';
import '../../market/cubit/market_state.dart';
import '../../trading/cubit/trading_cubit.dart';
import '../../trading/cubit/trading_state.dart';
import '../../trading/pages/buy_sell_screen.dart';
import '../../trading/pages/orders_history_screen.dart';

enum HoldingSort { pnl, symbol, currentValue }

class HoldingsScreen extends StatefulWidget {
  const HoldingsScreen({super.key});

  @override
  State<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends State<HoldingsScreen> {
  HoldingSort _sort = HoldingSort.pnl;

  Decimal _price(double value) {
    return Decimal.parse(value.toStringAsFixed(2));
  }

  Decimal _investment(HoldingModel holding) {
    return Decimal.parse(holding.averagePrice) *
        Decimal.fromInt(holding.quantity);
  }

  Decimal _currentValue(HoldingModel holding, StockModel stock) {
    return _price(stock.lastPrice) * Decimal.fromInt(holding.quantity);
  }

  Decimal _pnl(HoldingModel holding, StockModel stock) {
    return _currentValue(holding, stock) - _investment(holding);
  }

  List<HoldingModel> _sortHoldings(
    List<HoldingModel> holdings,
    Map<String, StockModel> stocks,
  ) {
    final result = List<HoldingModel>.of(holdings);

    result.sort((a, b) {
      final stockA = stocks[a.symbol];
      final stockB = stocks[b.symbol];

      if (stockA == null || stockB == null) return 0;

      switch (_sort) {
        case HoldingSort.pnl:
          return _pnl(b, stockB).compareTo(_pnl(a, stockA));

        case HoldingSort.symbol:
          return a.symbol.compareTo(b.symbol);

        case HoldingSort.currentValue:
          return _currentValue(b, stockB).compareTo(_currentValue(a, stockA));
      }
    });

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Holdings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Orders History',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrdersHistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<TradingCubit, TradingState>(
        builder: (context, tradingState) {
          if (tradingState.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return BlocBuilder<MarketCubit, MarketState>(
            builder: (context, marketState) {
              final holdings = tradingState.holdings;

              if (holdings.isEmpty) {
                return _emptyState();
              }

              final validHoldings = holdings
                  .where(
                    (holding) => marketState.stocks.containsKey(holding.symbol),
                  )
                  .toList();

              if (validHoldings.isEmpty) {
                return _emptyState();
              }

              final totalInvested = validHoldings.fold(
                Decimal.zero,
                (sum, holding) => sum + _investment(holding),
              );

              final totalCurrentValue = validHoldings.fold(Decimal.zero, (
                sum,
                holding,
              ) {
                final stock = marketState.stocks[holding.symbol]!;

                return sum + _currentValue(holding, stock);
              });

              final totalPnl = totalCurrentValue - totalInvested;

              final pnlPercentage = totalInvested == Decimal.zero
                  ? 0.0
                  : (totalPnl / totalInvested).toDouble() * 100;

              final sorted = _sortHoldings(validHoldings, marketState.stocks);

              return RefreshIndicator(
                onRefresh: () async {
                  await context.read<TradingCubit>().loadTradingData();
                },
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _portfolioSummary(
                      totalInvested,
                      totalCurrentValue,
                      totalPnl,
                      pnlPercentage,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Your Stocks',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        DropdownButton<HoldingSort>(
                          value: _sort,
                          underline: const SizedBox(),
                          items: const [
                            DropdownMenuItem(
                              value: HoldingSort.pnl,
                              child: Text('P&L'),
                            ),
                            DropdownMenuItem(
                              value: HoldingSort.symbol,
                              child: Text('Symbol'),
                            ),
                            DropdownMenuItem(
                              value: HoldingSort.currentValue,
                              child: Text('Value'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _sort = value);
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...sorted.map((holding) {
                      return HoldingRow(
                        key: ValueKey(holding.symbol),
                        holding: holding,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  BuySellScreen(symbol: holding.symbol),
                            ),
                          );
                        },
                      );
                    }),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _portfolioSummary(
    Decimal invested,
    Decimal currentValue,
    Decimal pnl,
    double percentage,
  ) {
    final positive = pnl >= Decimal.zero;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TOTAL PORTFOLIO VALUE',
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyFormatter.format(currentValue.toDouble()),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  'Invested',
                  CurrencyFormatter.format(invested.toDouble()),
                ),
              ),
              Expanded(
                child: _summaryItem(
                  'Current Value',
                  CurrencyFormatter.format(currentValue.toDouble()),
                ),
              ),
            ],
          ),
          const Divider(height: 30),
          const Text(
            'TOTAL PROFIT / LOSS',
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                CurrencyFormatter.format(pnl.toDouble()),
                style: TextStyle(
                  color: positive ? AppTheme.green : AppTheme.red,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                CurrencyFormatter.formatPercentage(percentage),
                style: TextStyle(
                  color: positive ? AppTheme.green : AppTheme.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _emptyState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 60,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'No Holdings Yet',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Your purchased stocks will appear here.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class HoldingRow extends StatelessWidget {
  final HoldingModel holding;
  final VoidCallback onTap;

  const HoldingRow({super.key, required this.holding, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MarketCubit, MarketState, StockModel?>(
      selector: (state) => state.stocks[holding.symbol],
      builder: (context, stock) {
        if (stock == null) return const SizedBox.shrink();

        final invested =
            Decimal.parse(holding.averagePrice) *
            Decimal.fromInt(holding.quantity);
        final currentValue =
            Decimal.parse(stock.lastPrice.toStringAsFixed(2)) *
            Decimal.fromInt(holding.quantity);
        final pnl = currentValue - invested;
        final percentage = invested == Decimal.zero
            ? 0.0
            : (pnl / invested).toDouble() * 100;
        final positive = pnl >= Decimal.zero;

        return RepaintBoundary(
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                holding.symbol,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${holding.quantity} shares',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              CurrencyFormatter.format(stock.lastPrice),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${positive ? '+' : ''}${CurrencyFormatter.format(pnl.toDouble())}',
                              style: TextStyle(
                                color: positive ? AppTheme.green : AppTheme.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _smallInfo('AVG COST', '₹${holding.averagePrice}'),
                        _smallInfo(
                          'CURRENT VALUE',
                          CurrencyFormatter.format(currentValue.toDouble()),
                        ),
                        _smallInfo(
                          'P&L %',
                          CurrencyFormatter.formatPercentage(percentage),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _smallInfo(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey, fontSize: 9)),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
