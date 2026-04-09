import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:quick_change_over/repositories/category_repository.dart';

import '../../../models/base_response.dart';
import '../../../models/setting.dart';
import '../../../repositories/setting_repository.dart';

part 'setting_state.dart';

class SettingCubit extends Cubit<SettingState> {
  SettingCubit() : super(SettingState());

  final _repo = SettingRepository();
  final _catRepo = CategoryRepository();

  Timer? _debounce;

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      initialLoad(search: query);
    });
  }

  void setSettingType(SettingType type) {
    emit(state.copyWith(settingType: type));
  }

  Future<void> loadMore({String? search}) async {
    emit(state.copyWith(paginationStatus: SettingPaginationStatus.loading));
    await getSettingList(page: state.page + 1, search: search);
  }

  Future<void> initialLoad({
    String? search,
  }) async {
    emit(state.copyWith(status: SettingStatus.loading));
    await getSettingList(page: 1, search: search);
  }

  Future<void> getSettingList({
    required int page,
    String? search,
  }) async {
    try {
      late BaseResponse response;
      switch (state.settingType) {
        case SettingType.item:
          response = await _repo.getItemListR(page: page, search: search ?? '');
          break;
        case SettingType.mold:
          response = await _repo.getMoldListR(page: page, search: search ?? '');
          break;
        case SettingType.machine:
          response =
              await _repo.getMachineListR(page: page, search: search ?? '');
          break;
        case SettingType.category:
          response =
              await _catRepo.getCategoryListR(search: search ?? '', page: page);
          break;
        case SettingType.pro:
          response = await _repo.getProListR(page: page, search: search ?? '');
          break;
        default:
      }

      if (response.statusCode == 200) {
        final list = response.data as List<Setting>;
        List<Setting> currentList = state.settingList;

        if (page == 1) {
          currentList = list;
        } else {
          currentList.addAll(list);
        }

        emit(state.copyWith(
            status: SettingStatus.success,
            paginationStatus: SettingPaginationStatus.initial,
            settingList: currentList,
            page: page));
      } else {
        emit(state.copyWith(status: SettingStatus.failed));
      }
    } catch (e) {
      emit(state.copyWith(status: SettingStatus.failed));
    }
  }

  Future<void> deleteSetting({required String uuid}) async {
    emit(state.copyWith(settingUpdate: SettingUpdate.loading));
    try {
      late BaseResponse response;
      switch (state.settingType) {
        case SettingType.item:
          response = await _repo.deleteItemR(uuid: uuid);
          break;
        case SettingType.mold:
          response = await _repo.deleteMoldR(uuid: uuid);
          break;
        case SettingType.machine:
          response = await _repo.deleteMachineR(uuid: uuid);
          break;
        default:
      }

      if (response.statusCode == 200) {
        emit(state.copyWith(settingUpdate: SettingUpdate.updated));
        emit(state.copyWith(settingUpdate: SettingUpdate.initial));
      } else {
        emit(state.copyWith(settingUpdate: SettingUpdate.failed));
        emit(state.copyWith(settingUpdate: SettingUpdate.initial));
      }
    } catch (e) {
      emit(state.copyWith(settingUpdate: SettingUpdate.failed));
      emit(state.copyWith(settingUpdate: SettingUpdate.initial));
    }
  }
}
