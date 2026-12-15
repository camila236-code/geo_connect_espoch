package com.example.geo_connect_espoch

import android.Manifest
import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.telephony.SmsManager
import io.flutter.plugin.common.MethodChannel
import java.util.UUID

// Cada destinatario recibe un SMS independiente. El resultado de envío de
// Android no equivale a una confirmación de entrega al destinatario.
class SmsEmergencia(private val contexto: Context) {
    fun permitido() = contexto.checkSelfPermission(Manifest.permission.SEND_SMS) ==
        PackageManager.PERMISSION_GRANTED

    @Suppress("DEPRECATION")
    fun enviar(numero: String, texto: String, resultado: MethodChannel.Result) {
        if (!permitido() || !numero.matches(Regex("\\+?[0-9]{7,15}")) || texto.isBlank()) {
            resultado.success("manual")
            return
        }
        val gestor = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            contexto.getSystemService(SmsManager::class.java)
        } else SmsManager.getDefault()
        if (gestor == null) {
            resultado.success("manual")
            return
        }
        val accion = contexto.packageName + ".SMS." + UUID.randomUUID()
        val temporizador = Handler(Looper.getMainLooper())
        val pendientes = mutableSetOf<Int>()
        var terminado = false
        var registrado = false
        lateinit var receptor: BroadcastReceiver
        fun terminar(estado: String) {
            if (terminado) return
            terminado = true
            temporizador.removeCallbacksAndMessages(null)
            if (registrado) contexto.unregisterReceiver(receptor)
            resultado.success(estado)
        }
        receptor = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                if (intent.action != accion || !pendientes.remove(intent.getIntExtra("parte", -1))) return
                if (resultCode != Activity.RESULT_OK) terminar("fallo")
                else if (pendientes.isEmpty()) terminar("enviado")
            }
        }
        try {
            val partes = gestor.divideMessage(texto)
            val avisos = ArrayList<PendingIntent>()
            for (i in partes.indices) {
                pendientes.add(i)
                val aviso = Intent(accion).setPackage(contexto.packageName).putExtra("parte", i)
                avisos.add(PendingIntent.getBroadcast(contexto, i, aviso,
                    PendingIntent.FLAG_ONE_SHOT or PendingIntent.FLAG_IMMUTABLE))
            }
            if (Build.VERSION.SDK_INT >= 33) {
                contexto.registerReceiver(receptor, IntentFilter(accion), Context.RECEIVER_NOT_EXPORTED)
            } else {
                contexto.registerReceiver(receptor, IntentFilter(accion))
            }
            registrado = true
            temporizador.postDelayed({ terminar("incierto") }, 30000L)
            gestor.sendMultipartTextMessage(numero, null, partes, avisos, null)
        } catch (_: Exception) {
            terminar("manual")
        }
    }
}
