import 'package:quick_change_over/models/base_response.dart';

import '../helpers/base_repository.dart';
import '../models/setting.dart';
import '../utils/api.dart';

class SettingRepository extends BaseRepository {
  Future<BaseResponse> getItemListR(
      {required String search, required int page}) async {
    final response = await fetch(kApiItem, queryParameters: {
      'search': search,
      'page': page,
    });

    if (response.statusCode == 200) {
      final List<Setting> data =
          List.from(response.data).map((e) => Setting.fromJson(e)).toList();

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> getMachineListR(
      {required String search, required int page}) async {
    final response = await fetch(kApiMachine, queryParameters: {
      'search': search,
      'page': page,
    });

    if (response.statusCode == 200) {
      final List<Setting> data =
          List.from(response.data).map((e) => Setting.fromJson(e)).toList();

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> getMoldListR(
      {required String search, required int page}) async {
    final response = await fetch(kApiMold, queryParameters: {
      'search': search,
      'page': page,
    });

    if (response.statusCode == 200) {
      final List<Setting> data =
          List.from(response.data).map((e) => Setting.fromJson(e)).toList();

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> getProListR(
      {required String search, required int page}) async {
    final response = await fetch(kApiPro, queryParameters: {
      'search': search,
      'page': page,
    });

    if (response.statusCode == 200) {
      final List<Setting> data =
          List.from(response.data).map((e) => Setting.fromJson(e)).toList();

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }


  Future<BaseResponse> editItemR(
      {required String itemUuid, required String name}) async {
    final response =
        await put('$kApiItem/$itemUuid', queryParameters: {'name': name});

    if (response.statusCode == 200) {
      final Setting data = Setting.fromJson(response.data);

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> editMachineR(
      {required String machineUuid, required String name}) async {
    final response =
        await put('$kApiMachine/$machineUuid', queryParameters: {'name': name});

    if (response.statusCode == 200) {
      final Setting data = Setting.fromJson(response.data);

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> editMoldR(
      {required String moldUuid, required String name}) async {
    final response =
        await put('$kApiMold/$moldUuid', queryParameters: {'name': name});

    if (response.statusCode == 200) {
      final Setting data = Setting.fromJson(response.data);

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> addItemR({required String name}) async {
    final response = await post(kApiItem, queryParameters: {'name': name});

    if (response.statusCode == 200) {
      final Setting data = Setting.fromJson(response.data);

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> addMachineR({required String name}) async {
    final response = await post(kApiMachine, queryParameters: {'name': name});

    if (response.statusCode == 200) {
      final Setting data = Setting.fromJson(response.data);

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> addMoldR({required String name}) async {
    final response = await post(kApiMold, queryParameters: {'name': name});

    if (response.statusCode == 200) {
      final Setting data = Setting.fromJson(response.data);

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> deleteItemR({required String uuid}) async {
    final response = await delete('$kApiItem/$uuid');

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> deleteMachineR({required String uuid}) async {
    final response = await delete('$kApiMachine/$uuid');

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> deleteMoldR({required String uuid}) async {
    final response = await delete('$kApiMold/$uuid');

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }
}
