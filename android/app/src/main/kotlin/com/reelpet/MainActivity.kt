package com.reelpet

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import com.reelpet.bridge.ReelPetBridge

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val methodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            ReelPetBridge.METHOD_CHANNEL
        )
        val eventChannel = EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            ReelPetBridge.EVENT_CHANNEL
        )

        ReelPetBridge.instance.attach(this, methodChannel, eventChannel)
    }

    override fun onDestroy() {
        ReelPetBridge.instance.detach()
        super.onDestroy()
    }
}
