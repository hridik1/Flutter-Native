package com.example.flutter_native_learning.channels

import android.content.Context
import com.example.flutter_native_learning.network.ApiRepository
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

class ApiChannel(
    @Suppress("UNUSED_PARAMETER") context: Context,
    private val apiRepository: ApiRepository = ApiRepository()
) {
    companion object {
        const val METHOD_CHANNEL_NAME = "com.example.app/api"
    }

    private var isRegistered = false
    private var methodChannel: MethodChannel? = null
    private var scope: CoroutineScope? = null

    fun register(flutterEngine: FlutterEngine) {
        if (isRegistered) return
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)

        methodChannel = MethodChannel(messenger, METHOD_CHANNEL_NAME).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "get" -> handleGet(call, result)
                    "post" -> handlePost(call, result)
                    else -> result.notImplemented()
                }
            }
        }

        isRegistered = true
    }

    private fun handleGet(call: MethodCall, result: MethodChannel.Result) {
        val url = call.argument<String>("url")
        if (url.isNullOrBlank()) {
            result.error("INVALID_ARGUMENTS", "Parameter 'url' is required.", null)
            return
        }
        val authToken = call.argument<String>("authToken")
        val headers = extractHeaders(call.argument<Map<*, *>>("headers"))

        scope?.launch {
            deliverResult(apiRepository.get(url, authToken, headers), result)
        }
    }

    private fun handlePost(call: MethodCall, result: MethodChannel.Result) {
        val url = call.argument<String>("url")
        if (url.isNullOrBlank()) {
            result.error("INVALID_ARGUMENTS", "Parameter 'url' is required.", null)
            return
        }
        val authToken = call.argument<String>("authToken")
        val headers = extractHeaders(call.argument<Map<*, *>>("headers"))
        val rawBody = call.argument<Map<*, *>>("body") ?: emptyMap<Any, Any>()
        val body = rawBody.entries.associate { (k, v) -> k.toString() to v }

        scope?.launch {
            deliverResult(apiRepository.post(url, body, authToken, headers), result)
        }
    }

    private fun deliverResult(apiResult: ApiRepository.ApiResult, result: MethodChannel.Result) {
        when (apiResult) {
            is ApiRepository.ApiResult.Success -> result.success(
                mapOf(
                    "statusCode" to apiResult.statusCode,
                    "body" to apiResult.body
                )
            )
            is ApiRepository.ApiResult.Error -> result.error(
                apiResult.code,
                apiResult.message,
                apiResult.statusCode
            )
        }
    }

    private fun extractHeaders(raw: Map<*, *>?): Map<String, String> {
        if (raw == null) return emptyMap()
        return raw.entries
            .filter { it.key != null && it.value != null }
            .associate { it.key.toString() to it.value.toString() }
    }

    fun dispose() {
        scope?.cancel()
        scope = null
        methodChannel?.setMethodCallHandler(null)
        methodChannel = null
        isRegistered = false
    }
}
