package com.arafat.mygp

import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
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
            if (call.method == "pickProfilePhoto") {
                if (pendingPhotoResult != null) {
                    result.error("BUSY", "Photo picker already active", null)
                    return@setMethodCallHandler
                }
                pendingPhotoResult = result
                val intent = Intent(Intent.ACTION_GET_CONTENT).apply {
                    type = "image/*"
                    addCategory(Intent.CATEGORY_OPENABLE)
                }
                try {
                    @Suppress("DEPRECATION")
                    startActivityForResult(
                        Intent.createChooser(intent, "Select Profile Photo"),
                        PICK_PHOTO_REQUEST,
                    )
                } catch (_: Exception) {
                    pendingPhotoResult = null
                    result.success(null)
                }
            } else {
                result.notImplemented()
            }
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
            val scaled = if (maxDim > 256) {
                val scale = 256f / maxDim.toFloat()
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
