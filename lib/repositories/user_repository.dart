import 'package:quick_change_over/models/base_response.dart';
import 'package:quick_change_over/models/role.dart';
import 'package:velocity_x/velocity_x.dart';

import '../helpers/base_repository.dart';
import '../models/user.dart';
import '../utils/api.dart';

class UserRepository extends BaseRepository {
  Future<BaseResponse> getUserListR(
      {required String search, required int page}) async {
    final response = await fetch(kApiUser, queryParameters: {
      'search': search,
      'page': page,
    });

    if (response.statusCode == 200) {
      final List<User> data =
          List.from(response.data).map((e) => User.fromJson(e)).toList();

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> getUserRoleR() async {
    final response = await fetch(kApiRoles);

    if (response.statusCode == 200) {
      final List<Role> data =
          List.from(response.data).map((e) => Role.fromJson(e)).toList();

      return BaseResponse(statusCode: response.statusCode, data: data);
    }

    return response;
  }

  Future<BaseResponse> editUserR(
      {required String uuid,
      String? name,
      String? email,
      String? password,
      int? roleId}) async {
    var params = {
      'name': name,
      'email': email,
      'password': password,
      'role_id': roleId
    };
    if (name.isEmptyOrNull) {
      params.remove('name');
    }
    if (email.isEmptyOrNull) {
      params.remove('email');
    }
    if (password.isEmptyOrNull) {
      params.remove('password');
    }
    if (roleId == null) {
      params.remove('role_id');
    }
    final response = await put('$kApiUser/$uuid', queryParameters: params);

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> addUserR(
      {required String name,
      required String email,
      required String password,
      required int roleId}) async {
    final response = await post(kApiUser, queryParameters: {
      'name': name,
      'email': email,
      'password': password,
      'role_id': roleId
    });

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> deleteUserR({required String uuid}) async {
    final response = await delete('$kApiUser/$uuid');

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }
}
