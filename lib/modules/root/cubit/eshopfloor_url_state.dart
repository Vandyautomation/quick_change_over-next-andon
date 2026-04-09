import 'package:equatable/equatable.dart';

class EShopFloorState extends Equatable {
  final String? url;
  final bool loading;

  const EShopFloorState({
    this.url,
    this.loading = false,
  });

  @override
  List<Object?> get props => [url, loading];

  EShopFloorState copyWith({String? url, bool? loading}) {
    return EShopFloorState(
      url: url ?? this.url,
      loading: loading ?? this.loading,
    );
  }
}
