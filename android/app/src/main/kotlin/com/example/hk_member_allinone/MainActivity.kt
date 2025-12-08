package com.example.hk_member_allinone

import android.content.Intent
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL_LAUNCHER = "com.example.hk_member_allinone/app_launcher"
    private val CHANNEL_INSTALLED_APPS = "com.example.hk_member_allinone/installed_apps"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // App Launcher Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_LAUNCHER).setMethodCallHandler { call, result ->
            if (call.method == "launchApp") {
                val packageName = call.argument<String>("packageName")
                if (packageName != null) {
                    val launched = launchAppByPackageName(packageName)
                    result.success(launched)
                } else {
                    result.error("INVALID_ARGUMENT", "Package name is null", null)
                }
            } else if (call.method == "isAppInstalled") {
                val packageName = call.argument<String>("packageName")
                if (packageName != null) {
                    val installed = isAppInstalled(packageName)
                    result.success(installed)
                } else {
                    result.error("INVALID_ARGUMENT", "Package name is null", null)
                }
            } else {
                result.notImplemented()
            }
        }

        // Installed Apps Scanner Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_INSTALLED_APPS).setMethodCallHandler { call, result ->
            if (call.method == "getInstalledPackages") {
                try {
                    val packages = getInstalledPackages()
                    result.success(packages)
                } catch (e: Exception) {
                    result.error("ERROR", "Failed to get installed packages: ${e.message}", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun launchAppByPackageName(packageName: String): Boolean {
        return try {
            val packageManager = this.packageManager
            val intent = packageManager.getLaunchIntentForPackage(packageName)
            
            if (intent != null) {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
                true
            } else {
                false
            }
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    private fun isAppInstalled(packageName: String): Boolean {
        return try {
            packageManager.getPackageInfo(packageName, PackageManager.GET_ACTIVITIES)
            true
        } catch (e: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun getInstalledPackages(): List<String> {
        return try {
            // Use MATCH_ALL flag to get all packages (including system apps)
            // Note: On Android 11+ (API 30+), this may be limited by package visibility
            val packages = packageManager.getInstalledPackages(PackageManager.MATCH_ALL)
            val packageNames = packages.map { it.packageName }
            
            // Log for debugging
            android.util.Log.d("MainActivity", "Found ${packageNames.size} installed packages")
            
            // Also log some sample packages for debugging
            if (packageNames.isNotEmpty()) {
                android.util.Log.d("MainActivity", "Sample packages: ${packageNames.take(10).joinToString()}")
            }
            
            packageNames
        } catch (e: Exception) {
            android.util.Log.e("MainActivity", "Error getting installed packages: ${e.message}", e)
            e.printStackTrace()
            emptyList()
        }
    }
}
