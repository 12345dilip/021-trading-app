import 'package:flutter/material.dart';

import '../../../core/constants/stock_constants.dart';
import '../../../core/theme/app_theme.dart';

class StockPicker extends StatelessWidget {
  final List<String> existingSymbols;
  final Function(String symbol) onSelected;

  const StockPicker({
    super.key,
    required this.existingSymbols,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final availableStocks = StockConstants.stocks
        .where((stock) => !existingSymbols.contains(stock['symbol']))
        .toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Add Stock',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (availableStocks.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('All available stocks are added'),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: availableStocks.length,
                  itemBuilder: (context, index) {
                    final stock = availableStocks[index];

                    return ListTile(
                      title: Text(stock['symbol']),
                      subtitle: Text(stock['name']),
                      trailing: const Icon(
                        Icons.add_circle_outline,
                        color: AppTheme.green,
                      ),
                      onTap: () {
                        onSelected(stock['symbol']);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
