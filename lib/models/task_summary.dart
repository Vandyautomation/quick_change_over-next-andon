class TaskSummary {
  int totalFinished = -1;
  String totalTime = '';

  TaskSummary({
    this.totalFinished = -1,
    this.totalTime = '',
  });

  TaskSummary.fromJson(Map<String, dynamic> json) {
    totalFinished = json['total_finished'] ?? -1;
    totalTime = json['total_time'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total_finished'] = totalFinished;
    data['total_time'] = totalTime;
    return data;
  }
}
