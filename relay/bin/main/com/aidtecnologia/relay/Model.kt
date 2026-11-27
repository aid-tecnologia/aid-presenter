package com.aidtecnologia.relay

import kotlinx.serialization.Serializable
import java.time.Instant

/// Papel de cada extremidade da sessão no Relay.
enum class Role {
    HOST,
    DISPLAY,
}

/// Sala temporária criada pelo HOST e autorizada pelo DISPLAY.
data class Room(
    val code: String,
    val sessionId: String,
    val sessionToken: String,
    val hostToken: String,
    val createdAt: Instant,
    var codeExpiresAt: Instant,
    var expiresAt: Instant,
    var displayToken: String? = null,
    var displayTokenExpiresAt: Instant? = null,
    var authorized: Boolean = false,
)

@Serializable
data class HealthResponse(
    val status: String,
    val uptimeSeconds: Long,
)

@Serializable
data class CreateRoomResponse(
    val code: String,
    val sessionId: String,
    val sessionToken: String,
    val hostToken: String,
    val expiresAt: String,
)

@Serializable
data class AuthorizeResponse(
    val sessionId: String,
    val sessionToken: String,
    val displayToken: String,
    val expiresAt: String,
)

@Serializable
data class ErrorResponse(
    val error: String,
    val message: String,
)
