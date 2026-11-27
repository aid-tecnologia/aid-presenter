package com.aidtecnologia.relay

import io.ktor.client.HttpClient
import io.ktor.client.call.body
import io.ktor.client.plugins.contentnegotiation.ContentNegotiation
import io.ktor.client.plugins.websocket.WebSockets
import io.ktor.serialization.kotlinx.json.json
import io.ktor.client.plugins.websocket.webSocket
import io.ktor.client.request.get
import io.ktor.client.request.post
import io.ktor.http.HttpStatusCode
import io.ktor.server.testing.testApplication
import io.ktor.websocket.CloseReason
import io.ktor.websocket.Frame
import io.ktor.websocket.readText
import io.ktor.websocket.send
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.launch
import kotlinx.coroutines.withTimeout
import kotlinx.coroutines.withTimeoutOrNull
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test

class RelayIntegrationTest {
    private fun envelope(room: CreateRoomResponse, sequence: Int = 1) = buildString {
        append("{\"version\":1,\"type\":\"SLIDE_NEXT\"")
        append(",\"sessionId\":\"").append(room.sessionId).append('"')
        append(",\"deviceId\":\"HOST\"")
        append(",\"sessionToken\":\"").append(room.sessionToken).append('"')
        append(",\"sequence\":").append(sequence)
        append(",\"timestamp\":1234567890")
        append(",\"payload\":{}}")
    }

    private suspend fun createRoom(http: HttpClient): Pair<CreateRoomResponse, AuthorizeResponse> {
        val room = http.post("/rooms").body<CreateRoomResponse>()
        val auth = http.post("/rooms/${room.code}/authorize").body<AuthorizeResponse>()
        return room to auth
    }

    @Test
    fun `health responde ok`() = testApplication {
        application { module() }
        val http = createClient {
            install(WebSockets)
            install(ContentNegotiation) { json() }
        }

        val response = http.get("/health")

        assertEquals(HttpStatusCode.OK, response.status)
        assertEquals("ok", response.body<HealthResponse>().status)
    }

    @Test
    fun `criacao de sala e autorizacao retornam tokens`() = testApplication {
        application { module() }

        val http = createClient {
            install(WebSockets)
            install(ContentNegotiation) { json() }
        }
        val (room, auth) = createRoom(http)

        assertEquals(6, room.code.length)
        assertTrue(room.hostToken.isNotBlank())
        assertEquals(room.sessionId, auth.sessionId)
        assertEquals(room.sessionToken, auth.sessionToken)
        assertNotNull(auth.displayToken)
    }

    @Test
    fun `autorizacao com codigo invalido retorna 404`() = testApplication {
        application { module() }

        val response = client.post("/rooms/XXXXXX/authorize")

        assertEquals(HttpStatusCode.NotFound, response.status)
    }

    @Test
    fun `websocket rejeita token invalido`() = testApplication {
        application { module() }
        val http = createClient {
            install(WebSockets)
            install(ContentNegotiation) { json() }
        }

        http.webSocket("/ws?role=host&token=invalido") {
            val reason = withTimeout(5_000) { closeReason.await() }
            assertEquals(CloseReason.Codes.VIOLATED_POLICY.code, reason?.code)
        }
    }

    @Test
    fun `retransmite envelope do host para o display sem altera-lo`() = testApplication {
        application { module() }
        val http = createClient {
            install(WebSockets)
            install(ContentNegotiation) { json() }
        }
        val (room, auth) = createRoom(http)
        val message = envelope(room)
        val received = CompletableDeferred<String>()
        val displayReady = CompletableDeferred<Unit>()

        http.webSocket("/ws?role=host&token=${room.hostToken}") {
            val displayJob = launch {
                http.webSocket("/ws?role=display&token=${auth.displayToken}") {
                    displayReady.complete(Unit)
                    for (frame in incoming) {
                        if (frame is Frame.Text) {
                            received.complete(frame.readText())
                            break
                        }
                    }
                }
            }
            withTimeout(5_000) { displayReady.await() }
            send(Frame.Text(message))
            val actual = withTimeout(5_000) { received.await() }
            assertEquals(message, actual)
            displayJob.cancel()
        }
    }

    @Test
    fun `retransmite envelope do display para o host`() = testApplication {
        application { module() }
        val http = createClient {
            install(WebSockets)
            install(ContentNegotiation) { json() }
        }
        val (room, auth) = createRoom(http)
        val message = envelope(room, sequence = 7).replace("\"deviceId\":\"HOST\"", "\"deviceId\":\"DISPLAY\"")
        val received = CompletableDeferred<String>()
        val displayReady = CompletableDeferred<Unit>()

        http.webSocket("/ws?role=host&token=${room.hostToken}") {
            val displayJob = launch {
                http.webSocket("/ws?role=display&token=${auth.displayToken}") {
                    displayReady.complete(Unit)
                    send(Frame.Text(message))
                }
            }
            withTimeout(5_000) { displayReady.await() }
            for (frame in incoming) {
                if (frame is Frame.Text) {
                    received.complete(frame.readText())
                    break
                }
            }
            assertEquals(message, withTimeout(5_000) { received.await() })
            displayJob.cancel()
        }
    }

    @Test
    fun `descarta envelope invalido`() = testApplication {
        application { module() }
        val http = createClient {
            install(WebSockets)
            install(ContentNegotiation) { json() }
        }
        val (room, auth) = createRoom(http)
        val received = CompletableDeferred<String>()
        val displayReady = CompletableDeferred<Unit>()

        http.webSocket("/ws?role=host&token=${room.hostToken}") {
            val displayJob = launch {
                http.webSocket("/ws?role=display&token=${auth.displayToken}") {
                    displayReady.complete(Unit)
                    for (frame in incoming) {
                        if (frame is Frame.Text) {
                            received.complete(frame.readText())
                            break
                        }
                    }
                }
            }
            withTimeout(5_000) { displayReady.await() }
            send(Frame.Text("{\"version\":1,\"type\":\"SLIDE_NEXT\"}"))
            assertNull(withTimeoutOrNull(500) { received.await() })
            displayJob.cancel()
        }
    }

    private fun assertNull(value: Any?) {
        org.junit.Assert.assertNull(value)
    }
}
