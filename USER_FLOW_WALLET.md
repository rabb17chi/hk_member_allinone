# 用戶視角的 Google Wallet + GPS 更新流程

## 整體架構

```
用戶設備 (Flutter App)
    ↕ HTTP/HTTPS API
後端服務器
    ↕ Google Wallet API
Google Wallet
```

## 用戶流程詳解

### 階段 1: 初始設置（一次性）

#### 1.1 用戶註冊/登錄
```
用戶操作：
1. 打開應用
2. 註冊帳號（或使用 Google/Apple 登錄）
3. 輸入基本資訊（姓名、電話等）

系統自動：
- 創建用戶 ID
- 在後端數據庫存儲用戶資訊
- 返回用戶 Token（用於後續 API 調用）
```

**API 調用示例：**
```dart
POST /api/auth/register
{
  "email": "user@example.com",
  "name": "張三",
  "phone": "+85212345678"
}

Response:
{
  "userId": "user_123456",
  "token": "jwt_token_here",
  "status": "success"
}
```

#### 1.2 綁定會員卡
```
用戶操作：
1. 在應用中掃描/添加會員卡 QR code
2. 選擇對應的商場/應用（如 "The Point"）
3. 確認添加

系統自動：
- 將 QR code 數據存儲到後端
- 關聯用戶 ID 和會員卡
- 為每個商場生成對應的 Wallet Pass
```

**API 調用示例：**
```dart
POST /api/memberships/add
Headers: {
  "Authorization": "Bearer jwt_token_here"
}
Body: {
  "userId": "user_123456",
  "appName": "The Point",
  "qrCodeData": "original_qr_code_data",
  "mallName": "APM"
}

Response: {
  "membershipId": "membership_789",
  "walletPassId": "pass_abc123",
  "status": "created"
}
```

### 階段 2: 添加到 Google Wallet

#### 2.1 用戶點擊"添加到 Google Wallet"
```
用戶操作：
1. 在會員卡詳情頁點擊"添加到 Google Wallet"按鈕
2. 選擇要添加的商場（如果有多個）

系統自動：
- Flutter App 調用後端 API
- 後端生成 Google Wallet Pass 對象
- 返回 Google Wallet 添加 URL
- 打開瀏覽器或 Google Wallet App
- 用戶確認添加到錢包
```

**API 調用流程：**
```dart
// 1. Flutter App 請求創建 Wallet Pass
POST /api/wallet/create-pass
Headers: {
  "Authorization": "Bearer jwt_token_here"
}
Body: {
  "userId": "user_123456",
  "membershipId": "membership_789",
  "mallName": "APM"
}

// 2. 後端響應
Response: {
  "saveUrl": "https://pay.google.com/gp/v/save/xxxxx",
  "passId": "pass_abc123",
  "status": "ready"
}

// 3. Flutter App 打開 saveUrl
// 用戶在 Google Wallet 中確認添加
```

#### 2.2 添加到錢包後的狀態
```
系統自動：
- 後端記錄 Pass ID
- 關聯用戶 ID、會員卡 ID、Pass ID
- 設置初始 QR code（當前商場）
```

### 階段 3: GPS 自動更新（後台運行）

#### 3.1 用戶授權位置權限
```
用戶操作：
1. 應用請求位置權限
2. 用戶允許"始終允許"或"使用時允許"
3. 在設置中開啟"自動更新 Wallet"

系統自動：
- 開始監聽 GPS 位置變化
- 每當位置變化超過 100 米時觸發更新
```

#### 3.2 位置變化觸發更新
```
用戶操作：
- 無需操作（完全自動）

系統自動流程：
1. GPS 檢測到位置變化（例如：從 APM 移動到 MOKO）
2. Flutter App 發送位置到後端
3. 後端查找最近商場
4. 後端獲取該商場對應的 QR code
5. 後端更新 Google Wallet Pass
6. Google Wallet 自動同步更新
```

**API 調用流程：**
```dart
// 1. Flutter App 發送位置更新
POST /api/wallet/update-by-location
Headers: {
  "Authorization": "Bearer jwt_token_here"
}
Body: {
  "userId": "user_123456",
  "latitude": 22.3122,
  "longitude": 114.2258,
  "timestamp": "2025-01-15T10:30:00Z"
}

// 2. 後端處理
// - 查找最近商場（例如：APM）
// - 查詢用戶在該商場的會員卡 QR code
// - 更新 Google Wallet Pass

// 3. 後端響應
Response: {
  "status": "updated",
  "mallName": "APM",
  "passId": "pass_abc123",
  "newQrCode": "updated_qr_code_data",
  "updatedAt": "2025-01-15T10:30:05Z"
}

// 4. Google Wallet 自動同步（無需用戶操作）
// - Google Wallet 後台服務檢測到 Pass 更新
// - 自動下載新版本
// - 用戶打開 Wallet 時看到更新的 QR code
```

### 階段 4: 用戶查看更新（在 Google Wallet 中）

```
用戶操作：
1. 打開 Google Wallet App
2. 找到會員卡
3. 查看 QR code（已自動更新為當前商場）

系統狀態：
- QR code 已自動更新為最近商場的 QR code
- 無需手動刷新
```

## 完整數據流程圖

