import 'package:equatable/equatable.dart';

import '../../../data/models/watchlist_model.dart';

class WatchlistState extends Equatable {
  final List<WatchlistModel> watchlists;
  final String? selectedWatchlistId;
  final bool isLoading;
  final String? errorMessage;

  const WatchlistState({
    this.watchlists = const [],
    this.selectedWatchlistId,
    this.isLoading = false,
    this.errorMessage,
  });

  WatchlistModel? get selectedWatchlist {
    for (final watchlist in watchlists) {
      if (watchlist.id == selectedWatchlistId) {
        return watchlist;
      }
    }

    return watchlists.isEmpty ? null : watchlists.first;
  }

  WatchlistState copyWith({
    List<WatchlistModel>? watchlists,
    String? selectedWatchlistId,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WatchlistState(
      watchlists: watchlists ?? this.watchlists,
      selectedWatchlistId: selectedWatchlistId ?? this.selectedWatchlistId,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    watchlists,
    selectedWatchlistId,
    isLoading,
    errorMessage,
  ];
}
