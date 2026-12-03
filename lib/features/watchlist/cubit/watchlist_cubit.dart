import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/stock_constants.dart';
import '../../../data/models/watchlist_model.dart';
import '../../../data/repositories/watchlist_repository_impl.dart';
import 'watchlist_state.dart';

class WatchlistCubit extends Cubit<WatchlistState> {
  final WatchlistRepositoryImpl _repository;

  final Uuid _uuid = const Uuid();

  WatchlistCubit(this._repository)
    : super(const WatchlistState(isLoading: true));

  Future<void> loadWatchlists() async {
    try {
      emit(state.copyWith(isLoading: true, clearError: true));

      var watchlists = await _repository.getWatchlists();

      if (watchlists.isEmpty) {
        watchlists = [
          WatchlistModel(
            id: _uuid.v4(),
            name: 'My Watchlist',
            symbols: ['RELIANCE', 'TCS', 'INFY'],
          ),
        ];

        await _repository.saveWatchlists(watchlists);
      }

      emit(
        WatchlistState(
          watchlists: watchlists,
          selectedWatchlistId: watchlists.first.id,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Unable to load watchlists: $e',
        ),
      );
    }
  }

  Future<void> _save(
    List<WatchlistModel> watchlists, {
    String? selectedId,
  }) async {
    try {
      await _repository.saveWatchlists(watchlists);

      emit(
        WatchlistState(
          watchlists: List.unmodifiable(watchlists),
          selectedWatchlistId: selectedId ?? state.selectedWatchlistId,
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: 'Unable to save changes: $e'));
      rethrow;
    }
  }

  Future<void> createWatchlist(String name) async {
    final trimmed = name.trim();

    if (trimmed.isEmpty) return;

    if (state.watchlists.any(
      (item) => item.name.toLowerCase() == trimmed.toLowerCase(),
    )) {
      throw Exception('Watchlist name already exists');
    }

    final newWatchlist = WatchlistModel(
      id: _uuid.v4(),
      name: trimmed,
      symbols: const [],
    );

    await _save([
      ...state.watchlists,
      newWatchlist,
    ], selectedId: newWatchlist.id);
  }

  Future<void> renameWatchlist(String id, String name) async {
    final trimmed = name.trim();

    if (trimmed.isEmpty) return;

    if (state.watchlists.any(
      (item) =>
          item.id != id && item.name.toLowerCase() == trimmed.toLowerCase(),
    )) {
      throw Exception('Watchlist name already exists');
    }

    final updated = state.watchlists.map((item) {
      return item.id == id ? item.copyWith(name: trimmed) : item;
    }).toList();

    await _save(updated);
  }

  Future<void> deleteWatchlist(String id) async {
    if (state.watchlists.length <= 1) {
      throw Exception('At least one watchlist is required');
    }

    final updated = state.watchlists.where((item) => item.id != id).toList();

    final selectedId = state.selectedWatchlistId == id
        ? updated.first.id
        : state.selectedWatchlistId;

    await _save(updated, selectedId: selectedId);
  }

  void selectWatchlist(String id) {
    if (!state.watchlists.any((item) => item.id == id)) return;

    emit(state.copyWith(selectedWatchlistId: id, clearError: true));
  }

  Future<void> addStock(String symbol) async {
    final watchlist = state.selectedWatchlist;

    if (watchlist == null) return;

    final isValid = StockConstants.stocks.any(
      (stock) => stock['symbol'] == symbol,
    );

    if (!isValid) {
      throw Exception('Invalid stock');
    }

    if (watchlist.symbols.contains(symbol)) {
      throw Exception('Stock already exists in watchlist');
    }

    final updated = state.watchlists.map((item) {
      if (item.id != watchlist.id) return item;

      return item.copyWith(symbols: [...item.symbols, symbol]);
    }).toList();

    await _save(updated);
  }

  Future<void> removeStock(String symbol) async {
    final watchlist = state.selectedWatchlist;

    if (watchlist == null) return;

    final updated = state.watchlists.map((item) {
      if (item.id != watchlist.id) return item;

      return item.copyWith(
        symbols: item.symbols.where((stock) => stock != symbol).toList(),
      );
    }).toList();

    await _save(updated);
  }

  Future<void> reorderStocks(int oldIndex, int newIndex) async {
    final watchlist = state.selectedWatchlist;

    if (watchlist == null) return;

    final symbols = List<String>.of(watchlist.symbols);

    if (oldIndex < 0 || oldIndex >= symbols.length) return;

    if (newIndex > oldIndex) newIndex--;

    if (newIndex < 0 || newIndex >= symbols.length) return;

    final symbol = symbols.removeAt(oldIndex);
    symbols.insert(newIndex, symbol);

    final updated = state.watchlists.map((item) {
      if (item.id != watchlist.id) return item;

      return item.copyWith(symbols: symbols);
    }).toList();

    await _save(updated);
  }
}
