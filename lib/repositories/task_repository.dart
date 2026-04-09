import 'package:intl/intl.dart';
import 'package:quick_change_over/models/base_response.dart';
import 'package:quick_change_over/models/task.dart';
import 'package:quick_change_over/models/task_summary.dart';

import '../helpers/base_repository.dart';
import '../utils/api.dart';

class TaskRepository extends BaseRepository {
  Future<BaseResponse> getTaskListR(
      {required int page, required DateTime dateTime}) async {
    final date = DateFormat('yyyy-MM-dd').format(dateTime);
    final response = await fetch(kApiTask, queryParameters: {
      'page': page,
      'start_at': date,
    });

    if (response.statusCode == 200) {
      final List<Task> data =
          List.from(response.data).map((e) => Task.fromJson(e)).toList();

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> getTaskDetailR({required String taskId}) async {
    final response = await fetch('$kApiTask/$taskId');

    if (response.statusCode == 200) {
      final Task data = Task.fromJson(response.data);

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> getTaskSummaryR({required DateTime date}) async {
    final dateFormated = DateFormat('yyyy-MM-dd').format(date);
    final response = await fetch(kApiTaskSummary,
        queryParameters: {'start_at': dateFormated});

    if (response.statusCode == 200) {
      final TaskSummary data = TaskSummary.fromJson(response.data);

      return BaseResponse(
        statusCode: response.statusCode,
        data: data,
      );
    }

    return response;
  }

  Future<BaseResponse> addTaskR(
      {required int moldId,
      required int itemId,
      required int machineId,
      required int categoryId,
      required String date,
      String? pro}) async {
    final response = await post(kApiTask,
        queryParameters: {
          'mold_id': moldId,
          'item_id': itemId,
          'machine_id': machineId,
          'category_id': categoryId,
          'start_at': date,
          'pro':pro ?? 'Naik Turun Cetakan',
        },
        activateToast: false);

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> editTaskR(
      {required String taskId,
      required int moldId,
      required int itemId,
      required int machineId,
      required int categoryId,
      required String date,
      required String pro}) async {
    final response = await put('$kApiTask/$taskId',
        queryParameters: {
          'mold_id': moldId,
          'item_id': itemId,
          'machine_id': machineId,
          'category_id': categoryId,
          'start_at': date,
          'pro':pro,
        },
        activateToast: false);

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> editSnoozedR({required String uuid}) async {
    final response = await post('$kApiSnoozedSubtask/$uuid');

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> cancelTask({required String uuid}) async {
    final response =
        await post(kApiCancelTask, queryParameters: {'uuid': uuid});

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> deleteTask({required String uuid}) async {
    final response = await delete('$kApiTask/$uuid');

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> editNoteR({
    required String subtaskUuid,
    required String taskUuid,
    required int roleId,
    required String note,
  }) async {
    late BaseResponse response;
    if (roleId == 1) {
      response = await put('$kApiTask/$taskUuid', queryParameters: {
        'note': note,
      });
    } else {
      response =
          await post('$kApiUserSubtaskNote/$subtaskUuid', queryParameters: {
        'note': note,
      });
    }

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> startSubtaskR({
    required String subtaskUuid,
    required int userId,
  }) async {
    BaseResponse response = await post(kApiStartSubtask, queryParameters: {
      'uuid': subtaskUuid,
      'userId': userId,
    });

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> endSubtaskR({
    required String subtaskUuid,
  }) async {
    BaseResponse response = await post(kApiEndSubtask, queryParameters: {
      'uuid': subtaskUuid,
    });

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> invalidSubtaskR({
    required String subtaskUuid,
  }) async {
    BaseResponse response = await post('$kApiInvalidSubtask/$subtaskUuid');

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> updateAdditionalTime({
    required String subtaskUuid,
    required int time,
  }) async {
    BaseResponse response =
        await post('$kApiUpdateAdditionalTime/$subtaskUuid', queryParameters: {
      'additional_time': time,
    });

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }

  Future<BaseResponse> storeNotif({
    required int notifType,
    required int roleId,
    required int subtaskId,
    required String notifyAt,
    required int additionalTime,
  }) async {
    BaseResponse response = await post(kApiStoreNotif, queryParameters: {
      'notif_type': notifType,
      'role_id': roleId,
      'user_sub_task_id': subtaskId,
      'notify_at': notifyAt,
      'additional_time': additionalTime,
    });

    if (response.statusCode == 200) {
      return BaseResponse(
        statusCode: response.statusCode,
      );
    }

    return response;
  }
}
