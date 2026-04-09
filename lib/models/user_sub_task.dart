import 'user.dart';

class UserSubTask {
  int id = -1;
  String uuid = '';
  int taskId = -1;
  int subTaskId = -1;
  int roleId = -1;
  int? index;
  String name = '';
  String note = '';
  bool isPreparation = false;
  bool isParallel = false;
  int standardTime = 0;
  int additionalTime = 0;
  bool isNotif = true;
  bool isSnoozed = false;
  String? notifAt;
  String? startAt;
  String? startedAt;
  String? endedAt;
  String? createdAt;
  String? updatedAt;
  Role? role;

  UserSubTask(
      {this.id = -1,
      this.uuid = '',
      this.taskId = -1,
      this.subTaskId = -1,
      this.roleId = -1,
      this.index,
      this.name = '',
      this.note = '',
      this.isPreparation = false,
      this.isParallel = false,
      this.standardTime = 0,
      this.additionalTime = 0,
      this.isNotif = true,
      this.isSnoozed = false,
      this.notifAt,
      this.startAt,
      this.startedAt,
      this.endedAt,
      this.createdAt,
      this.updatedAt,
      this.role});

  UserSubTask.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? -1;
    uuid = json['uuid'] ?? '';
    taskId = json['task_id'] ?? -1;
    subTaskId = json['sub_task_id'] ?? -1;
    roleId = json['role_id'] ?? -1;
    index = json['index'];
    name = json['name'] ?? '';
    note = json['note'] ?? '';
    isPreparation = json['is_preparation'] ?? false;
    isParallel = json['is_parallel'] ?? false;
    standardTime = json['standard_time'] ?? 0;
    additionalTime = json['additional_time'] ?? 0;
    isNotif = json['is_notif'] ?? true;
    isSnoozed = json['is_snoozed'] ?? false;
    notifAt = json['notif_at'];
    startAt = json['start_at'];
    startedAt = json['started_at'];
    endedAt = json['ended_at'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    role = json['role'] != null ? Role.fromJson(json['role']) : Role();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['uuid'] = uuid;
    data['task_id'] = taskId;
    data['sub_task_id'] = subTaskId;
    data['role_id'] = roleId;
    data['index'] = index;
    data['name'] = name;
    data['note'] = note;
    data['is_preparation'] = isPreparation;
    data['is_parallel'] = isParallel;
    data['standard_time'] = standardTime;
    data['additional_time'] = additionalTime;
    data['is_notif'] = isNotif;
    data['is_snoozed'] = isSnoozed;
    data['notif_at'] = notifAt;
    data['start_at'] = startAt;
    data['started_at'] = startedAt;
    data['ended_at'] = endedAt;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (role != null) {
      data['role'] = role!.toJson();
    }
    return data;
  }
}

class Role {
  int id = -1;
  String name = '';
  String displayName = '';
  List<User>? users;

  Role({this.id = -1, this.name = '', this.displayName = '', this.users});

  Role.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? -1;
    name = json['name'] ?? '';
    displayName = json['display_name'] ?? '';
    if (json['users'] != null) {
      users = <User>[];
      json['users'].forEach((v) {
        users!.add(User.fromJson(v));
      });
    } else {
      users = <User>[];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['display_name'] = displayName;
    if (users != null) {
      data['users'] = users!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
