/// Maps raw exceptions to short Bahasa Indonesia messages for UI.
String friendlyErrorMessage(Object error) {
  final raw = error.toString();
  final lower = raw.toLowerCase();

  if (lower.contains('username atau password salah') ||
      lower.contains('password salah')) {
    return 'Username/password salah. Pastikan jam perangkat benar (WIB), lalu ketuk ikon refresh password.';
  }
  if (lower.contains('token rilis belum') ||
      lower.contains('bobol_gh_release_token')) {
    return 'Build ini belum punya token rilis private. Build ulang dengan BOBOL_GH_RELEASE_TOKEN.';
  }
  if (lower.contains('tanda tangan tidak cocok') ||
      lower.contains('signing')) {
    return 'APK ditolak karena tanda tangan tidak cocok dengan app terpasang.';
  }
  if (lower.contains('401') && lower.contains('github')) {
    return 'Token rilis GitHub ditolak. Periksa fine-grained PAT (Contents: Read).';
  }
  if (lower.contains('belum login') ||
      lower.contains('session habis') ||
      lower.contains('unauthorized') ||
      lower.contains('401')) {
    return 'Sesi habis atau belum masuk. Login dulu untuk lanjut.';
  }
  if (lower.contains('socketexception') ||
      lower.contains('failed host lookup') ||
      lower.contains('network is unreachable') ||
      lower.contains('connection refused') ||
      lower.contains('connection reset')) {
    return 'Tidak ada koneksi. Coba lagi saat online.';
  }
  if (lower.contains('timeout') || lower.contains('timed out')) {
    return 'Server lambat merespons. Coba lagi sebentar.';
  }
  if (lower.contains('certificate') || lower.contains('handshake')) {
    return 'Koneksi aman gagal. Periksa URL server.';
  }

  var cleaned = raw
      .replaceFirst(RegExp(r'^(Exception|StateError|DioException|Error):\s*'), '')
      .replaceFirst(RegExp(r'^DioException\s\[[^\]]+\]:\s*'), '')
      .trim();
  if (cleaned.isEmpty) {
    return 'Terjadi kesalahan. Coba lagi.';
  }
  if (cleaned.length > 140) {
    return 'Terjadi kesalahan. Tarik untuk refresh atau coba lagi.';
  }
  return cleaned;
}

bool isAuthRelatedError(Object error) {
  final lower = error.toString().toLowerCase();
  return lower.contains('belum login') ||
      lower.contains('session habis') ||
      lower.contains('unauthorized') ||
      lower.contains('401');
}
