class Role {
  int id = -1;
  String displayName = '';
  String name = '';
  String createdAt = '';
  String updatedAt = '';

  Role({
    this.id = -1,
    this.displayName = '',
    this.name = '',
    this.createdAt = '',
    this.updatedAt = '',
  });

  Role.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? -1;
    displayName = json['display_name'] ?? '';
    name = json['name'] ?? '';
    createdAt = json['created_at'] ?? '';
    updatedAt = json['updated_at'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['display_name'] = displayName;
    data['name'] = name;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
