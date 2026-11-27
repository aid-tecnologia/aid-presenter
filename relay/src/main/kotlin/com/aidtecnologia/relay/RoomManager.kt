package com.aidtecnologia.relay

import java.security.SecureRandom
import java.time.Clock
import java.time.Duration
import java.time.Instant
import java.util.UUID
import java.util.concurrent.ConcurrentHashMap

/// Resultado da autorização do DISPLAY em uma sala.
sealed interface AuthorizeResult {
    data class Success(val room: Room) : AuthorizeResult

    data object NotFound : AuthorizeResult

    data object Expired : AuthorizeResult

    data object AlreadyAuthorized : AuthorizeResult
}

/// Gestão em memória de salas, códigos e tokens de curta duração.
class RoomManager(
    private val clock: Clock = Clock.systemUTC(),
    private val codeTtl: Duration = Duration.ofMinutes(5),
    private val displayTokenTtl: Duration = Duration.ofMinutes(5),
    private val sessionTtl: Duration = Duration.ofHours(8),
) {
    private val rooms = ConcurrentHashMap<String, Room>()
    private val random = SecureRandom()

    fun create(): Room {
        val now = clock.instant()
        val room = Room(
            code = generateCode(),
            sessionId = UUID.randomUUID().toString(),
            sessionToken = randomToken(),
            hostToken = randomToken(),
            createdAt = now,
            codeExpiresAt = now.plus(codeTtl),
            expiresAt = now.plus(sessionTtl),
        )
        rooms[room.code] = room
        return room
    }

    fun authorize(code: String): AuthorizeResult {
        val room = rooms[code] ?: return AuthorizeResult.NotFound
        val now = clock.instant()
        if (!room.codeExpiresAt.isAfter(now)) return AuthorizeResult.Expired
        if (room.authorized) return AuthorizeResult.AlreadyAuthorized

        room.displayToken = randomToken()
        room.displayTokenExpiresAt = now.plus(displayTokenTtl)
        room.expiresAt = now.plus(sessionTtl)
        room.authorized = true
        return AuthorizeResult.Success(room)
    }

    /// Resolve um token de conexão para a sala e o papel correspondente.
    fun resolve(token: String): Pair<Room, Role>? {
        val now = clock.instant()
        return rooms.values.firstNotNullOfOrNull { room ->
            when {
                room.hostToken == token -> room to Role.HOST
                room.displayToken == token &&
                    room.displayTokenExpiresAt?.isAfter(now) == true -> room to Role.DISPLAY
                else -> null
            }
        }
    }

    /// Ao conectar, o DISPLAY passa a poder reconectar até o fim da sessão.
    fun markConnected(room: Room, role: Role) {
        if (role == Role.DISPLAY) {
            room.displayTokenExpiresAt = room.expiresAt
        }
    }

    /// Remove salas cuja sessão já expirou.
    fun cleanup() {
        val now = clock.instant()
        rooms.entries.removeIf { (_, room) -> !room.expiresAt.isAfter(now) }
    }

    fun size(): Int = rooms.size

    private fun generateCode(): String {
        // Sem letras/ambiguidades (O, I, 0, 1) para leitura manual do código.
        val alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        var code: String
        do {
            code = (1..6).map { alphabet[random.nextInt(alphabet.length)] }.joinToString("")
        } while (rooms.containsKey(code))
        return code
    }

    private fun randomToken(): String {
        val bytes = ByteArray(32)
        random.nextBytes(bytes)
        return bytes.joinToString("") { "%02x".format(it) }
    }
}
