part of 'setting_cubit.dart';

enum SettingPaginationStatus { initial, loading }

enum SettingStatus { initial, loading, success, failed }

enum SettingUpdate { initial, loading, updated, failed }

extension SettingStatusX on SettingStatus {
  bool get isInitial => this == SettingStatus.initial;
  bool get isLoading => this == SettingStatus.loading;
  bool get isSuccess => this == SettingStatus.success;
  bool get isFailed => this == SettingStatus.failed;
}

extension SettingPaginationStatusX on SettingPaginationStatus {
  bool get isSettingial => this == SettingPaginationStatus.initial;
  bool get isLoading => this == SettingPaginationStatus.loading;
}

extension SettingTypeX on SettingType {
  bool get isItem => this == SettingType.item;
  bool get isMold => this == SettingType.mold;
  bool get isMachine => this == SettingType.machine;
}

extension SettingUpdateX on SettingUpdate {
  bool get isInitial => this == SettingUpdate.initial;
  bool get isUpdated => this == SettingUpdate.updated;
  bool get isLoading => this == SettingUpdate.loading;
  bool get isFailed => this == SettingUpdate.failed;
}

final class SettingState extends Equatable {
  SettingState({
    this.status = SettingStatus.initial,
    this.paginationStatus = SettingPaginationStatus.initial,
    this.settingType = SettingType.item,
    this.settingUpdate = SettingUpdate.initial,
    List<Setting>? settingList,
    int? page,
  })  : settingList = settingList ?? [],
        page = page ?? 1;

  final SettingStatus status;
  final SettingPaginationStatus paginationStatus;
  final SettingType settingType;
  final SettingUpdate settingUpdate;
  final List<Setting> settingList;
  final int page;

  SettingState copyWith({
    SettingStatus? status,
    SettingPaginationStatus? paginationStatus,
    SettingType? settingType,
    SettingUpdate? settingUpdate,
    List<Setting>? settingList,
    int? page,
  }) {
    return SettingState(
      status: status ?? this.status,
      settingType: settingType ?? this.settingType,
      settingUpdate: settingUpdate ?? this.settingUpdate,
      paginationStatus: paginationStatus ?? this.paginationStatus,
      settingList: settingList ?? this.settingList,
      page: page ?? this.page,
    );
  }

  @override
  List<Object> get props =>
      [status, paginationStatus, settingType, settingList, page, settingUpdate];
}
