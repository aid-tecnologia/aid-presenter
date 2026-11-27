package com.aidtecnologia.relay

import io.ktor.http.HttpStatusCode
import io.ktor.serialization.kotlinx.json.json
import io.ktor.server.application.Application
import io.ktor.server.application.call
import io.ktor.server.application.install
import io.ktor.server.engine.embeddedServer
import io.ktor.server.netty.Netty
import io.ktor.server.plugins.contentnegotiation.ContentNegotiation
import io.ktor.server.response.respond
import io.ktor.server.routing.get
import io.ktor.server.routing.post
import io.ktor.server.routing.routing
import io.ktor.server.websocket.WebSockets
import io.ktor.websocket.WebSocketSession
import io.ktor.server.websocket.webSocket
import io.ktor.websocket.CloseReason
import io.ktor.websocket.Frame
import io.ktor.websocket.close
import io.ktor.websocket.readText
import io.ktor.websocket.send
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import java.time.Duration
import java.time.Instant
import java.util.concurrent.ConcurrentHashMap

private val startedAt = Instant.now()

/// Gerenciador compartilhado de salas do processo.
val roomManager = RoomManager()

/// Registro das conexões WebSocket ativas por sala e papel.
private class SessionRegistry {
    private val bySession = ConcurrentHashMap<String, MutableMap<Role, WebSocketSession>>()

    fun register(sessionId: String, role: Role, socket: WebSocketSession) {
        bySession.computeIfAbsent(sessionId) { ConcurrentHashMap() }[role] = socket
    }

    fun unregister(sessionId: String, role: Role, socket: WebSocketSession) {
        bySession[sessionId]?.let { sockets ->
            if (sockets[role] === socket) sockets.remove(role)
            if (sockets.isEmpty()) bySession.remove(sessionId, sockets)
        }
    }

    fun peer(sessionId: String, role: Role): WebSocketSession? {
        val other = if (role == Role.HOST) Role.DISPLAY else Role.HOST
        return bySession[sessionId]?.get(other)
    }
}

fun main() {
    val port = System.getenv("PORT")?.toIntOrNull() ?: 8080
    val host = System.getenv("HOST")?.takeIf { it.isNotBlank() } ?: "0.0.0.0"
    embeddedServer(Netty, port = port, host = host) {
        module()
    }.start(wait = true)
}

fun Application.module(manager: RoomManager = roomManager) {
    val sessions = SessionRegistry()

    install(ContentNegotiation) {
        json()
    }
    install(WebSockets)

    launch(Dispatchers.Default) {
        while (isActive) {
            delay(30_000)
            manager.cleanup()
        }
    }

    routing {
        get("/health") {
            call.respond(
                HealthResponse(
                    status = "ok",
                    uptimeSeconds = Duration.between(startedAt, Instant.now()).seconds,
                ),
            )
        }

        post("/rooms") {
            val room = manager.create()
            call.respond(
                CreateRoomResponse(
                    code = room.code,
                    sessionId = room.sessionId,
                    sessionToken = room.sessionToken,
                    hostToken = room.hostToken,
                    expiresAt = room.codeExpiresAt.toString(),
                ),
            )
        }

        post("/rooms/{code}/authorize") {
            val code = call.parameters["code"].orEmpty()
            when (val result = manager.authorize(code)) {
                is AuthorizeResult.Success -> call.respond(
                    AuthorizeResponse(
                        sessionId = result.room.sessionId,
                        sessionToken = result.room.sessionToken,
                        displayToken = result.room.displayToken!!,
                        expiresAt = result.room.expiresAt.toString(),
                    ),
                )
                AuthorizeResult.NotFound -> call.respond(
                    HttpStatusCode.NotFound,
                    ErrorResponse("ROOM_NOT_FOUND", "Sala não encontrada ou código inválido"),
                )
                AuthorizeResult.Expired -> call.respond(
                    HttpStatusCode.Gone,
                    ErrorResponse("CODE_EXPIRED", "Código expirado"),
                )
                AuthorizeResult.AlreadyAuthorized -> call.respond(
                    HttpStatusCode.Conflict,
                    ErrorResponse("ALREADY_AUTHORIZED", "Esta sala já foi autorizada"),
                )
            }
        }

        webSocket("/ws") {
            val token = call.request.queryParameters["token"]
            val requestedRole = when (call.request.queryParameters["role"]) {
                "host" -> Role.HOST
                "display" -> Role.DISPLAY
                else -> null
            }
            if (token.isNullOrEmpty() || requestedRole == null) {
                close(CloseReason(CloseReason.Codes.VIOLATED_POLICY, "Credenciais inválidas"))
                return@webSocket
            }

            val resolved = manager.resolve(token)
            if (resolved == null || resolved.second != requestedRole) {
                close(CloseReason(CloseReason.Codes.VIOLATED_POLICY, "Token inválido ou expirado"))
                return@webSocket
            }
            val (room, role) = resolved

            // Uma vez conectado, o DISPLAY pode reconectar durante toda a sessão.
            manager.markConnected(room, role)

            val expiryWatcher = launch {
                while (isActive) {
                    delay(5_000)
                    if (!room.expiresAt.isAfter(Instant.now())) {
                        close(CloseReason(CloseReason.Codes.VIOLATED_POLICY, "Sessão expirada"))
                        break
                    }
                }
            }

            sessions.register(room.sessionId, role, this)
            try {
                for (frame in incoming) {
                    if (frame !is Frame.Text) continue
                    val text = frame.readText()
                    if (Protocol.validate(text) != null) continue
                    sessions.peer(room.sessionId, role)?.send(Frame.Text(text))
                }
            } finally {
                expiryWatcher.cancel()
                sessions.unregister(room.sessionId, role, this)
            }
        }
    }
}
