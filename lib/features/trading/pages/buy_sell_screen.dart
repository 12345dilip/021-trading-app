import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/order_model.dart';
import '../../market/cubit/market_cubit.dart';
import '../../market/cubit/market_state.dart';
import '../cubit/trading_cubit.dart';
import '../cubit/trading_state.dart';
import 'order_confirmation_screen.dart';

class BuySellScreen extends StatefulWidget {
  final String symbol;

  const BuySellScreen({super.key, required this.symbol});

  @override
  State<BuySellScreen> createState() => _BuySellScreenState();
}

class _BuySellScreenState extends State<BuySellScreen> {
  final TextEditingController _quantityController = TextEditingController(
    text: '1',
  );

  OrderSide _side = OrderSide.buy;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TradingCubit>().clearError();
      }
    });
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  int get _quantity => int.tryParse(_quantityController.text.trim()) ?? 0;

  Decimal _projectedValue(double ltp) {
    return Decimal.parse(ltp.toStringAsFixed(2)) * Decimal.fromInt(_quantity);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TradingCubit, TradingState>(
      listenWhen: (previous, current) =>
          previous.lastExecutedOrder != current.lastExecutedOrder &&
          current.lastExecutedOrder != null,
      listener: (context, state) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                OrderConfirmationScreen(order: state.lastExecutedOrder!),
          ),
        );
      },
      child: Scaffold(
        appBar: AppBar(title: Text('${widget.symbol} Order Ticket')),
        body: BlocBuilder<MarketCubit, MarketState>(
          builder: (context, marketState) {
            final stock = marketState.stocks[widget.symbol];

            if (stock == null) {
              return const Center(child: Text('Stock not found'));
            }

            final ltp = stock.lastPrice;
            final projectedValue = _projectedValue(ltp);

            return BlocBuilder<TradingCubit, TradingState>(
              builder: (context, tradingState) {
                final balance = Decimal.parse(tradingState.walletBalance);

                final isBuy = _side == OrderSide.buy;

                final matchingHoldings = tradingState.holdings.where(
                  (item) => item.symbol == widget.symbol,
                );

                final holding = matchingHoldings.isEmpty
                    ? null
                    : matchingHoldings.first;

                final heldQuantity = holding?.quantity ?? 0;

                String? validationError;

                if (_quantity <= 0) {
                  validationError = 'Enter a quantity greater than zero';
                } else if (!isBuy && _quantity > heldQuantity) {
                  validationError = 'You hold only $heldQuantity shares';
                } else if (isBuy && projectedValue > balance) {
                  validationError = 'Insufficient wallet balance';
                }

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _buildStockInfo(stock.name, ltp),
                    const SizedBox(height: 24),

                    // BUY / SELL SELECTOR
                    SegmentedButton<OrderSide>(
                      segments: const [
                        ButtonSegment(
                          value: OrderSide.buy,
                          label: Text('BUY'),
                          icon: Icon(Icons.trending_up),
                        ),
                        ButtonSegment(
                          value: OrderSide.sell,
                          label: Text('SELL'),
                          icon: Icon(Icons.trending_down),
                        ),
                      ],
                      selected: {_side},
                      onSelectionChanged: (value) {
                        setState(() {
                          _side = value.first;
                        });

                        context.read<TradingCubit>().clearError();
                      },
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Quantity',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Enter quantity',
                        suffixText: 'Shares',
                        errorText: validationError,
                      ),
                      onChanged: (_) {
                        setState(() {});
                        context.read<TradingCubit>().clearError();
                      },
                    ),

                    const SizedBox(height: 24),

                    _infoRow('Live LTP', CurrencyFormatter.format(ltp)),
                    _infoRow(
                      'Available Balance',
                      CurrencyFormatter.format(
                        double.parse(tradingState.walletBalance),
                      ),
                    ),
                    _infoRow('Held Quantity', '$heldQuantity'),
                    const Divider(height: 30),

                    _infoRow(
                      'Projected Order Value',
                      CurrencyFormatter.format(
                        double.parse(projectedValue.toStringAsFixed(2)),
                      ),
                      highlight: true,
                    ),

                    if (tradingState.errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        tradingState.errorMessage!,
                        style: const TextStyle(color: AppTheme.red),
                      ),
                    ],

                    const SizedBox(height: 30),

                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: isBuy
                              ? AppTheme.green
                              : AppTheme.red,
                        ),
                        onPressed:
                            tradingState.isSubmitting || validationError != null
                            ? null
                            : _submitOrder,
                        child: tradingState.isSubmitting
                            ? const CircularProgressIndicator()
                            : Text(
                                isBuy ? 'PLACE BUY ORDER' : 'PLACE SELL ORDER',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildStockInfo(String name, double ltp) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.symbol,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(name, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          const Text(
            'CURRENT MARKET PRICE',
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(height: 5),
          Text(
            CurrencyFormatter.format(ltp),
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: highlight ? 18 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitOrder() async {
    final quantity = _quantity;
    final marketState = context.read<MarketCubit>().state;
    final latestStock = marketState.stocks[widget.symbol];

    if (latestStock == null) return;

    await context.read<TradingCubit>().submitOrder(
      symbol: widget.symbol,
      side: _side,
      quantity: quantity,
      currentLtp: latestStock.lastPrice,
    );
  }
}
