package com.aidtecnologia.relay

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonPrimitive

/// Validação do envelope v1 sem alterá-lo: a mensagem é retransmitida como texto.
object Protocol {
    const val VERSION = 1

    private val json = Json { ignoreUnknownKeys = true }
    private val stringFields = listOf("type", "sessionId", "deviceId", "sessionToken")
    private val numberFields = listOf("sequence", "timestamp")

    /// Retorna null quando o envelope é válido, ou o motivo da rejeição.
    fun validate(text: String): String? {
        val element = try {
            json.parseToJsonElement(text)
        } catch (_: Exception) {
            return "JSON inválido"
        }
        if (element !is JsonObject) return "Envelope não é um objeto JSON"

        val version = primitive(element, "version")?.toIntOrNull()
        if (version != VERSION) return "Versão do protocolo não suportada"

        for (field in stringFields) {
            if (primitive(element, field).isNullOrEmpty()) {
                return "Campo obrigatório ausente: $field"
            }
        }
        for (field in numberFields) {
            if (primitive(element, field)?.toLongOrNull() == null) {
                return "Campo obrigatório inválido: $field"
            }
        }
        if (element["payload"] !is JsonObject) return "Campo obrigatório inválido: payload"
        return null
    }

    private fun primitive(element: JsonObject, field: String): String? =
        runCatching { element[field]?.jsonPrimitive?.content }.getOrNull()
}
