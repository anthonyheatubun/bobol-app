class SyncUiStatus {
  const SyncUiStatus({
    required this.isNetworkUp,
    required this.isServerReachable,
    required this.pendingCount,
    this.lastSyncAt,
    this.lastError,
  });

  final bool isNetworkUp;
  final bool isServerReachable;
  final int pendingCount;
  final DateTime? lastSyncAt;
  final String? lastError;

  bool get hasPending => pendingCount > 0;

  String get label {
    if (!isNetworkUp) return 'Tanpa jaringan';
    if (!isServerReachable) return 'Server tidak respons';
    if (hasPending) return 'Antri $pendingCount';
    return 'Tersinkron';
  }

  SyncUiStatus copyWith({
    bool? isNetworkUp,
    bool? isServerReachable,
    int? pendingCount,
    DateTime? lastSyncAt,
    String? lastError,
    bool clearError = false,
  }) {
    return SyncUiStatus(
      isNetworkUp: isNetworkUp ?? this.isNetworkUp,
      isServerReachable: isServerReachable ?? this.isServerReachable,
      pendingCount: pendingCount ?? this.pendingCount,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}
