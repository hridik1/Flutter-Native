package com.example.flutter_native_learning.network

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.IOException

class ApiRepository(
    private val apiService: ApiService = ApiService()
) {
    sealed class ApiResult {
        data class Success(val statusCode: Int, val body: String) : ApiResult()
        data class Error(
            val code: String,
            val message: String,
            val statusCode: Int? = null
        ) : ApiResult()
    }

    suspend fun get(
        url: String,
        authToken: String? = null,
        headers: Map<String, String> = emptyMap()
    ): ApiResult = withContext(Dispatchers.IO) {
        executeSafely { apiService.get(url, authToken, headers) }
    }

    suspend fun post(
        url: String,
        body: Map<String, Any?>,
        authToken: String? = null,
        headers: Map<String, String> = emptyMap()
    ): ApiResult = withContext(Dispatchers.IO) {
        executeSafely { apiService.post(url, body, authToken, headers) }
    }

    private fun executeSafely(block: () -> ApiService.RawHttpResponse): ApiResult {
        return try {
            val response = block()
            if (response.isSuccessful) {
                ApiResult.Success(
                    statusCode = response.statusCode,
                    body = response.body
                )
            } else {
                ApiResult.Error(
                    code = "HTTP_${response.statusCode}",
                    message = response.body.ifBlank { "HTTP error ${response.statusCode}" },
                    statusCode = response.statusCode
                )
            }
        } catch (e: IllegalArgumentException) {
            ApiResult.Error(
                code = "INVALID_URL",
                message = e.message ?: "Invalid request URL."
            )
        } catch (e: IOException) {
            ApiResult.Error(
                code = "NETWORK_ERROR",
                message = e.message ?: "Network request failed."
            )
        } catch (e: Exception) {
            ApiResult.Error(
                code = "API_ERROR",
                message = e.message ?: "Unexpected API error."
            )
        }
    }
}
