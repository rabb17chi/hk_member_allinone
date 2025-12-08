# Google Wallet & Apple Wallet 集成指南

## 概述

將會員卡添加到 Google Wallet 和 Apple Wallet 可以讓用戶更方便地訪問他們的會員卡，無需打開應用。

## 實現方式

### 方案 1: 使用 `wallet_flow` 插件（推薦）

這是最簡單的方式，但需要後端服務器支持。

#### 步驟：

1. **添加依賴**：
```yaml
dependencies:
  wallet_flow: ^1.0.0
```

2. **配置要求**：
   - **Apple Wallet**: 需要 Apple Developer 帳號和 Pass Type ID
   - **Google Wallet**: 需要 Google Cloud 項目和服務帳號憑證

### 方案 2: 使用原生 Platform Channel（更靈活）

直接使用 Platform Channel 調用原生 API。

## 實現複雜度

### Apple Wallet (PassKit)
- ✅ **優點**: 用戶體驗好，支持鎖屏顯示
- ❌ **缺點**: 
  - 需要 Apple Developer 帳號（$99/年）
  - 需要 Pass Type ID 註冊
  - 需要服務器端生成和簽名 .pkpass 文件
  - 不能完全在客戶端完成

### Google Wallet
- ✅ **優點**: 跨平台支持
- ❌ **缺點**:
  - 需要 Google Cloud 項目
  - 需要服務器端 API 調用
  - 需要 OAuth 2.0 認證

## 簡化方案：分享 QR 碼圖片

如果不想設置服務器，可以實現：
1. **分享功能**: 讓用戶分享 QR 碼圖片
2. **保存到相冊**: 用戶可以手動添加到錢包（某些錢包支持）
3. **生成 Pass 文件**: 使用簡化的客戶端生成（功能有限）

## 推薦實現步驟

### 階段 1: 添加"分享到錢包"按鈕
- 在會員卡詳情頁添加按鈕
- 實現分享 QR 碼圖片功能

### 階段 2: 後端服務器（如果需要完整功能）
- 設置服務器生成 .pkpass 文件（Apple）
- 設置 Google Wallet API（Google）
- 實現簽名和分發

### 階段 3: 集成錢包插件
- 使用 `wallet_flow` 或自定義 Platform Channel
- 實現添加卡片到錢包的功能

## 當前建議

由於錢包集成需要：
1. **Apple**: Pass Type ID + 服務器簽名
2. **Google**: Google Cloud 項目 + API 憑證

建議先實現**分享 QR 碼**功能，讓用戶可以：
- 分享 QR 碼圖片
- 保存到相冊
- 手動添加到錢包（如果支持）

等有後端服務器後，再實現完整的自動添加功能。

