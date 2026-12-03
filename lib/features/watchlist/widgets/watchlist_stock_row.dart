import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/stock_model.dart';
import '../../market/cubit/market_cubit.dart';
import '../../market/cubit/market_state.dart';

class WatchlistStockRow extends StatelessWidget {
  final String symbol;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const WatchlistStockRow({
    super.key,
    required this.symbol,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MarketCubit, MarketState, StockModel?>(
      selector: (state) => state.stocks[symbol],
      builder: (context, stock) {
        if (stock == null) {
          return const SizedBox.shrink();
        }
        return Material(
          color: AppTheme.surface,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.drag_indicator, color: Colors.grey),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.format(stock.lastPrice),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.formatChange(stock.change),
                          style: TextStyle(
                            color: stock.change >= 0
                                ? AppTheme.green
                                : AppTheme.red,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      CurrencyFormatter.formatPercentage(
                        stock.changePercentage,
                      ),
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: stock.change >= 0
                            ? AppTheme.green
                            : AppTheme.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onRemove,
                    icon: const Icon(Icons.close, color: Colors.grey, size: 18),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
