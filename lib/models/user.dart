import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 0)
class User {
  @HiveField(0)
  int id = -1;

  @HiveField(1)
  String uuid = '';

  @HiveField(2)
  int roleId = -1;

  @HiveField(3)
  String name = '';

  @HiveField(4)
  String email = '';

  @HiveField(5)
  String avatar = '';

  @HiveField(6)
  String emailVerifiedAt = '';

  @HiveField(7)
  String createdAt = '';

  @HiveField(8)
  String updatedAt = '';

  @HiveField(9)
  String roleName = '';

  User(
      {this.id = -1,
      this.uuid = '',
      this.roleId = -1,
      this.name = '',
      this.email = '',
      this.avatar = '',
      this.emailVerifiedAt = '',
      this.createdAt = '',
      this.updatedAt = '',
      this.roleName = ''});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? -1;
    uuid = json['uuid'] ?? '';
    roleId = json['role_id'] ?? -1;
    name = json['name'] ?? '';
    email = json['email'] ?? '';
    avatar = json['avatar'] ?? '';
    emailVerifiedAt = json['email_verified_at'] ?? '';
    createdAt = json['created_at'] ?? '';
    updatedAt = json['updated_at'] ?? '';
    roleName = json['role_name'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['uuid'] = uuid;
    data['role_id'] = roleId;
    data['name'] = name;
    data['email'] = email;
    data['avatar'] = avatar;
    data['email_verified_at'] = emailVerifiedAt;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['role_name'] = roleName;
    return data;
  }
}
