package cn.sanguo.sanguo

import android.app.PictureInPictureParams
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

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        channel = MethodChannel(engine.dartExecutor.binaryMessenger, "sanguo/window")
        channel?.setMethodCallHandler { call, result ->
            when (call.method) {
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
