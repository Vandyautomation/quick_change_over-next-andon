part of 'password_cubit.dart';

enum ObscureStatus { visible, hidden }

extension ObscureStatusX on ObscureStatus {
  bool get isVisible => this == ObscureStatus.visible;
  bool get isHidden => this == ObscureStatus.hidden;
}

final class PasswordState extends Equatable {
  const PasswordState({
    this.obscureStatus = ObscureStatus.hidden,
  });

  final ObscureStatus obscureStatus;

  PasswordState copyWith({
    ObscureStatus? obscureStatus,
  }) {
    return PasswordState(
      obscureStatus: obscureStatus ?? this.obscureStatus,
    );
  }

  @override
  List<Object> get props => [obscureStatus];
}
