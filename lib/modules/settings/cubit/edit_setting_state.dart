part of 'edit_setting_cubit.dart';

enum SettingUpdate { initial, loading, updated, failed }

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

final class EditSettingState extends Equatable {
  EditSettingState({
    this.settingType = SettingType.item,
    this.settingUpdate = SettingUpdate.initial,
    Setting? setting,
    String? settingText,
  })  : settingText = settingText ?? '',
        setting = setting ?? Setting();

  final SettingType settingType;
  final Setting setting;
  final SettingUpdate settingUpdate;
  final String settingText;

  EditSettingState copyWith({
    SettingType? settingType,
    SettingUpdate? settingUpdate,
    Setting? setting,
    String? settingText,
  }) {
    return EditSettingState(
      settingType: settingType ?? this.settingType,
      settingUpdate: settingUpdate ?? this.settingUpdate,
      setting: setting ?? this.setting,
      settingText: settingText ?? this.settingText,
    );
  }

  @override
  List<Object> get props => [settingType, settingUpdate, settingText, setting];
}
