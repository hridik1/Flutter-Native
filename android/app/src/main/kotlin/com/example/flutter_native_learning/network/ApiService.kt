package com.example.flutter_native_learning.network

import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONObject
import java.io.IOException
import java.util.concurrent.TimeUnit

class ApiService(
    private val client: OkHttpClient = OkHttpClient.Builder()
        .connectTimeout(15, TimeUnit.SECONDS)
        .readTimeout(20, TimeUnit.SECONDS)
        .writeTimeout(20, TimeUnit.SECONDS)
        .build()
) {
    companion object {
        private val JSON_MEDIA_TYPE = "application/json; charset=utf-8".toMediaType()
    }

    data class RawHttpResponse(
        val statusCode: Int,
        val isSuccessful: Boolean,
        val body: String
    )

    @Throws(IOException::class)
    fun get(
        url: String,
        authToken: String? = null,
        headers: Map<String, String> = emptyMap()
    ): RawHttpResponse {
        val requestBuilder = Request.Builder()
            .url(url)
            .get()
            .addHeader("Accept", "application/json")

        applyHeaders(requestBuilder, authToken, headers)
        return execute(requestBuilder.build())
    }

    @Throws(IOException::class)
    fun post(
        url: String,
        jsonBody: Map<String, Any?>,
        authToken: String? = null,
        headers: Map<String, String> = emptyMap()
    ): RawHttpResponse {
        val payload = JSONObject(jsonBody).toString()
        val requestBody = payload.toRequestBody(JSON_MEDIA_TYPE)

        val requestBuilder = Request.Builder()
            .url(url)
            .post(requestBody)
            .addHeader("Accept", "application/json")
            .addHeader("Content-Type", "application/json")

        applyHeaders(requestBuilder, authToken, headers)
        return execute(requestBuilder.build())
    }

    private fun applyHeaders(
        builder: Request.Builder,
        authToken: String?,
        headers: Map<String, String>
    ) {
        if (!authToken.isNullOrBlank()) {
            builder.addHeader("Authorization", "Bearer $authToken")
        }
        headers.forEach { (key, value) ->
            builder.addHeader(key, value)
        }
    }

    private fun execute(request: Request): RawHttpResponse {
        client.newCall(request).execute().use { response ->
            return RawHttpResponse(
                statusCode = response.code,
                isSuccessful = response.isSuccessful,
                body = response.body?.string().orEmpty()
            )
        }
    }
}
