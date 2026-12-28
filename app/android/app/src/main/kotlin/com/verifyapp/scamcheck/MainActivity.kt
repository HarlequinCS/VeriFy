package com.verifyapp.scamcheck

import android.content.Intent
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

/** Passes text and images from Android's Share menu to the app. */
class MainActivity : FlutterActivity() {
    private companion object {
        const val MAX_IMAGE_BYTES = 25_000_000L
    }

    private var channel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "verify/share").apply {
            setMethodCallHandler { call, result ->
                if (call.method == "initial") read(intent) { result.success(it) } else result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        read(intent) { if (it != null) channel?.invokeMethod("shared", it) }
    }

    private fun read(source: Intent, done: (Map<String, String>?) -> Unit) {
        // Reopening from the recent apps list must not repeat an old share.
        val replayed = source.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (source.action != Intent.ACTION_SEND || replayed) return done(null)
        setIntent(Intent())

        val image = if (source.type?.startsWith("image/") == true) stream(source) else null
        if (image == null) {
            val text = source.getStringExtra(Intent.EXTRA_TEXT)
            return done(if (text == null) null else mapOf("text" to text))
        }
        thread {
            val path = runCatching { copy(image) }.getOrNull()
            // An empty path makes the app show its "couldn't read that image" message.
            runOnUiThread { done(mapOf("image" to (path ?: ""))) }
        }
    }

    @Suppress("DEPRECATION")
    private fun stream(source: Intent): Uri? =
        if (Build.VERSION.SDK_INT >= 33) {
            source.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            source.getParcelableExtra(Intent.EXTRA_STREAM)
        }

    private fun copy(image: Uri): String? {
        // Only accept content other apps lend us, never our own private files.
        // The part before "@" is an Android user number, which could hide our own name.
        val owner = image.authority?.substringAfterLast('@') ?: return null
        if (image.scheme != "content" || owner.startsWith(packageName)) return null
        val file = File(cacheDir, "shared-image")
        val input = contentResolver.openInputStream(image) ?: return null
        input.use { from ->
            file.outputStream().use { to ->
                val buffer = ByteArray(65536)
                var total = 0L
                while (true) {
                    val count = from.read(buffer)
                    if (count < 0) break
                    total += count
                    if (total > MAX_IMAGE_BYTES) {
                        file.delete()
                        return null
                    }
                    to.write(buffer, 0, count)
                }
            }
        }
        return file.path
    }
}
