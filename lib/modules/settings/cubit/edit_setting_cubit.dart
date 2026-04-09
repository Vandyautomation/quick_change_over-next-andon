import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../models/base_response.dart';
import '../../../models/setting.dart';
import '../../../repositories/setting_repository.dart';

part 'edit_setting_state.dart';

class EditSettingCubit extends Cubit<EditSettingState> {
  EditSettingCubit() : super(EditSettingState());

  final _repo = SettingRepository();

  void setSettingType(SettingType type) {
    late String settingText;
    switch (type) {
      case SettingType.item:
        settingText = 'Item';
        break;
      case SettingType.mold:
        settingText = 'Mold';
        break;
      case SettingType.machine:
        settingText = 'Mesin';
        break;
      default:
    }
    emit(state.copyWith(settingType: type, settingText: settingText));
  }

  Future<void> editSetting({required String uuid, required String name}) async {
    emit(state.copyWith(settingUpdate: SettingUpdate.loading));
    try {
      late BaseResponse response;
      switch (state.settingType) {
        case SettingType.item:
          response = await _repo.editItemR(itemUuid: uuid, name: name);
          break;
        case SettingType.mold:
          response = await _repo.editMoldR(moldUuid: uuid, name: name);
          break;
        case SettingType.machine:
          response = await _repo.editMachineR(machineUuid: uuid, name: name);
          break;
        default:
      }

      if (response.statusCode == 200) {
        final setting = response.data as Setting;
        emit(state.copyWith(
            settingUpdate: SettingUpdate.updated, setting: setting));
      } else {
        emit(state.copyWith(settingUpdate: SettingUpdate.failed));
      }
    } catch (e) {
      emit(state.copyWith(settingUpdate: SettingUpdate.failed));
    }
  }

  Future<void> addSetting({required String name}) async {
    emit(state.copyWith(settingUpdate: SettingUpdate.loading));
    try {
      late BaseResponse response;
      switch (state.settingType) {
        case SettingType.item:
          response = await _repo.addItemR(name: name);
          break;
        case SettingType.mold:
          response = await _repo.addMoldR(name: name);
          break;
        case SettingType.machine:
          response = await _repo.addMachineR(name: name);
          break;
        default:
      }

      if (response.statusCode == 200) {
        final setting = response.data as Setting;
        emit(state.copyWith(
            settingUpdate: SettingUpdate.updated, setting: setting));
      } else {
        emit(state.copyWith(settingUpdate: SettingUpdate.failed));
      }
    } catch (e) {
      emit(state.copyWith(settingUpdate: SettingUpdate.failed));
    }
  }
}
