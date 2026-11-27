package com.aidtecnologia.relay

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.Clock
import java.time.Duration
import java.time.Instant
import java.time.ZoneId
import java.time.ZoneOffset

private class TestClock(initial: Instant) : Clock() {
    private var instant = initial
    override fun getZone(): ZoneId = ZoneOffset.UTC
    override fun withZone(zone: ZoneId?): Clock = this
    override fun instant(): Instant = instant
    fun advance(duration: Duration) {
        instant = instant.plus(duration)
    }
}

class RoomManagerTest {
    private val now = Instant.parse("2026-01-01T00:00:00Z")
    private val clock = TestClock(now)

    private fun manager() = RoomManager(clock = clock)

    @Test
    fun `cria sala com codigo de seis caracteres e token do host`() {
        val room = manager().create()

        assertEquals(6, room.code.length)
        assertTrue(room.code.all { it in "ABCDEFGHJKLMNPQRSTUVWXYZ23456789" })
        assertTrue(room.hostToken.isNotBlank())
        assertTrue(room.sessionToken.isNotBlank())
        assertTrue(room.codeExpiresAt.isAfter(room.createdAt))
        assertEquals(room.createdAt.plus(Duration.ofHours(8)), room.expiresAt)
    }

    @Test
    fun `autoriza codigo valido e emite token de curta duracao`() {
        val manager = manager()
        val room = manager.create()

        val result = manager.authorize(room.code)

        assertTrue(result is AuthorizeResult.Success)
        val authorized = result as AuthorizeResult.Success
        assertNotNull(authorized.room.displayToken)
        assertTrue(authorized.room.authorized)
        assertEquals(authorized.room.sessionToken, room.sessionToken)
        assertTrue(authorized.room.displayTokenExpiresAt!!.isAfter(now))
    }

    @Test
    fun `rejeita codigo inexistente`() {
        assertEquals(AuthorizeResult.NotFound, manager().authorize("XXXXXX"))
    }

    @Test
    fun `rejeita codigo expirado`() {
        val manager = manager()
        val room = manager.create()
        clock.advance(Duration.ofMinutes(6))

        assertEquals(AuthorizeResult.Expired, manager.authorize(room.code))
    }

    @Test
    fun `resolve tokens para host e display com papeis corretos`() {
        val manager = manager()
        val room = manager.create()
        manager.authorize(room.code)

        assertEquals(room to Role.HOST, manager.resolve(room.hostToken))
        assertEquals(room to Role.DISPLAY, manager.resolve(room.displayToken!!))
    }

    @Test
    fun `nao resolve token de display expirado`() {
        val manager = manager()
        val room = manager.create()
        manager.authorize(room.code)
        clock.advance(Duration.ofMinutes(6))

        assertNull(manager.resolve(room.displayToken!!))
    }

    @Test
    fun `rejeita segunda autorizacao da mesma sala`() {
        val manager = manager()
        val room = manager.create()
        manager.authorize(room.code)

        assertEquals(AuthorizeResult.AlreadyAuthorized, manager.authorize(room.code))
    }

    @Test
    fun `display conectado pode reconectar ate o fim da sessao`() {
        val manager = manager()
        val room = manager.create()
        manager.authorize(room.code)
        val joinExpiry = room.displayTokenExpiresAt

        manager.markConnected(room, Role.DISPLAY)

        assertEquals(room.expiresAt, room.displayTokenExpiresAt)
        assertTrue(room.displayTokenExpiresAt!!.isAfter(joinExpiry))
        assertEquals(room to Role.DISPLAY, manager.resolve(room.displayToken!!))
    }

    @Test
    fun `host conectado nao altera validade do token`() {
        val manager = manager()
        val room = manager.create()
        val hostExpiry = room.expiresAt

        manager.markConnected(room, Role.HOST)

        assertEquals(hostExpiry, room.expiresAt)
    }

    @Test
    fun `limpeza remove sala expirada`() {
        val manager = manager()
        val room = manager.create()
        manager.authorize(room.code)
        assertEquals(1, manager.size())

        clock.advance(Duration.ofHours(9))
        manager.cleanup()

        assertEquals(0, manager.size())
        assertNull(manager.resolve(room.hostToken))
        assertFalse(room.expiresAt.isAfter(clock.instant()))
    }
}
