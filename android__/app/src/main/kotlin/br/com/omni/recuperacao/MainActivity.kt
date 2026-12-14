package br.com.omni.recuperacao

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "omni/os_share")
            .setMethodCallHandler { call, result ->
                if (call.method == "shareText") {
                    val title = call.argument<String>("title") ?: "Compartilhar via OMNI"
                    val text = call.argument<String>("text") ?: ""
                    val url = call.argument<String>("url") ?: ""
                    val payload = if (url.isNotEmpty() && !text.contains(url)) "$text\n$url" else text
                    val intent = Intent(Intent.ACTION_SEND).apply {
                        type = "text/plain"
                        putExtra(Intent.EXTRA_SUBJECT, title)
                        putExtra(Intent.EXTRA_TEXT, payload)
                    }
                    startActivity(Intent.createChooser(intent, title))
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }
    }
}
