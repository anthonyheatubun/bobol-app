class AppReleaseInfo {
  const AppReleaseInfo({
    required this.versionName,
    required this.buildNumber,
    required this.apkAsset,
    required this.changelog,
    this.apkAssetId,
  });

  final String versionName;
  final int buildNumber;

  /// Nama file asset di private GitHub Release (bukan URL publik).
  final String apkAsset;

  final String changelog;

  /// Diisi service setelah resolve dari GitHub Releases API.
  final int? apkAssetId;

  AppReleaseInfo copyWith({int? apkAssetId}) {
    return AppReleaseInfo(
      versionName: versionName,
      buildNumber: buildNumber,
      apkAsset: apkAsset,
      changelog: changelog,
      apkAssetId: apkAssetId ?? this.apkAssetId,
    );
  }

  factory AppReleaseInfo.fromJson(Map<String, dynamic> json) {
    final versionName = json['version_name'];
    final buildNumber = json['build_number'];
    final apkAsset = json['apk_asset'] ?? json['apk_url'];
    if (versionName is! String || versionName.isEmpty) {
      throw const FormatException('version.json: version_name tidak valid');
    }
    if (buildNumber is! num) {
      throw const FormatException('version.json: build_number tidak valid');
    }
    if (apkAsset is! String || apkAsset.isEmpty) {
      throw const FormatException('version.json: apk_asset tidak valid');
    }
    // Jika masih ada URL lama, ambil basename-nya saja.
    final assetName = apkAsset.contains('/')
        ? apkAsset.split('/').last
        : apkAsset;
    return AppReleaseInfo(
      versionName: versionName,
      buildNumber: buildNumber.toInt(),
      apkAsset: assetName,
      changelog: (json['changelog'] as String?) ?? '',
    );
  }
}
