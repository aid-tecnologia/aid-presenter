package com.aidtecnologia.aid_presenter

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothServerSocket
import android.bluetooth.BluetoothSocket
import android.content.Context
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.BufferedReader
import java.io.InputStreamReader
import java.io.OutputStream
import java.util.UUID

/// Prova de conceito de Bluetooth Classic (RFCOMM/SPP) para o AID Presenter.
class BluetoothService(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val methodChannel = MethodChannel(messenger, CHANNEL)
    private val messageEvent = EventChannel(messenger, MESSAGE_CHANNEL)
    private val stateEvent = EventChannel(messenger, STATE_CHANNEL)
    private val handler = Handler(Looper.getMainLooper())

    private val messageSinks = mutableListOf<EventChannel.EventSink>()
    private val stateSinks = mutableListOf<EventChannel.EventSink>()
    private var serverSocket: BluetoothServerSocket? = null
    private var socket: BluetoothSocket? = null
    private var output: OutputStream? = null
    private var running = true

    init {
        methodChannel.setMethodCallHandler(this)
        messageEvent.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                messageSinks.add(events)
            }
            override fun onCancel(arguments: Any?) {}
        })
        stateEvent.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                stateSinks.add(events)
            }
            override fun onCancel(arguments: Any?) {}
        })
    }

    private fun hasPermission(): Boolean {
        // BLUETOOTH_CONNECT só existe a partir do Android 12 (API 31).
        if (android.os.Build.VERSION.SDK_INT < android.os.Build.VERSION_CODES.S) {
            return true
        }
        return context.checkSelfPermission(android.Manifest.permission.BLUETOOTH_CONNECT) ==
            PackageManager.PERMISSION_GRANTED
    }

    private val adapter: BluetoothAdapter? get() = BluetoothAdapter.getDefaultAdapter()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isEnabled" -> result.success(adapter?.isEnabled == true)
            "bondedDevices" -> {
                if (!hasPermission()) {
                    result.error("PERMISSION", "Permissão Bluetooth negada", null)
                    return
                }
                val devices = adapter?.bondedDevices?.map { device ->
                    mapOf(
                        "name" to (device.name ?: "Dispositivo"),
                        "address" to device.address,
                    )
                } ?: emptyList()
                result.success(devices)
            }
            "startServer" -> {
                startServer()
                result.success(null)
            }
            "connect" -> {
                val address = call.argument<String>("address")
                if (address == null) {
                    result.error("ARGUMENT", "Endereço obrigatório", null)
                    return
                }
                connect(address)
                result.success(null)
            }
            "send" -> {
                val message = call.argument<String>("message")
                if (message == null) {
                    result.error("ARGUMENT", "Mensagem obrigatória", null)
                    return
                }
                send(message)
                result.success(null)
            }
            "disconnect" -> {
                disconnect()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun emitState(state: String) {
        handler.post { stateSinks.toList().forEach { it.success(state) } }
    }

    private fun emitMessage(message: String) {
        handler.post { messageSinks.toList().forEach { it.success(message) } }
    }

    private fun startServer() {
        Thread {
            try {
                val local = adapter ?: return@Thread
                serverSocket = local.listenUsingRfcommWithServiceRecord(NAME, SERVICE_UUID)
                val accepted = serverSocket?.accept()
                if (accepted != null) {
                    socket = accepted
                    output = accepted.outputStream
                    emitState("connected")
                    readLoop(accepted)
                }
            } catch (e: Exception) {
                emitState("failed")
            }
        }.start()
    }

    private fun connect(address: String) {
        Thread {
            try {
                val local = adapter ?: return@Thread
                local.cancelDiscovery()
                val remote: BluetoothDevice = local.getRemoteDevice(address)
                val client = remote.createRfcommSocketToServiceRecord(SERVICE_UUID)
                client.connect()
                socket = client
                output = client.outputStream
                emitState("connected")
                readLoop(client)
            } catch (e: Exception) {
                emitState("failed")
            }
        }.start()
    }

    private fun readLoop(active: BluetoothSocket) {
        try {
            val reader = BufferedReader(InputStreamReader(active.inputStream))
            while (running) {
                val line = reader.readLine() ?: break
                emitMessage(line)
            }
        } catch (e: Exception) {
            // Conexão encerrada.
        } finally {
            if (socket == active) {
                socket = null
                output = null
                emitState("disconnected")
            }
        }
    }

    private fun send(message: String) {
        Thread {
            try {
                output?.write((message + "\n").toByteArray(Charsets.UTF_8))
                output?.flush()
            } catch (e: Exception) {
                emitState("failed")
            }
        }.start()
    }

    private fun disconnect() {
        running = false
        try {
            socket?.close()
        } catch (e: Exception) {
        }
        try {
            serverSocket?.close()
        } catch (e: Exception) {
        }
        socket = null
        serverSocket = null
        output = null
        emitState("disconnected")
        running = true
    }

    companion object {
        private const val CHANNEL = "com.aidtecnologia.aid_presenter/bluetooth"
        private const val MESSAGE_CHANNEL = "com.aidtecnologia.aid_presenter/bluetooth_messages"
        private const val STATE_CHANNEL = "com.aidtecnologia.aid_presenter/bluetooth_state"
        private const val NAME = "AID Presenter"
        private val SERVICE_UUID: UUID = UUID.fromString("00001101-0000-1000-8000-00805f9b34fb")
    }
}
