package com.example.geo_connect_espoch

import android.app.Activity
import android.content.Intent
import android.graphics.BitmapFactory
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.util.AtomicFile
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException

class MainActivity : FlutterActivity() {
    private val carnet by lazy { AtomicFile(File(noBackupFilesDir, "carnet-espoch")) }
    private var importacion: MethodChannel.Result? = null
    private val solicitudCarnet = 8051
    private val solicitudSms = 8052
    private val sms by lazy { SmsEmergencia(applicationContext) }
    private var permisoSms: MethodChannel.Result? = null

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, grants: IntArray) {
        super.onRequestPermissionsResult(code, permissions, grants)
        if (code == solicitudSms) {
            permisoSms?.success(sms.permitido())
            permisoSms = null
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "geo_connect_espoch/alerta")
            .setMethodCallHandler { call, result ->
                if (call.method == "confirmarPrueba") {
                    vibrarConfirmacion()
                    result.success(null)
                } else if (call.method == "permisoSms") {
                    if (sms.permitido() || permisoSms != null) {
                        result.success(sms.permitido())
                    } else {
                        permisoSms = result
                        try {
                            requestPermissions(arrayOf(android.Manifest.permission.SEND_SMS), solicitudSms)
                        } catch (_: Exception) {
                            permisoSms = null
                            result.success(false)
                        }
                    }
                } else if (call.method == "enviarSms") {
                    sms.enviar(call.argument<String>("numero").orEmpty(),
                        call.argument<String>("texto").orEmpty(), result)
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "geo_connect_espoch/carnet")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "leer" -> operarCarnet(result) {
                        try {
                            carnet.readFully()
                        } catch (_: FileNotFoundException) {
                            null
                        }
                    }
                    "borrar" -> operarCarnet(result) {
                        carnet.delete()
                        if (carnet.baseFile.exists()) throw IOException()
                        null
                    }
                    "importar" -> seleccionarCarnet(result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun operarCarnet(result: MethodChannel.Result, accion: () -> Any?) {
        Thread {
            try {
                val valor = accion()
                runOnUiThread { result.success(valor) }
            } catch (_: Exception) {
                runOnUiThread { result.error("carnet", "No se pudo acceder a la copia del carné.", null) }
            }
        }.start()
    }

    @Suppress("DEPRECATION")
    private fun seleccionarCarnet(result: MethodChannel.Result) {
        if (importacion != null) {
            result.error("ocupado", "El selector ya está abierto.", null)
            return
        }
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "image/*"
            putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("image/jpeg", "image/png"))
        }
        importacion = result
        try {
            startActivityForResult(intent, solicitudCarnet)
        } catch (_: Exception) {
            importacion = null
            result.error("selector", "No se pudo abrir el selector de imágenes.", null)
        }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != solicitudCarnet) return
        val result = importacion ?: return
        importacion = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        operarCarnet(result) {
            val bytes = contentResolver.openInputStream(uri)?.use { input ->
                val salida = ByteArrayOutputStream()
                val buffer = ByteArray(8192)
                while (true) {
                    val cantidad = input.read(buffer)
                    if (cantidad < 0) break
                    if (salida.size() + cantidad > 10 * 1024 * 1024) throw IOException()
                    salida.write(buffer, 0, cantidad)
                }
                salida.toByteArray()
            } ?: throw IOException()
            val imagen = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeByteArray(bytes, 0, bytes.size, imagen)
            if (imagen.outMimeType !in listOf("image/jpeg", "image/png")
                || imagen.outWidth <= 0 || imagen.outHeight <= 0
                || imagen.outWidth.toLong() * imagen.outHeight > 20_000_000
            ) throw IOException()

            val archivo = carnet.startWrite()
            try {
                archivo.write(bytes)
                carnet.finishWrite(archivo)
            } catch (error: Exception) {
                carnet.failWrite(archivo)
                throw error
            }
            bytes
        }
    }

    @Suppress("DEPRECATION")
    private fun vibrarConfirmacion() {
        val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            getSystemService(VibratorManager::class.java)?.defaultVibrator
        } else {
            getSystemService(Vibrator::class.java)
        }
        if (vibrator?.hasVibrator() != true) return

        val pulsos = longArrayOf(0, 70, 110, 70)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(VibrationEffect.createWaveform(pulsos, -1))
        } else {
            vibrator.vibrate(pulsos, -1)
        }
    }
}
