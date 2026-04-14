class DashboardStats {
  DashboardStats({
    required this.pendingApprovals,
    required this.unreadMessages,
    required this.refreshHits,
    required this.tokenState,
    required this.note,
    required this.lastUpdatedAt,
  });

  final int pendingApprovals;
  final int unreadMessages;
  final int refreshHits;
  final String tokenState;
  final String note;
  final DateTime lastUpdatedAt;

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      pendingApprovals: (json['pendingApprovals'] as num?)?.toInt() ?? 0,
      unreadMessages: (json['unreadMessages'] as num?)?.toInt() ?? 0,
      refreshHits: (json['refreshHits'] as num?)?.toInt() ?? 0,
      tokenState: json['tokenState'] as String? ?? '',
      note: json['note'] as String? ?? '',
      lastUpdatedAt:
          DateTime.tryParse(json['lastUpdatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
