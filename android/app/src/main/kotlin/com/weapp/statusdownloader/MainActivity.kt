package com.weapp.statusdownloader

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.DocumentsContract
import androidx.documentfile.provider.DocumentFile
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.weapp.statusdownloader/files"
    private val OPEN_DOCUMENT_TREE_REQUEST_CODE = 2023
    private var methodResult: MethodChannel.Result? = null
    private var pendingUri: Uri? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getStatusFiles" -> {
                    methodResult = result
                    getStatusFiles()
                }
                "getFileBytes" -> {
                    val uriString = call.argument<String>("uri")
                    if (uriString != null) {
                        try {
                            val uri = Uri.parse(uriString)
                            pendingUri = uri
                            if (!isPermissionGranted(uri)) {
                                requestFolderPermission(uri)
                                return@setMethodCallHandler
                            }
                            val bytes = getFileBytes(uri)
                            result.success(bytes)
                        } catch (e: Exception) {
                            result.error("FILE_ERROR", "Failed to read file", e.message)
                        }
                    } else {
                        result.error("INVALID_ARGUMENT", "URI is required", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun getStatusFiles() {
        try {
            val initialUri = Uri.parse("content://com.android.externalstorage.documents/tree/primary%3AAndroid%2Fmedia%2Fcom.whatsapp%2FWhatsApp%2FMedia%2F.Statuses")
            
            if (!isPermissionGranted(initialUri)) {
                requestFolderPermission(initialUri)
                return
            }

            val pickedDir = DocumentFile.fromTreeUri(context, initialUri)
            if (pickedDir == null || !pickedDir.exists()) {
                methodResult?.error("FOLDER_NOT_FOUND", "Status folder not found", null)
                return
            }

            val filesList = mutableListOf<Map<String, Any>>()
            for (file in pickedDir.listFiles()) {
                val fileType = file.type
                if (fileType?.startsWith("image/") == true || fileType?.startsWith("video/") == true) {
                    try {
                        // Verify we can read this specific file
                        contentResolver.openInputStream(file.uri)?.use { it.close() }
                        
                        val fileMap = mapOf(
                            "uri" to file.uri.toString(),
                            "type" to (fileType ?: ""),
                            "name" to (file.name ?: ""),
                            "size" to (file.length() ?: 0L)
                        )
                        filesList.add(fileMap)
                    } catch (e: Exception) {
                        // Skip files we can't access
                        continue
                    }
                }
            }

            methodResult?.success(filesList)
        } catch (e: Exception) {
            methodResult?.error("ERROR", e.toString(), null)
        }
    }

    private fun isPermissionGranted(uri: Uri): Boolean {
        val permanentUriPermissions = contentResolver.persistedUriPermissions
        return permanentUriPermissions.any { permission -> 
            (permission.uri == uri || isParentUri(permission.uri, uri)) &&
            permission.isReadPermission 
        }
    }

    private fun isParentUri(parentUri: Uri, childUri: Uri): Boolean {
        return childUri.toString().startsWith(parentUri.toString())
    }

    private fun getFileBytes(uri: Uri): ByteArray {
        return context.contentResolver.openInputStream(uri)?.use { inputStream ->
            val buffer = ByteArray(8192)
            val output = ByteArrayOutputStream()
            
            var bytesRead: Int
            while (inputStream.read(buffer).also { bytesRead = it } != -1) {
                output.write(buffer, 0, bytesRead)
            }
            
            output.toByteArray()
        } ?: throw IOException("Could not open input stream")
    }

    private fun requestFolderPermission(uri: Uri) {
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                putExtra(DocumentsContract.EXTRA_INITIAL_URI, uri)
            }
        }
        startActivityForResult(intent, OPEN_DOCUMENT_TREE_REQUEST_CODE)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == OPEN_DOCUMENT_TREE_REQUEST_CODE && resultCode == Activity.RESULT_OK) {
            data?.data?.let { uri ->
                try {
                    // Take persistent permission
                    val contentResolver = context.contentResolver
                    val takeFlags = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                    contentResolver.takePersistableUriPermission(uri, takeFlags)
                    
                    // Handle pending operations
                    if (pendingUri != null) {
                        try {
                            val bytes = getFileBytes(pendingUri!!)
                            methodResult?.success(bytes)
                        } catch (e: Exception) {
                            methodResult?.error("FILE_ERROR", "Failed to read file", e.message)
                        }
                        pendingUri = null
                    } else {
                        // After getting permission, try to get files again
                        getStatusFiles()
                    }
                } catch (e: Exception) {
                    methodResult?.error("PERMISSION_ERROR", "Failed to persist permission", e.message)
                }
            }
        } else {
            methodResult?.error("PERMISSION_DENIED", "User denied folder access permission", null)
        }
    }
}