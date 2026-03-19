class UserSettings {
  final int customTimerSeconds;
  final bool notifyOrderStatus;
  final bool notifyDeals;
  final String displayName;

  UserSettings({
    this.customTimerSeconds = 180,
    this.notifyOrderStatus = true,
    this.notifyDeals = false,
    this.displayName = 'Noodle Lover',
  });

  Map<String, dynamic> toMap() => {
        'id': 1,
        'custom_timer_seconds': customTimerSeconds,
        'notify_order_status': notifyOrderStatus ? 1 : 0,
        'notify_deals': notifyDeals ? 1 : 0,
        'display_name': displayName,
      };

  factory UserSettings.fromMap(Map<String, dynamic> map) => UserSettings(
        customTimerSeconds: map['custom_timer_seconds'] as int? ?? 180,
        notifyOrderStatus: (map['notify_order_status'] as int? ?? 1) == 1,
        notifyDeals: (map['notify_deals'] as int? ?? 0) == 1,
        displayName: map['display_name'] as String? ?? 'Noodle Lover',
      );

  UserSettings copyWith({
    int? customTimerSeconds,
    bool? notifyOrderStatus,
    bool? notifyDeals,
    String? displayName,
  }) =>
      UserSettings(
        customTimerSeconds: customTimerSeconds ?? this.customTimerSeconds,
        notifyOrderStatus: notifyOrderStatus ?? this.notifyOrderStatus,
        notifyDeals: notifyDeals ?? this.notifyDeals,
        displayName: displayName ?? this.displayName,
      );
}
