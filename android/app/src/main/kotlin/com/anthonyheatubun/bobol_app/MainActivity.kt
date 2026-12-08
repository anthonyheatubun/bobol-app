package com.anthonyheatubun.bobol_app

import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayInputStream
import java.io.File
import java.security.MessageDigest
import java.security.cert.CertificateFactory
import java.security.cert.X509Certificate

class MainActivity : FlutterActivity() {
    private val channelName = "bobol/apk_security"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getAppSigningSha256" -> {
                        try {
                            result.success(appSigningSha256())
                        } catch (e: Exception) {
                            result.error("sign_error", e.message, null)
                        }
                    }
                    "verifyApkSigningSha256" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrBlank()) {
                            result.error("bad_args", "path wajib", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val appSha = appSigningSha256()
                            val apkSha = apkSigningSha256(File(path))
                            result.success(appSha != null && appSha == apkSha)
                        } catch (e: Exception) {
                            result.error("verify_error", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun appSigningSha256(): String? {
        val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val info = packageManager.getPackageInfo(
                packageName,
                PackageManager.GET_SIGNING_CERTIFICATES,
            )
            info.signingInfo?.apkContentsSigners
        } else {
            @Suppress("DEPRECATION")
            packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNATURES).signatures
        }
        val first = signatures?.firstOrNull() ?: return null
        return sha256Hex(first.toByteArray())
    }

    private fun apkSigningSha256(apk: File): String? {
        if (!apk.exists()) return null
        val archive = packageManager.getPackageArchiveInfo(
            apk.absolutePath,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                PackageManager.GET_SIGNING_CERTIFICATES
            } else {
                @Suppress("DEPRECATION")
                PackageManager.GET_SIGNATURES
            },
        ) ?: return null

        val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            archive.signingInfo?.apkContentsSigners
        } else {
            @Suppress("DEPRECATION")
            archive.signatures
        }
        val first = signatures?.firstOrNull() ?: return null
        return sha256Hex(first.toByteArray())
    }

    private fun sha256Hex(signatureBytes: ByteArray): String {
        // Signature.toByteArray() is already the encoded cert for Android signing.
        val cert = try {
            val factory = CertificateFactory.getInstance("X509")
            factory.generateCertificate(ByteArrayInputStream(signatureBytes)) as X509Certificate
            signatureBytes
        } catch (_: Exception) {
            signatureBytes
        }
        val digest = MessageDigest.getInstance("SHA-256").digest(cert)
        return digest.joinToString("") { "%02x".format(it) }
    }
}
