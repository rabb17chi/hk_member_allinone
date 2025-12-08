# 如何查找 Android App 的 Package Name

## 方法 1: 從 Google Play Store URL 獲取

1. 在 Google Play Store 搜索應用
2. 打開應用頁面
3. 查看 URL，package name 在 `id=` 後面

例如：
- URL: `https://play.google.com/store/apps/details?id=com.shkp.shkalls`
- Package Name: `com.shkp.shkalls`

## 方法 2: 使用 ADB 命令（需要開發者模式）

```bash
# 列出所有已安裝的應用
adb shell pm list packages

# 搜索特定應用（例如包含 "point" 的應用）
adb shell pm list packages | grep -i point

# 獲取應用的詳細信息
adb shell dumpsys package com.shkp.shkalls | grep -A 1 "package:"
```

## 方法 3: 使用應用查看器 App

在 Android 設備上安裝應用查看器（如 "Package Name Viewer"），可以直接查看已安裝應用的 package name。

## 方法 4: 從 APK 文件獲取

如果有 APK 文件，可以使用以下命令：
```bash
aapt dump badging app.apk | grep package
```

## 常見香港會員 App 的 Package Name（需要驗證）

- The Point: `com.shkp.shkalls` ✅ (已確認)
- yuu: `com.dairyfarm.yuu` (需要驗證)
- MoneyBack: `com.moneyback.app` (需要驗證)
- Harbour City: `com.harbourcity.app` (需要驗證)
- Times Square: `com.timessquare.app` (需要驗證)

## iOS URL Scheme 查找方法

1. 查看應用的官方文檔
2. 聯繫應用開發者
3. 使用工具如 "URL Scheme Viewer" (iOS)
4. 查看應用的 Info.plist（如果可訪問）

