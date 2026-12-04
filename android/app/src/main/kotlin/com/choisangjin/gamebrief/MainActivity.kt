package com.choisangjin.gamebrief

import com.google.mlkit.nl.translate.TranslateLanguage
import com.google.mlkit.nl.translate.Translation
import com.google.mlkit.nl.translate.TranslatorOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val translator by lazy {
        Translation.getClient(
            TranslatorOptions.Builder()
                .setSourceLanguage(TranslateLanguage.ENGLISH)
                .setTargetLanguage(TranslateLanguage.KOREAN)
                .build()
        )
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "gamebrief/translation")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "translate" -> {
                        val text = call.argument<String>("text")
                        if (text == null) {
                            result.error("invalid_text", null, null)
                        } else {
                            translator.downloadModelIfNeeded()
                                .continueWithTask { download ->
                                    download.getResult()
                                    translator.translate(text)
                                }
                                .addOnSuccessListener { result.success(it) }
                                .addOnFailureListener { result.error("translation_failed", null, null) }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
