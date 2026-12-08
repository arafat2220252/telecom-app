package com.arafat.mygp

import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import kotlin.math.max

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val PHOTO_CHANNEL = "com.arafat.mygp/photo_picker"
        private const val PICK_PHOTO_REQUEST = 4091
    }

    private var pendingPhotoResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PHOTO_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "pickProfilePhoto" -> handlePickPhoto(result)
                "saveLocalProfilePhoto" -> {
                    val phone = call.argument<String>("phone") ?: "default"
                    val bytes = call.argument<ByteArray>("bytes")
                    if (bytes == null || bytes.isEmpty()) {
                        result.success(false)
                    } else {
                        result.success(savePhotoToLocalStorage(phone, bytes))
                    }
                }
                "loadLocalProfilePhoto" -> {
                    val phone = call.argument<String>("phone") ?: "default"
                    result.success(loadPhotoFromLocalStorage(phone))
                }
                "clearLocalProfilePhoto" -> {
                    val phone = call.argument<String>("phone") ?: "default"
                    result.success(clearPhotoFromLocalStorage(phone))
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun handlePickPhoto(result: MethodChannel.Result) {
        if (pendingPhotoResult != null) {
            result.error("BUSY", "Photo picker already active", null)
            return
        }
        pendingPhotoResult = result
        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            // Allow browsing local device storage & gallery on Android 13+
            Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                type = "image/*"
                addCategory(Intent.CATEGORY_OPENABLE)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
        } else {
            Intent(Intent.ACTION_GET_CONTENT).apply {
                type = "image/*"
                addCategory(Intent.CATEGORY_OPENABLE)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
        }
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(
                Intent.createChooser(intent, "Select Profile Photo from Device Storage"),
                PICK_PHOTO_REQUEST,
            )
        } catch (_: Exception) {
            try {
                val fallback = Intent(
                    Intent.ACTION_PICK,
                    MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
                )
                @Suppress("DEPRECATION")
                startActivityForResult(fallback, PICK_PHOTO_REQUEST)
            } catch (_: Exception) {
                pendingPhotoResult = null
                result.success(null)
            }
        }
    }

    private fun localPhotoFile(phone: String): File {
        val safePhone = phone.replace(Regex("[^0-9a-zA-Z_-]"), "")
            .ifEmpty { "default" }
        val dir = File(filesDir, "profile_photos")
        if (!dir.exists()) dir.mkdirs()
        return File(dir, "avatar_$safePhone.jpg")
    }

    private fun savePhotoToLocalStorage(phone: String, bytes: ByteArray): Boolean {
        return try {
            localPhotoFile(phone).writeBytes(bytes)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun loadPhotoFromLocalStorage(phone: String): ByteArray? {
        return try {
            val file = localPhotoFile(phone)
            if (file.exists() && file.length() > 0) file.readBytes() else null
        } catch (_: Exception) {
            null
        }
    }

    private fun clearPhotoFromLocalStorage(phone: String): Boolean {
        return try {
            val file = localPhotoFile(phone)
            if (file.exists()) file.delete() else true
        } catch (_: Exception) {
            false
        }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != PICK_PHOTO_REQUEST) return

        val callback = pendingPhotoResult ?: return
        pendingPhotoResult = null

        if (resultCode != Activity.RESULT_OK || data?.data == null) {
            callback.success(null)
            return
        }

        val uri = data.data!!
        Thread {
            val bytes = decodeAndResizeImage(uri)
            runOnUiThread {
                callback.success(bytes)
            }
        }.start()
    }

    private fun decodeAndResizeImage(uri: Uri): ByteArray? {
        return try {
            val input = contentResolver.openInputStream(uri) ?: return null
            val original = input.use { BitmapFactory.decodeStream(it) } ?: return null
            val maxDim = max(original.width, original.height)
            val scaled = if (maxDim > 320) {
                val scale = 320f / maxDim.toFloat()
                val targetW = (original.width * scale).toInt().coerceAtLeast(1)
                val targetH = (original.height * scale).toInt().coerceAtLeast(1)
                Bitmap.createScaledBitmap(original, targetW, targetH, true).also {
                    if (it != original) original.recycle()
                }
            } else {
                original
            }
            val out = ByteArrayOutputStream()
            scaled.compress(Bitmap.CompressFormat.JPEG, 82, out)
            scaled.recycle()
            out.toByteArray()
        } catch (_: Exception) {
            null
        }
    }
}
