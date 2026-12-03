import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trading_021/core/constants/stock_constants.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/stock_model.dart';
import '../cubit/market_cubit.dart';
import '../cubit/market_state.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '021 Trading',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
            Text(
              'Live Market Overview',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: const [
          MarketTickRateControl(),
          Padding(
            padding: EdgeInsets.only(left: 8, right: 16),
            child: Icon(Icons.circle, color: AppTheme.green, size: 12),
          ),
        ],
      ),
      // Keep the page shell stable. MarketSummary and each stock row
      // subscribe to only the market data they need.
      body: const Column(
        children: [
          MarketSummary(),
          _MarketHeader(),
          Expanded(child: MarketStockList()),
        ],
      ),
    );
  }
}

class MarketTickRateControl extends StatefulWidget {
  const MarketTickRateControl({super.key});

  @override
  State<MarketTickRateControl> createState() => _MarketTickRateControlState();
}

class _MarketTickRateControlState extends State<MarketTickRateControl> {
  int _ticksPerSecond = 1;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<int>(
        value: _ticksPerSecond,
        dropdownColor: const Color(0xFF202633),
        style: const TextStyle(color: Colors.white, fontSize: 12),
        iconEnabledColor: Colors.white70,
        items: const [1, 10, 50, 100]
            .map(
              (rate) =>
                  DropdownMenuItem<int>(value: rate, child: Text('${rate}x')),
            )
            .toList(),
        onChanged: (rate) {
          if (rate == null) return;
          context.read<MarketCubit>().changeTickRate(rate);
          setState(() => _ticksPerSecond = rate);
        },
      ),
    );
  }
}

class _MarketHeader extends StatelessWidget {
  const _MarketHeader();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              'STOCK',
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'LTP',
              textAlign: TextAlign.end,
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'CHANGE',
              textAlign: TextAlign.end,
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class StockPriceRow extends StatelessWidget {
  final String symbol;

  const StockPriceRow({super.key, required this.symbol});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MarketCubit, MarketState, StockModel?>(
      selector: (state) => state.stocks[symbol],
      builder: (context, stock) {
        if (stock == null) {
          return const SizedBox.shrink();
        }

        final isUp = stock.lastPrice >= stock.previousPrice;
        final color = isUp ? AppTheme.green : AppTheme.red;

        return TweenAnimationBuilder<double>(
          key: ValueKey(stock.lastPrice),
          tween: Tween<double>(begin: 1, end: 0),
          duration: const Duration(milliseconds: 550),
          builder: (context, flashProgress, child) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: flashProgress * 0.16),
                border: const Border(
                  bottom: BorderSide(color: Color(0xFF242A35)),
                ),
              ),
              child: child,
            );
          },
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      stock.symbol,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      stock.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  CurrencyFormatter.format(stock.lastPrice),
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      CurrencyFormatter.formatChange(stock.change),
                      style: TextStyle(
                        color: stock.change >= 0
                            ? AppTheme.green
                            : AppTheme.red,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      CurrencyFormatter.formatPercentage(
                        stock.changePercentage,
                      ),
                      style: TextStyle(
                        color: stock.change >= 0
                            ? AppTheme.green
                            : AppTheme.red,
                        fontSize: 10,
                      ),
                    ),
                    Icon(
                      isUp ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 12,
                      color: color,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class MarketSummary extends StatelessWidget {
  const MarketSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketCubit, MarketState>(
      builder: (context, state) {
        final stocks = state.stocks.values.toList();
        final gainers = stocks.where((s) => s.change >= 0).length;
        final losers = stocks.length - gainers;

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text('Stocks: ${stocks.length}'),
              Text(
                'Gainers: $gainers',
                style: const TextStyle(color: AppTheme.green),
              ),
              Text(
                'Losers: $losers',
                style: const TextStyle(color: AppTheme.red),
              ),
            ],
          ),
        );
      },
    );
  }
}

class MarketStockList extends StatelessWidget {
  const MarketStockList({super.key});

  @override
  Widget build(BuildContext context) {
    final symbols = StockConstants.stocks
        .map((stock) => stock['symbol'] as String)
        .toList();

    return ListView.builder(
      itemCount: symbols.length,
      itemExtent: 76,
      itemBuilder: (context, index) {
        final symbol = symbols[index];

        return StockPriceRow(key: ValueKey(symbol), symbol: symbol);
      },
    );
  }
}
