package ru.bykovgames.sudoku

import android.media.AudioAttributes
import android.media.MediaPlayer
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var music: MediaPlayer? = null
    private var ready = false
    private var wanted = false
    private var visible = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "bykov/game_audio")
            .setMethodCallHandler { call, result ->
                if (call.method != "loop") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val path = call.arguments as? String
                wanted = path != null
                try {
                    if (path != null && music == null) {
                        val player = MediaPlayer()
                        music = player
                        player.setAudioAttributes(AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_GAME)
                            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build())
                        val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(path)
                        assets.openFd(key).use {
                            player.setDataSource(it.fileDescriptor, it.startOffset, it.length)
                        }
                        player.isLooping = true
                        player.setVolume(0.26f, 0.26f)
                        player.setOnPreparedListener {
                            if (music === it) {
                                ready = true
                                sync()
                                result.success(null)
                            }
                        }
                        player.setOnErrorListener { _, _, _ ->
                            if (!ready) result.error("music", "Audio unavailable", null)
                            releaseMusic()
                            true
                        }
                        player.prepareAsync()
                    } else {
                        sync()
                        result.success(null)
                    }
                } catch (_: Exception) {
                    releaseMusic()
                    result.error("music", "Audio unavailable", null)
                }
            }
    }

    private fun sync() {
        val player = music ?: return
        if (!ready) return
        if (visible && wanted) {
            if (!player.isPlaying) player.start()
        } else if (player.isPlaying) player.pause()
    }

    private fun releaseMusic() {
        ready = false
        music?.release()
        music = null
    }

    override fun onResume() {
        super.onResume()
        visible = true
        sync()
    }

    override fun onPause() {
        visible = false
        sync()
        super.onPause()
    }

    override fun onDestroy() {
        releaseMusic()
        super.onDestroy()
    }
}
