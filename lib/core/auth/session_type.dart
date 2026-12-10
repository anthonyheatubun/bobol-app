/// Bagaimana user masuk ke app.
///
/// [offline] — login lokal (default admin/admin). Tidak sync ke server.
/// [hybrid] — login server (owner). Sync & API seperti sebelumnya.
enum SessionType {
  offline,
  hybrid;

  static SessionType? tryParse(String? raw) {
    switch (raw) {
      case 'offline':
        return SessionType.offline;
      case 'hybrid':
        return SessionType.hybrid;
      default:
        return null;
    }
  }

  String get storageValue => name;

  bool get isOffline => this == SessionType.offline;
  bool get isHybrid => this == SessionType.hybrid;
}
