part of 'edit_subtask_cubit.dart';

enum SubtaskUpdate { initial, loading, updated, failed }

enum SubtaskEditState { initial, editing }

extension SubtaskUpdateX on SubtaskUpdate {
  bool get isInitial => this == SubtaskUpdate.initial;
  bool get isUpdated => this == SubtaskUpdate.updated;
  bool get isLoading => this == SubtaskUpdate.loading;
  bool get isFailed => this == SubtaskUpdate.failed;
}

extension SubtaskEditStateX on SubtaskEditState {
  bool get isInitial => this == SubtaskEditState.initial;
  bool get isEditing => this == SubtaskEditState.editing;
}

final class EditSubtaskState extends Equatable {
  EditSubtaskState({
    this.subtaskUpdate = SubtaskUpdate.initial,
    this.subtaskEditState = SubtaskEditState.initial,
    SubTask? subtask,
    int? duration,
    int? daysDuration,
    bool? isPreparation,
    Role? role,
  })  : subtask = subtask ?? SubTask(),
        duration = duration ?? 0,
        daysDuration = daysDuration ?? 1,
        isPreparation = isPreparation ?? false,
        role = role ?? Role();

  final SubTask subtask;
  final SubtaskUpdate subtaskUpdate;
  final SubtaskEditState subtaskEditState;
  final bool isPreparation;
  final int duration;
  final int daysDuration;
  final Role role;

  EditSubtaskState copyWith({
    SubtaskUpdate? subtaskUpdate,
    SubtaskEditState? subtaskEditState,
    SubTask? subtask,
    bool? isPreparation,
    int? duration,
    int? daysDuration,
    Role? role,
  }) {
    return EditSubtaskState(
      subtaskUpdate: subtaskUpdate ?? this.subtaskUpdate,
      subtaskEditState: subtaskEditState ?? this.subtaskEditState,
      subtask: subtask ?? this.subtask,
      isPreparation: isPreparation ?? this.isPreparation,
      duration: duration ?? this.duration,
      daysDuration: daysDuration ?? this.daysDuration,
      role: role ?? this.role,
    );
  }

  @override
  List<Object> get props =>
      [subtaskUpdate, subtaskEditState, subtask, isPreparation, duration, role];
}
