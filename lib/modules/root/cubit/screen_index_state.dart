part of 'screen_index_cubit.dart';

final class ScreenIndexState {
  ScreenIndexState({
    int? index,
  }) : index = index ?? 0;

  final int? index;

  ScreenIndexState copyWith({
    int? index,
  }) {
    return ScreenIndexState(
      index: index ?? this.index,
    );
  }
}
