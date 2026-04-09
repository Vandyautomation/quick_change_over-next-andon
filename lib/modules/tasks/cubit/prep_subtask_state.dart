part of 'prep_subtask_cubit.dart';

enum PrepSubtaskStatus { initial, initiated, loading }

extension PrepSubtaskStatusX on PrepSubtaskStatus {
  bool get isInitial => this == PrepSubtaskStatus.initial;
  bool get isInitiated => this == PrepSubtaskStatus.initiated;
  bool get isLoading => this == PrepSubtaskStatus.loading;
}

final class PrepSubtaskState extends Equatable {
  PrepSubtaskState({
    this.status = PrepSubtaskStatus.initial,
    List<bool>? check,
    List<String>? checkNames,
  })  : check = check ?? [],
        checkNames = checkNames ?? [];

  final List<bool> check;
  final List<String> checkNames;
  final PrepSubtaskStatus status;

  PrepSubtaskState copyWith(
      {List<bool>? check,
      List<String>? checkNames,
      PrepSubtaskStatus? status}) {
    return PrepSubtaskState(
        check: check ?? this.check,
        status: status ?? this.status,
        checkNames: checkNames ?? this.checkNames);
  }

  @override
  List<Object> get props => [check, status, checkNames];
}
