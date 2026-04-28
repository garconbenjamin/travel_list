# Travel List

A Flutter app for browsing and playing Taipei travel audio guides.

---

## API

- **Source**: [Taipei Travel Open API](https://www.travel.taipei/open-api/swagger/ui/index)
- **Endpoint**: `GET /{lang}/Media/Audio`
- **Pagination**: OData-style `$skip` / `$top` query parameters

---

## Features

### 列表頁
- 串接語音導覽 API，顯示可滾動列表
- Infinite scroll 自動載入下一頁，附加 debounce 防止重複觸發
- 每個項目顯示標題與操作按鈕：
  - 檔案不存在本地 → **下載按鈕**，下載中顯示進度
  - 檔案已存在本地 → **播放按鈕**，進入播放頁

### 播放頁
- 顯示音訊檔案名稱
- 播放 / 暫停控制，播放進度條與時間顯示
- 離開頁面自動 `dispose` 播放器釋放資源

---

## Highlights

**Isolate 寫入檔案**
下載完成後透過 `Isolate.run()` 在背景 Isolate 執行檔案寫入，避免 IO 操作阻塞 UI thread。

**下載錯誤處理**
區分 `DioException`（網路連線異常）與 `FileSystemException`（儲存空間不足或檔案存取錯誤），於 cell 上顯示對應錯誤訊息。

**Infinite Scroll Debounce**
`ScrollController` 監聽滾動位置，搭配 debounce 防止滑動到底部時重複觸發 fetch，確保每次只發出一個請求。

---

## Architecture

目前狀態管理保留在各自頁面（`StatefulWidget`），適合小型專案，避免過度設計。

若未來需要擴充，建議方向：

```
現在                          未來可擴充
────────────────────────────  ──────────────────────────
StatefulWidget (各頁面)    →  Riverpod Provider
Local file check in page   →  LocalStorageService 統一管理
Download logic in widget   →  DownloadUseCase 抽離
```

---

## Tech Stack

| 用途 | 套件 |
|---|---|
| HTTP / 下載 | `dio` |
| 本地路徑 | `path_provider` |
| 音訊播放 | `just_audio` |

---

## Getting Started

```bash
# 安裝套件
flutter pub get

# 執行（選擇裝置）
flutter run

# 建置 Android APK
flutter build apk --release

# 建置 iOS
flutter build ios --release
```

---

## Permissions

**Android** `AndroidManifest.xml`
```xml


```

**iOS** `Info.plist`
```xml
UIBackgroundModes

    audio

```
