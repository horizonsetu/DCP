package com.drycleanpe.app

import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Places search (PlacesService): the Maps key from the manifest plus
        // what Google needs to accept an Android-restricted key over REST.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "drycleanpe/maps")
            .setMethodCallHandler { call, result ->
                if (call.method == "config") {
                    result.success(
                        mapOf(
                            "key" to mapsKey(),
                            "androidPackage" to packageName,
                            "androidCert" to certSha1(),
                        )
                    )
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun mapsKey(): String? = try {
        packageManager.getApplicationInfo(packageName, PackageManager.GET_META_DATA)
            .metaData?.getString("com.google.android.geo.API_KEY")
    } catch (e: Exception) {
        null
    }

    /** SHA-1 of the signing certificate, e.g. "FF89E970...". */
    private fun certSha1(): String? = try {
        val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
                .signingInfo?.apkContentsSigners
        } else {
            @Suppress("DEPRECATION")
            packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNATURES).signatures
        }
        signatures?.firstOrNull()?.let { sig ->
            MessageDigest.getInstance("SHA-1").digest(sig.toByteArray())
                .joinToString("") { "%02X".format(it) }
        }
    } catch (e: Exception) {
        null
    }
}