```
┌─────────────┐
│  用戶設備   │
│ (Flutter)   │
└──────┬──────┘
       │
       │ 1. 註冊/登錄
       ▼
┌─────────────┐
│  後端服務器 │
│  (API)      │
└──────┬──────┘
       │
       │ 2. 存儲用戶資訊
       ▼
┌─────────────┐
│   數據庫    │
│ (用戶資料)  │
└─────────────┘

┌─────────────┐
│  用戶設備   │
│ (Flutter)   │
└──────┬──────┘
       │
       │ 3. 添加會員卡 QR code
       ▼
┌─────────────┐
│  後端服務器 │
│  (API)      │
└──────┬──────┘
       │
       │ 4. 存儲會員卡數據
       ▼
┌─────────────┐
│   數據庫    │
│ (會員卡)   │
└─────────────┘

┌─────────────┐
│  用戶設備   │
│ (Flutter)   │
└──────┬──────┘
       │
       │ 5. 請求創建 Wallet Pass
       ▼
┌─────────────┐
│  後端服務器 │
│  (API)      │
└──────┬──────┘
       │
       │ 6. 調用 Google Wallet API
       ▼
┌─────────────┐
│ Google      │
│ Wallet API  │
└──────┬──────┘
       │
       │ 7. 返回添加 URL
       ▼
┌─────────────┐
│  用戶設備   │
│ (瀏覽器)    │
└──────┬──────┘
       │
       │ 8. 用戶確認添加
       ▼
┌─────────────┐
│ Google      │
│ Wallet App  │
└─────────────┘

┌─────────────┐
│  用戶設備   │
│ (Flutter)   │
└──────┬──────┘
       │
       │ 9. GPS 位置變化
       │    (自動，每 100 米)
       ▼
┌─────────────┐
│  後端服務器 │
│  (API)      │
└──────┬──────┘
       │
       │ 10. 查找最近商場
       │     → 獲取對應 QR code
       │     → 更新 Wallet Pass
       ▼
┌─────────────┐
│ Google      │
│ Wallet API  │
└──────┬──────┘
       │
       │ 11. 自動同步更新
       ▼
┌─────────────┐
│ Google      │
│ Wallet App  │
│ (QR code    │
│  已更新)    │
└─────────────┘
```

## 用戶需要做的操作

### 一次性設置：
1. ✅ 註冊/登錄帳號
2. ✅ 添加會員卡 QR code
3. ✅ 點擊"添加到 Google Wallet"
4. ✅ 在 Google Wallet 中確認添加
5. ✅ 允許位置權限
6. ✅ 開啟"自動更新"設置

### 之後完全自動：
- ✅ GPS 自動監聽位置
- ✅ 自動檢測商場變化
- ✅ 自動更新 QR code
- ✅ Google Wallet 自動同步

## 後端需要實現的 API

### 1. 用戶認證
- `POST /api/auth/register` - 註冊
- `POST /api/auth/login` - 登錄
- `POST /api/auth/refresh` - 刷新 Token

### 2. 會員卡管理
- `POST /api/memberships/add` - 添加會員卡
- `GET /api/memberships/list` - 獲取會員卡列表
- `DELETE /api/memberships/{id}` - 刪除會員卡

### 3. Wallet 操作
- `POST /api/wallet/create-pass` - 創建 Wallet Pass
- `POST /api/wallet/update-by-location` - 根據位置更新
- `GET /api/wallet/passes` - 獲取用戶的 Pass 列表

### 4. 商場和 QR Code
- `GET /api/malls/nearby` - 獲取附近商場
- `GET /api/memberships/{id}/qr-code/{mallName}` - 獲取特定商場的 QR code

## 數據存儲結構

### 用戶表
```sql
users (
  id: string (主鍵)
  email: string
  name: string
  phone: string
  created_at: datetime
)
```

### 會員卡表
```sql
memberships (
  id: string (主鍵)
  user_id: string (外鍵)
  app_name: string
  qr_code_data: string
  classification: string
  created_at: datetime
)
```

### Wallet Pass 表
```sql
wallet_passes (
  id: string (主鍵)
  user_id: string (外鍵)
  membership_id: string (外鍵)
  google_pass_id: string (Google Wallet Pass ID)
  current_mall: string
  current_qr_code: string
  created_at: datetime
  updated_at: datetime
)
```

### 商場 QR Code 映射表
```sql
mall_qr_codes (
  id: string (主鍵)
  membership_id: string (外鍵)
  mall_name: string
  qr_code_data: string
  created_at: datetime
)
```

## 關鍵問題解答

### Q1: 用戶如何獲取每個商場的 QR code？
**A:** 有兩種方式：
1. **預先存儲**：用戶添加會員卡時，輸入所有商場的 QR code
2. **API 獲取**：後端調用各商場的會員 API 獲取（需要集成）

### Q2: 更新是即時的嗎？
**A:** 
- GPS 檢測：即時（每 100 米變化）
- 後端處理：幾秒內
- Google Wallet 同步：通常 1-5 分鐘內自動同步

### Q3: 用戶需要打開應用才能更新嗎？
**A:** 
- **不需要**！GPS 監聽可以在後台運行
- 但需要用戶授權"始終允許"位置權限
- 後端也可以定期輪詢位置（如果應用關閉）

### Q4: 如果用戶沒有網絡怎麼辦？
**A:**
- GPS 更新會失敗，但會重試
- 用戶可以手動刷新
- 可以實現離線緩存機制

## 實施優先級

### MVP（最小可行產品）
1. ✅ 用戶註冊/登錄
2. ✅ 添加會員卡
3. ✅ 添加到 Google Wallet（單個商場）
4. ✅ 手動刷新 QR code

### 完整功能
5. ✅ GPS 自動更新
6. ✅ 多商場支持
7. ✅ 後台自動同步
8. ✅ 離線支持

