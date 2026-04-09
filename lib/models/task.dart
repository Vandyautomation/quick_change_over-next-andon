import 'user_sub_task.dart';

class Task {
  int id = -1;
  String uuid = '';
  int index = -1;
  String moldName = '';
  int taskRoleId = -1;
  int standardTime = -1;
  int isParalel = -1;
  int categoryId = -1;
  int moldId = -1;
  int itemId = -1;
  int machineId = -1;
  String note = '';
  bool isSnoozed = false;
  String category = '';
  String item = '';
  String machine = '';
  String status = '';
  String startAt = '';
  String endedAt = '';
  List<UserSubTask>? subtasks;
  String startedAt = '';
  String createdAt = '';
  String updatedAt = '';
  String pro = '';

  Task(
      {this.id = -1,
      this.uuid = '',
      this.categoryId = -1,
      this.index = -1,
      this.moldName = '',
      this.taskRoleId = -1,
      this.standardTime = -1,
      this.isParalel = -1,
      this.moldId = -1,
      this.itemId = -1,
      this.machineId = -1,
      this.note = '',
      this.isSnoozed = false,
      this.category = '',
      this.item = '',
      this.machine = '',
      this.status = '',
      this.startAt = '',
      this.endedAt = '',
      this.subtasks,
      this.startedAt = '',
      this.createdAt = '',
      this.updatedAt = '',
      this.pro = ''});

  Task.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? -1;
    uuid = json['uuid'] ?? '';
    categoryId = json['category_id'] ?? -1;
    index = json['index'] ?? -1;
    moldName = json['mold_name'] ?? '';
    taskRoleId = json['task_role_id'] ?? -1;
    standardTime = json['standard_time'] ?? -1;
    isParalel = json['is_paralel'] ?? -1;
    moldId = json['mold_id'] ?? -1;
    itemId = json['item_id'] ?? -1;
    machineId = json['machine_id'] ?? -1;
    note = json['note'] ?? '';
    isSnoozed = json['is_snoozed'] ?? false;
    category = json['category_name'] ?? '';
    item = json['item_name'] ?? '';
    machine = json['machine_name'] ?? '';
    status = json['status'] ?? '';
    startAt = json['start_at'] ?? '';
    endedAt = json['ended_at'] ?? '';
    if (json['user_sub_tasks'] != null) {
      subtasks = <UserSubTask>[];
      json['user_sub_tasks'].forEach((v) {
        subtasks!.add(UserSubTask.fromJson(v));
      });
    } else {
      subtasks = <UserSubTask>[];
    }
    startedAt = json['started_at'] ?? '';
    createdAt = json['created_at'] ?? '';
    updatedAt = json['updated_at'] ?? '';
    pro = json['pro'] ?? '';
  }
}
