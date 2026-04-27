實作步驟
Step 1：專案初始化

建立 Flutter 專案，設定 pubspec.yaml 加入依賴套件
設定 Android / iOS 的檔案讀寫權限（AndroidManifest.xml、Info.plist）
建立 Dio 單例，統一設定 baseUrl、timeout、語言 header

Step 2：API 串接層

對應 /zh/Media/Audio endpoint（預設中文）
Model 對應 API response 結構：id, title, url, category 等欄位
實作 分頁參數：確認 API 的 page / $top / $skip 參數格式（OData 風格）

Step 3：本地儲存管理

用 path_provider 取得 getApplicationDocumentsDirectory() 作為儲存根目錄
建立統一的 LocalStorageService，方法包含：

fileExists(url) → 依 url 轉換成固定檔名判斷是否存在
getLocalPath(url) → 回傳本地完整路徑
saveFile(url, bytes) → 寫入檔案




檔名建議：對 url 做 MD5 hash 或取最後路徑段，避免特殊字元問題

Step 4：頁面 1 — 列表頁

ListView.builder 搭配 ScrollController
滾動到底部觸發 fetchNextPage()，加上 debounce 防重複觸發
每個 AudioListTile：

顯示 title
判斷本地檔案存在 → 顯示「播放」按鈕
不存在 → 顯示「下載」按鈕
下載中 → 顯示進度指示器（CircularProgressIndicator + 百分比）


下載完成後，該 cell 狀態需即時更新（setState 或 provider notify）

Step 5：下載邏輯

使用 Dio.download() 支援進度回調 onReceiveProgress
並發控制：同時只允許 N 個下載任務（可用 Queue 或 semaphore 概念）
錯誤處理：網路中斷、磁碟空間不足需有 fallback UI

Step 6：頁面 2 — 播放頁

接收本地檔案路徑作為參數
畫面中央顯示 Filename（去掉副檔名或取 title）
播放器初始化 just_audio 並 setFilePath(localPath)
播放狀態監聽：playerStateStream 驅動 UI，按鈕顯示播放或暫停 icon
離開頁面時 dispose() 釋放播放器資源

Step 7：測試與收尾

撰寫 Repository 層的 unit test（mock datasource）
Widget test 驗證下載/播放按鈕切換邏輯
確認 iOS / Android 雙平台權限與路徑行為一致


效能優化清單（資深工程師必備）
列表效能

const constructor：所有不變的 Widget 加上 const，減少 rebuild
ListView.builder 而非 ListView：lazy rendering，只建構可見項目
RepaintBoundary：包裹每個 tile，隔離重繪範圍
圖片/icon 快取：若未來有縮圖，使用 cached_network_image

狀態管理效能

下載狀態用 Map<String, DownloadState> 管理，避免整個列表 rebuild
Riverpod 用 select() 讓 widget 只監聽自己需要的狀態切片
分頁資料用 immutable list + 差異更新，而非整個替換

網路 & IO

Dio CancelToken：離開頁面時取消進行中的請求
下載前檢查磁碟可用空間
檔案寫入用 isolate 或 compute() 移到背景執行緒，避免 jank

播放器

播放器應為 全域單例（singleton service），避免跨頁面重複初始化
考慮 audio_service 套件支援背景播放與系統媒體控制通知

架構層面

Repository 抽象介面：方便替換實作、方便 mock 測試
UseCase 單一職責：DownloadAudioUseCase 只做下載，邏輯不散落在 UI 層
Error handling 統一：Either<Failure, Success> 模式（dartz 套件），避免 try-catch 散落各處


開發優先順序建議
API 串接確認 → 本地儲存服務 → 列表 UI + 分頁 
→ 下載功能 → 播放頁 → 狀態切換整合 → 優化 & 測試
確認方向後，可以開始逐步產生程式碼。