class TimerLog {
  final int? id;
  final String timestamp;
  final int targetTime;
  final int actualTime;
  final int diff;
  final String noodleName;

  TimerLog({
    this.id,
    required this.timestamp,
    required this.targetTime,
    required this.actualTime,
    required this.diff,
    required this.noodleName,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'timestamp': timestamp,
        'target_time': targetTime,
        'actual_time': actualTime,
        'diff': diff,
        'noodle_name': noodleName,
      };

  factory TimerLog.fromMap(Map<String, dynamic> map) => TimerLog(
        id: map['id'] as int?,
        timestamp: map['timestamp'] as String,
        targetTime: map['target_time'] as int,
        actualTime: map['actual_time'] as int,
        diff: map['diff'] as int,
        noodleName: map['noodle_name'] as String,
      );
}
