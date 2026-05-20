package com.cameraparam.camera_param_carrier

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

                        // ISO: prefer PHOTOGRAPHIC_SENSITIVITY (EXIF 2.3), fallback to ISO_SPEED_RATINGS
                        val iso = exif.getAttribute(ExifInterface.TAG_PHOTOGRAPHIC_SENSITIVITY)
                            ?: exif.getAttribute(ExifInterface.TAG_ISO_SPEED_RATINGS)
                        if (iso != null) attrs["ISO"] = iso

                        // Exposure time
                        exif.getAttribute(ExifInterface.TAG_EXPOSURE_TIME)?.let {
                            attrs["ExposureTime"] = parseRational(it)
                        }

                        // F-number (aperture)
                        exif.getAttribute(ExifInterface.TAG_F_NUMBER)?.let {
                            attrs["FNumber"] = parseRational(it)
                        }

                        // Aperture value (APEX) as fallback
                        exif.getAttribute(ExifInterface.TAG_APERTURE_VALUE)?.let {
                            attrs["ApertureValue"] = parseRational(it)
                        }

                        // Focal length (actual)
                        exif.getAttribute(ExifInterface.TAG_FOCAL_LENGTH)?.let {
                            attrs["FocalLength"] = parseRational(it)
                        }

                        // Focal length in 35mm film (equivalent)
                        exif.getAttribute(ExifInterface.TAG_FOCAL_LENGTH_IN_35MM_FILM)?.let {
                            attrs["FocalLengthIn35mmFilm"] = parseRational(it)
                        }

                        // Model and Make
                        exif.getAttribute(ExifInterface.TAG_MODEL)?.let { attrs["Model"] = it }
                        exif.getAttribute(ExifInterface.TAG_MAKE)?.let { attrs["Make"] = it }

                        // White balance: 0 = auto, 1 = manual
                        exif.getAttribute(ExifInterface.TAG_WHITE_BALANCE)?.let {
                            attrs["WhiteBalance"] = it
                        }

                        // Exposure bias
                        exif.getAttribute(ExifInterface.TAG_EXPOSURE_BIAS_VALUE)?.let {
                            attrs["ExposureBiasValue"] = parseRational(it)
                        }

                        // Try to get color temperature from custom tags
                        // Some devices store it in MakerNote or other custom tags
                        // We'll try common locations
                        try {
                            val colorTemp = exif.getAttribute("ColorTemperature")
                                ?: exif.getAttribute("ColorTemp")
                            if (colorTemp != null) {
                                attrs["ColorTemperature"] = colorTemp
                            }
                        } catch (_: Exception) {}

                        result.success(attrs)
                    } catch (e: Exception) {
                        result.error("EXIF_READ_FAILED", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    /**
     * Parse EXIF rational format (e.g., "6000/1000" -> "6.0")
     * Returns the original value if it's not in rational format
     */
    private fun parseRational(value: String): String {
        return try {
            if (value.contains("/")) {
                val parts = value.split("/")
                if (parts.size == 2) {
                    val numerator = parts[0].toDoubleOrNull() ?: return value
                    val denominator = parts[1].toDoubleOrNull() ?: return value
                    if (denominator != 0.0) {
                        val result = numerator / denominator
                        // Format nicely: integer if whole number, otherwise 1 decimal
                        if (result == result.toLong().toDouble()) {
                            result.toLong().toString()
                        } else {
                            String.format("%.1f", result).removeSuffix(".0")
                        }
                    } else value
                } else value
            } else value
        } catch (_: Exception) {
            value
        }
    }
}
