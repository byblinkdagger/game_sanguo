package cn.sanguo.sanguo

import android.media.AudioAttributes
import android.media.SoundPool
import android.app.PictureInPictureParams
import android.content.Intent
import android.content.ClipData
import androidx.core.content.FileProvider
import java.io.File
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.os.Build
import android.util.Rational
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null

    private var pool: SoundPool? = null
    private val sounds = mutableMapOf<String, Int>()
    private var stream = 0
    private var pending = 0

    private fun cue(name: String) {
        pending = 0
        if (name == "stop") {
            pool?.stop(stream)
            return
        }
        if (name !in listOf("hit", "critical", "skill", "loot")) return
        val audio = pool ?: SoundPool.Builder().setMaxStreams(1)
            .setAudioAttributes(AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_GAME)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build())
            .build().also {
                pool = it
                it.setOnLoadCompleteListener { player, id, status ->
                    if (player == pool && pending == id && status == 0) {
                        pending = 0
                        stream = player.play(id, 1f, 1f, 1, 0, 1f)
                    }
                }
            }
        val sample = sounds[name]
        if (sample == null) {
            pending = assets.openFd("flutter_assets/assets/$name.wav").use { audio.load(it, 1) }
            if (pending != 0) sounds[name] = pending
        } else {
            stream = audio.play(sample, 1f, 1f, 1, 0, 1f)
        }
    }

    override fun onDestroy() {
        pool?.release()
        pool = null
        super.onDestroy()
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        channel = MethodChannel(engine.dartExecutor.binaryMessenger, "sanguo/window")
        channel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "cue" -> {
                    runCatching { cue(call.arguments as String) }
                    result.success(null)
                }
                "shareImage" -> result.success(runCatching {
                    val dir = File(cacheDir, "honors").apply { mkdirs() }
                    val expiry = System.currentTimeMillis() - 86400000L
                    dir.listFiles()?.filter { it.lastModified() < expiry }?.forEach { it.delete() }
                    val file = File.createTempFile("sanguo-", ".png", dir)
                    file.writeBytes(call.arguments as ByteArray)
                    val uri = FileProvider.getUriForFile(this, "$packageName.honors", file)
                    val send = Intent(Intent.ACTION_SEND).apply {
                        type = "image/png"
                        putExtra(Intent.EXTRA_STREAM, uri)
                        clipData = ClipData.newUri(contentResolver, applicationInfo.loadLabel(packageManager), uri)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                    startActivity(Intent.createChooser(send, "分享成就战报"))
                    true
                }.getOrDefault(false))
                "pip" -> result.success(runCatching {
                    Build.VERSION.SDK_INT >= 26 &&
                        packageManager.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE) &&
                        enterPictureInPictureMode(PictureInPictureParams.Builder()
                            .setAspectRatio(Rational(20, 9)).build())
                }.getOrDefault(false))
                "dim" -> {
                    val dim = call.arguments == true
                    window.attributes = window.attributes.apply {
                        screenBrightness = if (dim) 0.015f else -1f
                    }
                    if (dim) window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    else window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onPictureInPictureModeChanged(active: Boolean, config: Configuration) {
        super.onPictureInPictureModeChanged(active, config)
        channel?.invokeMethod("pipChanged", active)
    }
}
