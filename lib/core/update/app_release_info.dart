class AppReleaseInfo {
  const AppReleaseInfo({
    required this.versionName,
    required this.buildNumber,
    required this.apkUrl,
    required this.changelog,
  });

  final String versionName;
  final int buildNumber;
  final String apkUrl;
  final String changelog;

  factory AppReleaseInfo.fromJson(Map<String, dynamic> json) {
    final versionName = json['version_name'];
    final buildNumber = json['build_number'];
    final apkUrl = json['apk_url'];
    if (versionName is! String || versionName.isEmpty) {
      throw const FormatException('version.json: version_name tidak valid');
    }
    if (buildNumber is! num) {
      throw const FormatException('version.json: build_number tidak valid');
    }
    if (apkUrl is! String || apkUrl.isEmpty) {
      throw const FormatException('version.json: apk_url tidak valid');
    }
    return AppReleaseInfo(
      versionName: versionName,
      buildNumber: buildNumber.toInt(),
      apkUrl: apkUrl,
      changelog: (json['changelog'] as String?) ?? '',
    );
  }
}
