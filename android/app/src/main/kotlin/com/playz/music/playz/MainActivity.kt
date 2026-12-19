package com.playz.music.playz

import android.Manifest
import android.content.pm.PackageManager
import android.database.Cursor
import android.net.Uri
import android.os.Build
import android.util.Log
import android.provider.MediaStore
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "playz/local_music"
    private val permissionRequestCode = 4321
    private var pendingResult: MethodChannel.Result? = null

    private fun audioPermission(): String =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            Manifest.permission.READ_MEDIA_AUDIO
        } else {
            Manifest.permission.READ_EXTERNAL_STORAGE
        }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "checkMusicAccess" -> {
                        val granted = ContextCompat.checkSelfPermission(this, audioPermission()) == PackageManager.PERMISSION_GRANTED
                        Log.d(channelName, "Startup access check: granted=$granted")
                        try {
                            result.success(if (granted) loadLibrary() else emptyLibraryAccess())
                        } catch (error: Exception) {
                            Log.e(channelName, "Unable to query MediaStore during access check", error)
                            result.error("MUSIC_LIBRARY_QUERY_FAILED", error.message, null)
                        }
                    }
                    "requestMusicAccess" -> {
                        if (ContextCompat.checkSelfPermission(this, audioPermission()) == PackageManager.PERMISSION_GRANTED) {
                            try {
                                result.success(loadLibrary())
                            } catch (error: Exception) {
                                Log.e(channelName, "Unable to query MediaStore after permission", error)
                                result.error("MUSIC_LIBRARY_QUERY_FAILED", error.message, null)
                            }
                        } else {
                            pendingResult = result
                            ActivityCompat.requestPermissions(this, arrayOf(audioPermission()), permissionRequestCode)
                        }
                    }
                    "loadArtwork" -> {
                        val id = call.argument<String>("id")
                        result.success(id?.let { loadArtwork(it) })
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != permissionRequestCode) return
        val result = pendingResult ?: return
        pendingResult = null
        val granted = grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED
        Log.d(channelName, "Permission result: granted=$granted")
        try {
            result.success(if (granted) loadLibrary() else emptyLibraryAccess())
        } catch (error: Exception) {
            Log.e(channelName, "Unable to query MediaStore after permission result", error)
            result.error("MUSIC_LIBRARY_QUERY_FAILED", error.message, null)
        }
    }

    private fun emptyLibraryAccess(): Map<String, Any> =
        mapOf("permissionGranted" to false, "tracks" to emptyList<Map<String, Any>>())

    private fun loadLibrary(): Map<String, Any> {
        val tracks = mutableListOf<Map<String, Any>>()
        val collection: Uri = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        val projection = arrayOf(
            MediaStore.Audio.Media._ID,
            MediaStore.Audio.Media.TITLE,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.ALBUM,
            MediaStore.Audio.Media.ALBUM_ID,
            MediaStore.Audio.Media.DATE_ADDED,
            MediaStore.Audio.Media.IS_MUSIC,
        )
        val selection = "${MediaStore.Audio.Media.IS_MUSIC} != 0"
        val sortOrder = "${MediaStore.Audio.Media.TITLE} COLLATE NOCASE ASC"

        contentResolver.query(collection, projection, selection, null, sortOrder)?.use { cursor: Cursor ->
            val idColumn = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
            val titleColumn = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.TITLE)
            val artistColumn = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.ARTIST)
            val albumColumn = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.ALBUM)
            val albumIdColumn = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.ALBUM_ID)
            val dateAddedColumn = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media.DATE_ADDED)
            while (cursor.moveToNext()) {
                val id = cursor.getLong(idColumn)
                tracks.add(
                    mapOf(
                        "id" to id.toString(),
                        "title" to cursor.getString(titleColumn).orEmpty().ifBlank { "Unknown title" },
                        "artist" to cursor.getString(artistColumn).orEmpty().ifBlank { "Unknown artist" },
                        "album" to cursor.getString(albumColumn).orEmpty().ifBlank { "Unknown album" },
                        "artworkId" to cursor.getLong(albumIdColumn).toString(),
                        "dateAdded" to cursor.getLong(dateAddedColumn) * 1000L,
                        "uri" to Uri.withAppendedPath(collection, id.toString()).toString(),
                    ),
                )
            }
        }
        Log.i(channelName, "Loaded ${tracks.size} audio tracks from MediaStore")
        return mapOf("permissionGranted" to true, "tracks" to tracks)
    }

    private fun loadArtwork(albumId: String): ByteArray? {
        val artworkUri = Uri.parse("content://media/external/audio/albumart/$albumId")
        return contentResolver.openInputStream(artworkUri)?.use { it.readBytes() }
    }
}
