package com.cameraparam.camera_param_carrier

import android.app.ActivityManager
import android.content.Context
import androidx.exifinterface.media.ExifInterface
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "exif_bridge")
            .setMethodCallHandler { call, result ->
                if (call.method == "readExif") {
                    val path = call.argument<String>("path")
                    if (path == null) {
                        result.error("INVALID_ARGS", "Path is required", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val exif = ExifInterface(path)
                        val attrs = mutableMapOf<String, String>()
                        listOf(
                            ExifInterface.TAG_ISO_SPEED_RATINGS to "ISO",
                            ExifInterface.TAG_EXPOSURE_TIME to "ExposureTime",
                            ExifInterface.TAG_F_NUMBER to "FNumber",
                            ExifInterface.TAG_FOCAL_LENGTH to "FocalLength",
                            ExifInterface.TAG_MODEL to "Model",
                            ExifInterface.TAG_WHITE_BALANCE to "WhiteBalance",
                            ExifInterface.TAG_EXPOSURE_BIAS_VALUE to "ExposureBiasValue",
                        ).forEach { (tag, key) ->
                            val value = exif.getAttribute(tag)
                            if (value != null) {
                                attrs[key] = value
                            }
                        }
                        result.success(attrs)
                    } catch (e: Exception) {
                        result.error("EXIF_READ_FAILED", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "memory_info")
            .setMethodCallHandler { call, result ->
                if (call.method == "getAvailableMemory") {
                    try {
                        val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                        val info = ActivityManager.MemoryInfo()
                        am.getMemoryInfo(info)
                        val availMb = info.availMem / (1024 * 1024)
                        result.success(availMb.toDouble())
                    } catch (e: Exception) {
                        result.error("MEMORY_QUERY_FAILED", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}
