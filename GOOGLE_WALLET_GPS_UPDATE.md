# Google Wallet + GPS 動態更新 QR Code 實現方案

## 功能概述

將會員卡添加到 Google Wallet，並根據用戶的 GPS 位置自動更新相應商場的 QR code。

## 技術架構

### 方案 A: 完整後端方案（推薦）

```
Flutter App (客戶端)
    ↓
後端服務器 (Node.js/Python/Go)
    ↓
Google Wallet API
```

### 方案 B: 簡化方案（無後端，功能有限）

```
Flutter App (客戶端)
    ↓
直接調用 Google Wallet API (需要 OAuth)
```

## 實現步驟

### 階段 1: Google Wallet API 設置

1. **創建 Google Cloud 項目**
   - 訪問 [Google Cloud Console](https://console.cloud.google.com/)
   - 創建新項目或選擇現有項目
   - 啟用 Google Wallet API

2. **獲取服務帳號憑證**
   - 創建服務帳號
   - 下載 JSON 憑證文件
   - 保存到後端服務器（不要提交到 Git）

3. **配置 OAuth 2.0**
   - 設置 OAuth 同意屏幕
   - 配置重定向 URI

### 階段 2: 後端服務器實現

#### 2.1 創建 Pass 對象

```python
# Python 示例
from google.oauth2 import service_account
from googleapiclient.discovery import build

def create_loyalty_pass(user_id, qr_code_data, mall_name):
    credentials = service_account.Credentials.from_service_account_file(
        'path/to/service-account-key.json',
        scopes=['https://www.googleapis.com/auth/wallet_object.issuer']
    )
    
    service = build('walletobjects', 'v1', credentials=credentials)
    
    loyalty_object = {
        'id': f'{user_id}_{mall_name}',
        'classId': 'your-class-id',
        'state': 'ACTIVE',
        'barcode': {
            'type': 'QR_CODE',
            'value': qr_code_data,
            'alternateText': mall_name
        },
        'accountName': mall_name,
        'accountId': user_id,
        'loyaltyPoints': {
            'label': 'Points',
            'balance': '0'
        }
    }
    
    response = service.loyaltyobject().insert(body=loyalty_object).execute()
    return response
```

#### 2.2 更新 Pass（根據 GPS 位置）

```python
def update_pass_by_location(user_id, latitude, longitude, qr_code_data):
    # 1. 根據 GPS 位置找到最近的商場
    nearest_mall = find_nearest_mall(latitude, longitude)
    
    # 2. 獲取該商場對應的會員卡 QR code
    # （從數據庫或會員系統獲取）
    
    # 3. 更新 Google Wallet Pass
    pass_id = f'{user_id}_{nearest_mall.name}'
    
    service = build('walletobjects', 'v1', credentials=credentials)
    
    # 獲取現有 Pass
    existing_pass = service.loyaltyobject().get(
        resourceId=pass_id
    ).execute()
    
    # 更新 QR code
    existing_pass['barcode']['value'] = qr_code_data
    existing_pass['barcode']['alternateText'] = nearest_mall.name
    
    # 保存更新
    updated_pass = service.loyaltyobject().update(
        resourceId=pass_id,
        body=existing_pass
    ).execute()
    
    return updated_pass
```

### 階段 3: Flutter 客戶端實現

#### 3.1 添加依賴

```yaml
dependencies:
  http: ^1.1.0  # 用於調用後端 API
  geolocator: ^11.0.0  # GPS 定位（已有）
  location: ^5.0.0  # 位置變化監聽
```

#### 3.2 創建 Wallet Service

```dart
// lib/services/wallet_service.dart
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'location_service.dart';

class WalletService {
  static const String _baseUrl = 'https://your-backend-api.com';
  
  /// 添加會員卡到 Google Wallet
  static Future<String?> addToGoogleWallet({
    required String userId,
    required String qrCodeData,
    required String mallName,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/wallet/add'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'qrCodeData': qrCodeData,
          'mallName': mallName,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['saveUrl']; // Google Wallet 添加 URL
      }
      return null;
    } catch (e) {
      print('Error adding to Google Wallet: $e');
      return null;
    }
  }
  
  /// 根據 GPS 位置更新 Wallet Pass
  static Future<bool> updatePassByLocation({
    required String userId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/wallet/update-by-location'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'latitude': latitude,
          'longitude': longitude,
        }),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating pass: $e');
      return false;
    }
  }
}
```

#### 3.3 GPS 位置監聽和自動更新

```dart
// lib/services/location_update_service.dart
import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'location_service.dart';
import 'wallet_service.dart';
import 'preferences_service.dart';

class LocationUpdateService {
  static StreamSubscription<Position>? _positionStream;
  static Position? _lastPosition;
  static const double _updateThreshold = 100; // 100米變化才更新
  
  /// 開始監聽位置變化
  static void startLocationMonitoring(String userId) {
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: _updateThreshold, // 100米變化才觸發
      ),
    ).listen(
      (Position position) {
        _handleLocationUpdate(position, userId);
      },
      onError: (error) {
        print('Location stream error: $error');
      },
    );
  }
  
  /// 處理位置更新
  static Future<void> _handleLocationUpdate(
    Position position,
    String userId,
  ) async {
    // 檢查位置是否有顯著變化
    if (_lastPosition != null) {
      final distance = Geolocator.distanceBetween(
        _lastPosition!.latitude,
        _lastPosition!.longitude,
        position.latitude,
        position.longitude,
      );
      
      // 如果變化小於閾值，不更新
      if (distance < _updateThreshold) {
        return;
      }
    }
    
    _lastPosition = position;
    
    // 檢查用戶是否啟用了自動更新
    final autoUpdateEnabled = await PreferencesService.getAutoUpdateWallet();
    if (!autoUpdateEnabled) {
      return;
    }
    
    // 更新 Wallet Pass
    await WalletService.updatePassByLocation(
      userId: userId,
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
  
  /// 停止監聽
  static void stopLocationMonitoring() {
    _positionStream?.cancel();
    _positionStream = null;
  }
}
```

### 階段 4: UI 集成

在會員卡詳情頁添加"添加到 Google Wallet"按鈕，並在設置中添加自動更新開關。

## 數據流程

```
1. 用戶添加會員卡
   ↓
2. 用戶點擊"添加到 Google Wallet"
   ↓
3. Flutter App → 後端 API → Google Wallet API
   ↓
4. 返回添加 URL，用戶點擊添加到錢包
   ↓
5. GPS 監聽服務啟動
   ↓
6. 位置變化 → 查找最近商場 → 獲取對應 QR code
   ↓
7. 後端更新 Google Wallet Pass
   ↓
8. Google Wallet 自動同步更新
```

## 注意事項

### 技術限制

1. **需要後端服務器**
   - Google Wallet API 需要服務端認證
   - 不能完全在客戶端完成

2. **成本考慮**
   - Google Wallet API 有使用限制
   - 需要考慮 API 調用成本

3. **QR Code 數據來源**
   - 需要從會員系統獲取每個商場的 QR code
   - 可能需要與各商場的 API 集成

### 隱私和安全

1. **用戶位置數據**
   - 需要明確告知用戶位置追蹤用途
   - 遵守 GDPR/隱私法規

2. **API 安全**
   - 服務帳號憑證必須保密
   - 使用 HTTPS 加密通信

## 簡化實現方案（無後端）

如果暫時沒有後端服務器，可以：

1. **生成 Pass 文件**
   - 使用客戶端生成 Pass JSON
   - 但無法動態更新（需要後端）

2. **分享 QR 碼**
   - 讓用戶分享 QR 碼圖片
   - 手動添加到 Google Wallet

## 推薦實施順序

1. ✅ **階段 1**: 設置 Google Cloud 項目和 API
2. ✅ **階段 2**: 實現後端服務器（最小可行版本）
3. ✅ **階段 3**: Flutter 客戶端集成
4. ✅ **階段 4**: GPS 監聽和自動更新
5. ✅ **階段 5**: UI 優化和測試

## 參考資源

- [Google Wallet API 文檔](https://developers.google.com/wallet)
- [Google Wallet REST API](https://developers.google.com/wallet/generic/rest)
- [Flutter HTTP 插件](https://pub.dev/packages/http)

