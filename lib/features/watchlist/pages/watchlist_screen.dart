import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/watchlist_model.dart';
import '../../market/pages/market_screen.dart';
import '../../trading/pages/buy_sell_screen.dart';
import '../cubit/watchlist_cubit.dart';
import '../cubit/watchlist_state.dart';
import '../widgets/stock_picker.dart';
import '../widgets/watchlist_stock_row.dart';
import '../../holdings/pages/holdings_screen.dart';
import '../../trading/pages/orders_history_screen.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WatchlistCubit, WatchlistState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage &&
          current.errorMessage != null,
      listener: (context, state) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
      },
      builder: (context, state) {
        final cubit = context.read<WatchlistCubit>();
        final selected = state.selectedWatchlist;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Watchlists',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                tooltip: 'Orders History',
                icon: const Icon(Icons.receipt_long_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const OrdersHistoryScreen(),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'My Holdings',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HoldingsScreen()),
                  );
                },
                icon: const Icon(Icons.account_balance_wallet_outlined),
              ),
              IconButton(
                tooltip: 'Live Market',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MarketScreen()),
                  );
                },
                icon: const Icon(Icons.show_chart),
              ),
              IconButton(
                tooltip: 'Create Watchlist',
                onPressed: () => _showNameDialog(
                  context,
                  title: 'Create Watchlist',
                  onSave: cubit.createWatchlist,
                ),
                icon: const Icon(Icons.add),
              ),
              if (selected != null)
                PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'rename') {
                      _showNameDialog(
                        context,
                        title: 'Rename Watchlist',
                        initialValue: selected.name,
                        onSave: (name) =>
                            cubit.renameWatchlist(selected.id, name),
                      );
                    }

                    if (value == 'delete') {
                      _confirmDelete(context, selected);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
            ],
          ),
          body: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    if (state.watchlists.isNotEmpty)
                      _buildWatchlistSelector(context, state, cubit),
                    if (selected != null)
                      _buildStockHeader(context, selected, cubit),
                    Expanded(child: _buildStockList(context, selected, cubit)),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildWatchlistSelector(
    BuildContext context,
    WatchlistState state,
    WatchlistCubit cubit,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: DropdownButtonFormField<String>(
        initialValue: state.selectedWatchlistId,
        decoration: const InputDecoration(
          labelText: 'Select Watchlist',
          prefixIcon: Icon(Icons.bookmark_outline),
        ),
        items: state.watchlists.map((watchlist) {
          return DropdownMenuItem(
            value: watchlist.id,
            child: Text('${watchlist.name} (${watchlist.symbols.length})'),
          );
        }).toList(),
        onChanged: (id) {
          if (id != null) {
            cubit.selectWatchlist(id);
          }
        },
      ),
    );
  }

  Widget _buildStockHeader(
    BuildContext context,
    WatchlistModel watchlist,
    WatchlistCubit cubit,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          const Expanded(
            flex: 3,
            child: Text(
              'STOCK',
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ),
          const Expanded(
            flex: 2,
            child: Text(
              'LTP / CHANGE',
              textAlign: TextAlign.end,
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ),
          const Expanded(
            flex: 2,
            child: Text(
              'CHANGE %',
              textAlign: TextAlign.end,
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ),
          IconButton(
            tooltip: 'Add Stock',
            onPressed: () => _showStockPicker(context, watchlist, cubit),
            icon: const Icon(Icons.add_circle, color: AppTheme.green),
          ),
        ],
      ),
    );
  }

  Widget _buildStockList(
    BuildContext context,
    WatchlistModel? watchlist,
    WatchlistCubit cubit,
  ) {
    if (watchlist == null || watchlist.symbols.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bookmark_border, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            const Text(
              'Your watchlist is empty',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add stocks to monitor live prices',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                if (watchlist != null) {
                  _showStockPicker(context, watchlist, cubit);
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Stocks'),
            ),
          ],
        ),
      );
    }

    return ReorderableListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      buildDefaultDragHandles: true,
      itemCount: watchlist.symbols.length,
      onReorder: cubit.reorderStocks,
      itemBuilder: (context, index) {
        final symbol = watchlist.symbols[index];

        return Padding(
          key: ValueKey(symbol),
          padding: const EdgeInsets.only(bottom: 6),
          child: WatchlistStockRow(
            symbol: symbol,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BuySellScreen(symbol: symbol),
                ),
              );
            },
            onRemove: () => cubit.removeStock(symbol),
          ),
        );
      },
    );
  }

  void _showStockPicker(
    BuildContext context,
    WatchlistModel watchlist,
    WatchlistCubit cubit,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      builder: (_) {
        return StockPicker(
          existingSymbols: watchlist.symbols,
          onSelected: (symbol) {
            cubit.addStock(symbol);
          },
        );
      },
    );
  }

  Future<void> _showNameDialog(
    BuildContext context, {
    required String title,
    String initialValue = '',
    required Future<void> Function(String) onSave,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) => WatchlistNameDialog(
        title: title,
        initialValue: initialValue,
        onSave: onSave,
      ),
    );
  }

  void _confirmDelete(BuildContext context, WatchlistModel watchlist) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Watchlist?'),
          content: Text('Are you sure you want to delete "${watchlist.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  await context.read<WatchlistCubit>().deleteWatchlist(
                    watchlist.id,
                  );

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                } catch (e) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(
                        content: Text(
                          e.toString().replaceFirst('Exception: ', ''),
                        ),
                      ),
                    );
                  }
                }
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}

class WatchlistNameDialog extends StatefulWidget {
  final String title;
  final String initialValue;
  final Future<void> Function(String) onSave;

  const WatchlistNameDialog({
    super.key,
    required this.title,
    required this.onSave,
    this.initialValue = '',
  });

  @override
  State<WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<WatchlistNameDialog> {
  late final TextEditingController _controller;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _controller.text.trim();

    if (name.isEmpty || _isSaving) return;

    setState(() => _isSaving = true);

    try {
      await widget.onSave(name);

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 30,
        enabled: !_isSaving,
        decoration: const InputDecoration(hintText: 'Enter watchlist name'),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
