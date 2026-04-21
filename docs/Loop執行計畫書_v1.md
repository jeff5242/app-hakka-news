# 客新聞 App — Loop 自動化執行計畫書

> **版本**: v1.0 | **日期**: 2026-04-21  
> **目的**: 定義以 Claude Code `/loop` 方式分階段建構 App 的執行規格、限制條件、與完成驗收標準

---

## 設計原則

每個 Loop Phase 遵循以下結構：

```
Loop Phase N: [名稱]
├── 輸入前提 (Prerequisites)    — 上一個 Phase 的產出物
├── 執行範圍 (Scope)            — 明確要做什麼、不做什麼
├── 規格限制 (Constraints)      — 技術約束、命名規範、禁止事項
├── 完成定義 (Definition of Done) — 必須全部通過才算完成
│   ├── 編譯檢查 ✅
│   ├── 靜態分析 ✅
│   ├── 單元測試 ✅
│   ├── Widget 測試 ✅ (視情況)
│   └── 人工驗收點 ✅ (視情況)
└── 產出物 (Deliverables)       — 具體的檔案/目錄清單
```

---

## 全域規格限制 (適用所有 Phase)

### 技術約束

| 項目 | 規範 |
|------|------|
| Flutter 版本 | 3.x stable (最新穩定版) |
| Dart 版本 | 隨 Flutter 對應版本 |
| 最低平台 | iOS 15.0 / Android API 26 |
| 狀態管理 | `flutter_riverpod` (Riverpod 2.x, 使用 code generation) |
| 路由 | `go_router` |
| HTTP | `dio` |
| 架構 | Feature-first, 每個 feature 下 data/domain/presentation/providers |
| null safety | 嚴格模式，禁止 `// ignore: ...` 繞過 |

### 程式碼規範

| 項目 | 規範 |
|------|------|
| 語言 | Dart，UI 文字使用繁體中文 (zh-TW) |
| 檔案命名 | snake_case (如 `news_list_screen.dart`) |
| 類別命名 | PascalCase (如 `NewsListScreen`) |
| 常數 | 集中在 `core/` 下對應檔案，禁止 magic number |
| import 排序 | dart → package → project relative (由 `dart fix` 或 analyzer 檢查) |
| 禁止項目 | `print()` (用 `debugPrint` 或 `logger`)、`dynamic` 型別 (除非 JSON decode)、`!` 強制拆包 (用 `?` + null check) |

### 測試規範

| 層級 | 框架 | 涵蓋範圍 | 命名規則 |
|------|------|---------|---------|
| Unit Test | `flutter_test` | Repository、Model、Utils | `test/unit/{feature}/{class}_test.dart` |
| Widget Test | `flutter_test` | 單一 Widget 渲染 + 互動 | `test/widget/{feature}/{widget}_test.dart` |
| Integration Test | `integration_test` | 跨模組端到端 (最後 Phase) | `integration_test/{flow}_test.dart` |
| Mock | `mocktail` | HTTP client、Repository | 禁止 mock 內部實作細節 |

### Git 規範

| 項目 | 規範 |
|------|------|
| 分支策略 | 每個 Phase 一個 branch: `phase/N-name` |
| Commit 格式 | `feat(module): 描述` / `fix(module): 描述` / `test(module): 描述` |
| 每個 Phase 完成 | merge 至 `main`，打 tag `phase-N-done` |

---

## Phase 0: 專案初始化

### 執行範圍

- `flutter create` 建立專案
- 設定 `pubspec.yaml` (所有依賴套件)
- 建立目錄骨架 (不含實作)
- 設定 `analysis_options.yaml` (嚴格 lint)
- 設定主題 (AppTheme light + dark)
- 設定 GoRouter 路由骨架 (所有 route，頁面用 Placeholder)
- 設定 Dio client 骨架 (base URL、interceptor 架構)

### 規格限制

- 所有 placeholder 頁面統一使用 `Scaffold(body: Center(child: Text('頁面名稱')))` 格式
- `pubspec.yaml` 只加入確定會用的套件，不要加 dev 階段可能用到的
- 不要初始化 Firebase (需要實際的 `google-services.json`，Phase 5 再處理)

### 完成定義

```bash
# 全部必須通過 ✅
flutter analyze                    # 0 issues
flutter test                       # 0 tests (尚無測試，但不應有錯)
flutter build apk --debug          # 編譯成功
flutter build ios --debug --no-codesign  # 編譯成功 (macOS)
```

**人工驗收**:
- [ ] `flutter run` 可啟動，顯示 Splash → 自動跳至 Home placeholder
- [ ] 5 個 Tab 可切換，每個 Tab 顯示對應名稱
- [ ] 暗色模式切換正常 (手動改 `themeMode` 驗證)

### 產出物

```
app-hakka-news/
├── pubspec.yaml
├── analysis_options.yaml
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── theme/
│   │   ├── network/
│   │   ├── router/
│   │   ├── storage/
│   │   ├── providers/
│   │   ├── exceptions/
│   │   └── utils/
│   ├── features/
│   │   ├── auth/
│   │   ├── news/
│   │   ├── radio/
│   │   ├── vote/
│   │   └── more/
│   └── widgets/
└── test/
    ├── unit/
    └── widget/
```

---

## Phase 1: Core 層 + 資料模型

### 輸入前提

- Phase 0 完成，5 Tab 骨架可執行

### 執行範圍

1. **網路層實作**
   - `WpApiClient` — 處理 WP REST API 特殊邏輯 (`_embed` 自動附加、分頁 header 解析、HTML entity decode)
   - `RadioApiClient` — 講客廣播 API client
   - `AppApiClient` — 自建後端 client (Auth, Vote, Bookmark)
   - `AuthInterceptor` — JWT 自動附加 + token refresh
   - `RetryInterceptor` — 5xx/timeout 重試 (max 2)
   - `ErrorInterceptor` — 統一錯誤轉換為 `AppException`

2. **資料模型 (domain)**
   - `NewsArticle` — 含 `fromWpJson()` 工廠方法，處理 `_embedded` 映射
   - `NewsCategory` — WP category
   - `RadioCategory`, `RadioProgram`
   - `Poll`, `PollOption`
   - `User`
   - `Bookmark`
   - `PaginatedResult<T>`

3. **AppException 體系**
   - `NetworkException`, `ServerException`, `AuthException`, `NotFoundException`, `ConflictException`, `TimeoutException`

4. **工具類**
   - `DateFormatter` — 相對時間 (X分鐘前/X小時前/X天前/M月D日)
   - `HtmlUtils` — HTML entity decode
   - `DurationFormatter` — 秒數轉 "03:25" / "1:02:30"

### 規格限制

- Model 的 `fromJson` / `toJson` 使用 `json_serializable` + `freezed`，不手寫
- WP API 的 `title.rendered` 在 model 層自動 decode HTML entities
- 所有 API client 使用 Riverpod Provider 提供 singleton
- `AppException` 使用 `sealed class`

### 完成定義

```bash
flutter analyze                    # 0 issues
flutter test test/unit/            # 全部通過
```

**必要測試清單**:

| 測試 | 驗證內容 |
|------|---------|
| `news_article_test.dart` | `fromWpJson()` 正確解析 `_embedded` 欄位 (author, featuredmedia, categories) |
| `news_article_test.dart` | HTML entities (`&#8217;`, `&amp;`) 在 title 中被正確 decode |
| `news_article_test.dart` | `featured_media` 為 0 時 thumbnailUrl 為 null |
| `paginated_result_test.dart` | `hasMore` 邏輯正確 (currentPage < totalPages) |
| `date_formatter_test.dart` | 各時間區間的相對時間格式正確 |
| `duration_formatter_test.dart` | 0s→"00:00", 65s→"01:05", 3661s→"1:01:01" |
| `html_utils_test.dart` | 常見 HTML entities 解碼 |
| `wp_api_client_test.dart` | 分頁 header 解析 (`X-WP-Total`, `X-WP-TotalPages`) |
| `error_interceptor_test.dart` | HTTP 401→AuthException, 404→NotFoundException, 500→ServerException |
| `poll_test.dart` | `fromJson()` 正確解析含 options 陣列 |
| `radio_program_test.dart` | `fromJson()` 正確解析，duration_sec 為 int |

**測試數量下限**: ≥ 20 個 test cases

---

## Phase 2: 認證模組 (Auth)

### 輸入前提

- Phase 1 完成，所有 model 和 network 層就緒

### 執行範圍

1. **AuthRepository**
   - `loginWithLine(code)` → JWT
   - `loginWithGoogle(idToken)` → JWT
   - `refreshToken()` → 新 JWT
   - `logout()`
   - `getCurrentUser()` → User?

2. **AuthProvider (Riverpod)**
   - `AuthState` (status, user, token)
   - `AuthNotifier` — 管理登入/登出/refresh/訪客模式切換

3. **LoginScreen UI**
   - 品牌 Logo + LINE 按鈕 + Google 按鈕 + 訪客連結
   - Loading 狀態處理

4. **Token 持久化**
   - `flutter_secure_storage` 儲存/讀取 JWT
   - App 啟動時自動恢復登入狀態

5. **路由守衛**
   - GoRouter `redirect` — 根據 AuthStatus 決定是否導向 login

6. **LoginPromptSheet** (共用 Widget)
   - 訪客操作受限功能時彈出的登入提示 BottomSheet

### 規格限制

- **不要實際呼叫 LINE/Google SDK** — 使用抽象介面 `SocialAuthService`，實作中先用 mock
- 原因: 需要 LINE Channel ID 和 Google OAuth Client ID (待確認事項 #1, #2)
- `AuthInterceptor` 在 token 過期前 5 分鐘自動觸發 refresh
- Refresh 失敗降級為 guest，**不**跳轉登入頁，**不**中斷使用流程
- 訪客模式不需要任何 token，可直接瀏覽新聞/廣播

### 完成定義

```bash
flutter analyze                    # 0 issues
flutter test                       # 全部通過
```

**必要測試清單**:

| 測試 | 驗證內容 |
|------|---------|
| `auth_repository_test.dart` | loginWithLine 成功 → 回傳 User + Token |
| `auth_repository_test.dart` | loginWithGoogle 成功 → 回傳 User + Token |
| `auth_repository_test.dart` | refreshToken 成功 → 更新 token |
| `auth_repository_test.dart` | refreshToken 失敗 → 拋出 AuthException |
| `auth_provider_test.dart` | 初始狀態為 unknown → 讀取 storage 後轉為 authenticated 或 guest |
| `auth_provider_test.dart` | 登入成功 → status 變為 authenticated |
| `auth_provider_test.dart` | 登出 → 清除 token，status 變為 unauthenticated |
| `auth_provider_test.dart` | 訪客模式 → status 為 guest，user 為 null |
| `auth_interceptor_test.dart` | 請求自動附加 Bearer token |
| `auth_interceptor_test.dart` | 401 response → 觸發 refresh → 重送原始請求 |
| `auth_interceptor_test.dart` | refresh 也失敗 → 降級 guest，不無限迴圈 |
| `login_screen_test.dart` (Widget) | 3 個登入選項都可見 |
| `login_screen_test.dart` (Widget) | 點擊訪客連結 → 導航至 home |
| `login_prompt_sheet_test.dart` (Widget) | 顯示 LINE + Google 按鈕 |

**測試數量下限**: ≥ 15 個 test cases

**人工驗收**:
- [ ] App 啟動 → Splash → 自動跳至 LoginScreen
- [ ] 點擊「先逛逛」→ 進入首頁 (訪客模式)
- [ ] LoginScreen UI 與 Mockup 一致 (Logo 居中、按鈕顏色正確)

---

## Phase 3: 新聞模組 (News)

### 輸入前提

- Phase 2 完成，Auth 流程可運作 (含訪客模式)

### 執行範圍

1. **NewsRepository**
   - `getNewsList(page, categoryId?, search?)` → `PaginatedResult<NewsArticle>`
   - `getNewsDetail(id)` → `NewsArticle`
   - `getCategories()` → `List<NewsCategory>`
   - `getStickyPosts()` → `List<NewsArticle>` (Hero 區)

2. **News Providers**
   - `newsListProvider(categoryId)` — 支援分頁 + 刷新
   - `newsDetailProvider(id)` — 單篇文章
   - `categoriesProvider` — 分類列表 (快取 24hr)
   - `stickyPostsProvider` — 置頂文章

3. **NewsListScreen (Tab 1)**
   - Hero 區 (Bento Grid — 置頂文章)
   - 分類 Tab Bar (水平滑動)
   - 新聞條列 (NewsCard)
   - Pull-to-Refresh
   - Infinite Scroll (觸底載入)

4. **NewsDetailScreen**
   - 文章標題、分類標籤、作者、時間
   - HTML 內文渲染 (`flutter_widget_from_html_core`)
   - 收藏按鈕 (★ toggle，此階段 UI only，不接後端)
   - 分享按鈕 (`share_plus`)

5. **搜尋功能**
   - AppBar 搜尋 icon → `SearchDelegate`
   - debounce 500ms → WP API `?search=`
   - 搜尋歷史 (SharedPreferences，最近 10 筆)

6. **共用 Widget**
   - `NewsCard` — 分類標籤 + 標題 + 時間 + 縮圖
   - `CategoryTag` — 橘底白字小標籤
   - `HeroSection` — Bento Grid 排列
   - `ShimmerPlaceholder` — 載入中骨架屏
   - `ErrorStateWidget` — 載入失敗 + 重試按鈕
   - `EmptyStateWidget` — 無資料提示

### 規格限制

- **使用真實 WP API** — `https://hakkanews.tw/wp-json/wp/v2/posts?_embed`
  - 若 API 不可用，建立 `MockNewsRepository` 回傳假資料，並在 Provider 中可切換
- 圖片使用策略: Hero 用 `large` size，列表用 `medium` size
- 相對時間格式: <1h→"X分鐘前", <24h→"X小時前", <7d→"X天前", ≥7d→"M月D日"
- 分類 Tab 切換時，如有快取直接顯示，背景靜默更新
- **不要**在此階段實作 TTS 播放 (Phase 6)
- **不要**在此階段實作收藏後端 (Phase 5)
- HTML 渲染中的 `<iframe>` 先忽略 (不嵌入 WebView)

### 完成定義

```bash
flutter analyze                    # 0 issues
flutter test                       # 全部通過
```

**必要測試清單**:

| 測試 | 驗證內容 |
|------|---------|
| `news_repository_test.dart` | getNewsList 正確解析 WP response + 分頁 |
| `news_repository_test.dart` | getNewsList 帶 categoryId 篩選 |
| `news_repository_test.dart` | getNewsDetail 返回完整文章 |
| `news_repository_test.dart` | getStickyPosts 正確篩選 sticky=true |
| `news_repository_test.dart` | getCategories 返回分類列表 |
| `news_repository_test.dart` | API 404 → 拋出 NotFoundException |
| `news_list_provider_test.dart` | 初始載入 → isLoading → 資料填充 |
| `news_list_provider_test.dart` | loadMore → 追加資料、currentPage +1 |
| `news_list_provider_test.dart` | refresh → 重置為第1頁 |
| `news_list_provider_test.dart` | 切換分類 → 重新載入 |
| `news_card_test.dart` (Widget) | 顯示標題、分類、時間、縮圖 |
| `news_card_test.dart` (Widget) | 標題超過2行 → ellipsis |
| `news_card_test.dart` (Widget) | 無縮圖 → 顯示佔位圖 |
| `hero_section_test.dart` (Widget) | 3 則置頂 → Bento Grid 佈局 |
| `hero_section_test.dart` (Widget) | 0 則置頂 → 不顯示 Hero 區 |
| `category_tab_bar_test.dart` (Widget) | 渲染分類列表 + 可滑動 |
| `news_detail_screen_test.dart` (Widget) | 渲染標題、作者、日期 |
| `news_detail_screen_test.dart` (Widget) | 分享按鈕可點擊 |
| `search_test.dart` | debounce 後才發送請求 |

**測試數量下限**: ≥ 20 個 test cases

**人工驗收**:
- [ ] 首頁載入真實新聞列表 (或 Mock 資料)
- [ ] Hero 區顯示置頂文章 (大圖 + 2小圖 Bento 佈局)
- [ ] 分類 Tab 切換載入對應分類新聞
- [ ] 下拉刷新、觸底載入下一頁
- [ ] 點擊新聞 → 進入詳情頁，HTML 內文正確渲染
- [ ] 搜尋可用，輸入關鍵字後顯示結果
- [ ] 載入中顯示 shimmer 骨架屏
- [ ] 無網路時顯示 ErrorStateWidget + 重試按鈕

---

## Phase 4: 廣播模組 (Radio)

### 輸入前提

- Phase 3 完成，新聞模組可運作

### 執行範圍

1. **RadioRepository**
   - `getCategories()` → `List<RadioCategory>`
   - `getProgramsByCategory(categoryId, page)` → `PaginatedResult<RadioProgram>`
   - `getProgramDetail(programId)` → `RadioProgram`

2. **AudioPlayerService** (核心服務)
   - 基於 `just_audio` + `audio_service`
   - 播放 / 暫停 / seek / 倍速 / 上下集
   - 背景播放 + 鎖屏控制 + 通知列
   - 播放佇列管理

3. **Radio Providers**
   - `radioCategoriesProvider`
   - `radioProgramsProvider(categoryId)`
   - `radioPlayerProvider` — 全域單例，管理 AudioPlayerService

4. **RadioScreen (Tab 3)**
   - LIVE 直播卡片 (頂部)
   - 分類橫向滑動卡片
   - 最近收聽 (本地 SQLite)

5. **RadioCategoryScreen**
   - 節目列表 (分頁)

6. **RadioPlayerScreen** (全螢幕)
   - 封面 + 標題 + 描述
   - 進度條 (Slider, 可拖曳)
   - 播放控制列 (上一集 / -15s / 播放暫停 / +15s / 下一集)
   - 倍速選擇 (1x / 1.25x / 1.5x / 2x)

7. **MiniPlayer** (全域浮動)
   - 顯示在 BottomNavBar 上方
   - 封面縮圖 + 標題 + 進度條 + 播放暫停 + 關閉

8. **PlaybackHistory** (本地儲存)
   - drift table: programId, title, coverUrl, lastPosition, lastPlayedAt
   - 續播: 重新打開同一集自動 seek 到上次位置

### 規格限制

- **廣播 API 尚未就緒** — 必須建立 `MockRadioRepository` 回傳假資料 (含假 MP3 URL)
  - 提供至少 3 個分類、每個分類 5 個節目的假資料
  - 可使用公開的 sample MP3 檔案作為測試音源
- `AudioPlayerService` 必須是全域單例 (Riverpod `Provider`，不是 `autoDispose`)
- **TTS 與廣播互斥** — 此階段先確保廣播播放正常，互斥邏輯在 Phase 6 加入
- LIVE 直播模式: 若無串流 URL，卡片顯示「直播準備中」disabled 狀態
- 播放結束自動跳下一集；最後一集結束後停止
- 背景播放必須在 iOS 和 Android 都能運作
- MiniPlayer 使用 `Riverpod` 監聽 `radioPlayerProvider` 的狀態，播放中才顯示

### 完成定義

```bash
flutter analyze                    # 0 issues
flutter test                       # 全部通過
```

**必要測試清單**:

| 測試 | 驗證內容 |
|------|---------|
| `radio_repository_test.dart` | getCategories 返回分類列表 |
| `radio_repository_test.dart` | getProgramsByCategory 分頁正確 |
| `radio_repository_test.dart` | getProgramDetail 含 mp3_url |
| `audio_player_service_test.dart` | play → status = playing |
| `audio_player_service_test.dart` | pause → status = paused |
| `audio_player_service_test.dart` | seek → position 更新 |
| `audio_player_service_test.dart` | setSpeed(1.5) → speed = 1.5 |
| `audio_player_service_test.dart` | skipNext → currentIndex +1 |
| `audio_player_service_test.dart` | skipPrevious → currentIndex -1 |
| `audio_player_service_test.dart` | 到達最後一集 skipNext → 不動作 |
| `audio_player_service_test.dart` | seekForward(15s) / seekBackward(15s) |
| `radio_player_provider_test.dart` | 播放後 state 更新 |
| `playback_history_test.dart` | 儲存/讀取播放位置 |
| `playback_history_test.dart` | 超過 50 筆自動清理最舊的 |
| `mini_player_test.dart` (Widget) | 未播放時隱藏 |
| `mini_player_test.dart` (Widget) | 播放中顯示標題 + 進度條 |
| `radio_player_screen_test.dart` (Widget) | 播放控制按鈕都可見 |
| `radio_player_screen_test.dart` (Widget) | 倍速選擇 UI 正確 |
| `duration_display_test.dart` | 進度條顯示 "已播放/總長" 格式 |

**測試數量下限**: ≥ 20 個 test cases

**人工驗收**:
- [ ] 廣播 Tab 顯示分類列表
- [ ] 點擊分類 → 顯示節目列表
- [ ] 點擊節目 → 全螢幕播放器，音訊正常播放
- [ ] 進度條可拖曳 (seek)
- [ ] 快轉/倒轉 15 秒正常
- [ ] 倍速切換聽感正確
- [ ] 上一集/下一集切換正常
- [ ] 離開播放器 → MiniPlayer 在底部顯示
- [ ] MiniPlayer 點擊播放/暫停正常
- [ ] MiniPlayer 點擊展開全螢幕播放器
- [ ] App 退到背景 → 音訊持續播放
- [ ] 鎖屏/通知列可控制播放
- [ ] 重新打開同一集 → 從上次位置續播

---

## Phase 5: 投票模組 + 收藏 + 個人中心

### 輸入前提

- Phase 4 完成，新聞 + 廣播 可運作

### 執行範圍

1. **投票 (Vote)**
   - `VoteRepository` — getPolls, getPollDetail, submitVote
   - `VoteListScreen` — 進行中/已結束分組
   - `VoteDetailScreen` — 選項選擇、投票確認 Dialog、結果長條圖動畫
   - `ResultChart` — fl_chart 水平長條圖

2. **收藏 (Bookmark)**
   - `BookmarkRepository` — CRUD + 本地 SQLite 快取
   - `BookmarkListScreen` — 收藏列表、左滑刪除
   - `NewsDetailScreen` 更新 — 收藏按鈕接上後端
   - 離線收藏支援

3. **個人中心 (More)**
   - `MoreScreen` — 會員資訊 + 功能列表 + 設定列表
   - `PushSettingsScreen` — FCM Topic 開關 (不需要 Firebase 初始化，UI + SharedPreferences 先做)
   - `GeneralSettingsScreen` — 字級調整 + 暗色模式
   - `ProfileScreen` — 顯示會員資料
   - `AboutScreen` — 靜態頁面
   - 登出功能

4. **贊助外跳**
   - `url_launcher` 開啟 `donaten.hpcf.tw`

### 規格限制

- **投票後端尚未建立** — 使用 `MockVoteRepository`
  - 提供至少 3 個進行中投票 + 2 個已結束投票的假資料
  - 投票送出後修改本地狀態模擬成功
- **收藏後端尚未建立** — 使用本地 SQLite (`drift`) 作為主要儲存
  - 收藏/取消收藏操作即時反映在 UI
  - 收藏時快取文章標題、摘要、縮圖 URL
- 投票結果圖表動畫: 從 0% 展開至實際百分比，duration 300ms，ease-out
- 使用者投過的選項以橘色顯示 + ✓ 標記
- 投票未送出前 **不** 顯示票數和百分比
- 字級調整使用 `MediaQuery.textScaler` 包裝，即時生效不需重啟
- 暗色模式: 背景 `#1A1A1A`、卡片 `#2C2C2C`、主色不變

### 完成定義

```bash
flutter analyze                    # 0 issues
flutter test                       # 全部通過
```

**必要測試清單**:

| 測試 | 驗證內容 |
|------|---------|
| `vote_repository_test.dart` | getPolls(status=active) 篩選正確 |
| `vote_repository_test.dart` | submitVote 成功回傳更新後的 poll |
| `vote_repository_test.dart` | submitVote 已投過 → ConflictException |
| `vote_detail_provider_test.dart` | 未投票 → 選項可選擇 |
| `vote_detail_provider_test.dart` | 投票成功 → hasVoted=true, 顯示結果 |
| `vote_detail_screen_test.dart` (Widget) | 未投票 → 顯示 RadioButton + 投票按鈕 |
| `vote_detail_screen_test.dart` (Widget) | 已投票 → 顯示長條圖 |
| `vote_detail_screen_test.dart` (Widget) | 訪客點擊投票 → 彈出 LoginPromptSheet |
| `result_chart_test.dart` (Widget) | 渲染正確數量的長條 |
| `bookmark_repository_test.dart` | addBookmark → 存入 SQLite |
| `bookmark_repository_test.dart` | removeBookmark → 從 SQLite 移除 |
| `bookmark_repository_test.dart` | getBookmarks → 按時間倒序 |
| `bookmark_list_screen_test.dart` (Widget) | 無收藏 → 空狀態插圖 |
| `bookmark_list_screen_test.dart` (Widget) | 有收藏 → 顯示列表 |
| `more_screen_test.dart` (Widget) | 未登入 → 顯示登入按鈕 |
| `more_screen_test.dart` (Widget) | 已登入 → 顯示頭像 + 暱稱 |
| `general_settings_test.dart` (Widget) | 字級切換即時生效 |
| `push_settings_test.dart` (Widget) | 開關切換儲存至 SharedPreferences |

**測試數量下限**: ≥ 20 個 test cases

**人工驗收**:
- [ ] 投票 Tab 顯示進行中/已結束投票
- [ ] 點擊投票 → 選擇選項 → 確認 → 動畫顯示結果
- [ ] 訪客點擊投票 → 彈出登入提示
- [ ] 新聞詳情 ★ 按鈕可 toggle，收藏列表同步更新
- [ ] 收藏列表左滑刪除
- [ ] More 頁面所有項目可導航
- [ ] 字級調整即時生效 (新聞列表、詳情頁文字大小變化)
- [ ] 暗色模式切換，所有頁面色彩正確
- [ ] 贊助連結可外跳瀏覽器

---

## Phase 6: TTS + 推播 + 跨模組整合

### 輸入前提

- Phase 5 完成，所有模組獨立功能就緒

### 執行範圍

1. **AI 語音播報 (TTS)**
   - 新聞詳情頁 TTS FAB 按鈕
   - 播放 WP meta 中的 MP3 URL (或 mock URL)
   - 迷你進度條 (FAB 上)
   - **TTS ↔ 廣播互斥邏輯** — 開始一個自動暫停另一個

2. **Firebase 推播初始化**
   - `firebase_core` + `firebase_messaging` 初始化
   - FCM 權限請求 (iOS)
   - FCM Token 取得
   - 推播點擊導航 (news/vote/radio deep link)
   - PushSettingsScreen 接上真實 FCM Topic 訂閱

3. **離線模式整合**
   - `connectivity_plus` 監聽網路狀態
   - `OfflineBanner` — 頂部黃色提示條
   - 無網路時顯示快取的新聞列表
   - 無網路時收藏列表仍可瀏覽

4. **Deep Link**
   - `hakkanews://news/{id}` → NewsDetailScreen
   - `hakkanews://vote/{id}` → VoteDetailScreen
   - `hakkanews://radio/{programId}` → RadioPlayerScreen

5. **App 生命週期管理**
   - 啟動流程: Firebase init → token 驗證 → FCM 註冊 → 路由
   - 進入背景: 儲存廣播播放位置
   - 回到前景: 靜默刷新首頁

### 規格限制

- **Firebase 需要真實設定檔** — 若無 `google-services.json` / `GoogleService-Info.plist`，使用 Feature Flag 跳過 Firebase 初始化
  ```dart
  const kEnableFirebase = bool.fromEnvironment('ENABLE_FIREBASE', defaultValue: false);
  ```
- TTS 使用與 `AudioPlayerService` 不同的 `just_audio` instance (獨立播放器)
- TTS 播放不支援背景播放 (離開詳情頁即停止)
- TTS 無倍速控制
- Deep Link 需在 `AndroidManifest.xml` 和 `Info.plist` 中設定 intent filter / URL scheme

### 完成定義

```bash
flutter analyze                    # 0 issues
flutter test                       # 全部通過
```

**必要測試清單**:

| 測試 | 驗證內容 |
|------|---------|
| `tts_service_test.dart` | play(url) → status = playing |
| `tts_service_test.dart` | pause → status = paused |
| `tts_service_test.dart` | ttsUrl 為 null → 不播放，回傳 error |
| `audio_conflict_test.dart` | 廣播播放中 → 開始 TTS → 廣播暫停 |
| `audio_conflict_test.dart` | TTS 播放中 → 開始廣播 → TTS 停止 |
| `tts_fab_test.dart` (Widget) | idle → 麥克風 icon |
| `tts_fab_test.dart` (Widget) | playing → 暫停 icon |
| `tts_fab_test.dart` (Widget) | 無 ttsUrl → 點擊顯示 Snackbar |
| `offline_banner_test.dart` (Widget) | 離線時顯示 |
| `offline_banner_test.dart` (Widget) | 上線後隱藏 |
| `deep_link_test.dart` | news deep link → 導航至 NewsDetailScreen |
| `deep_link_test.dart` | vote deep link → 導航至 VoteDetailScreen |
| `push_navigation_test.dart` | FCM payload type=breaking_news → 導航正確 |
| `app_lifecycle_test.dart` | 進入背景 → 儲存播放位置 |

**測試數量下限**: ≥ 15 個 test cases

**人工驗收**:
- [ ] 新聞詳情 TTS FAB 可播放/暫停 AI 語音
- [ ] TTS 播放時開始廣播 → TTS 自動停止
- [ ] 廣播播放時開始 TTS → 廣播自動暫停
- [ ] 離開新聞詳情頁 → TTS 自動停止
- [ ] 斷網時顯示離線提示條
- [ ] 斷網時可瀏覽已快取的新聞
- [ ] (若有 Firebase 設定) 推播通知可接收
- [ ] (若有 Firebase 設定) 點擊推播可導航至對應頁面

---

## Phase 7: 打磨 + 整合測試 + 送審準備

### 輸入前提

- Phase 6 完成，所有功能已整合

### 執行範圍

1. **效能優化**
   - 圖片快取大小限制 (500MB disk / 100MB memory)
   - 列表 lazy rendering 確認
   - 啟動效能: Splash → 首頁可互動 < 2秒

2. **無障礙檢查**
   - 所有互動元素 semanticLabel
   - 最小觸控區域 48×48dp
   - 色彩對比度 WCAG AA

3. **UI 打磨**
   - 轉場動畫 (頁面切換、Tab 切換)
   - 暗色模式全頁面檢查
   - Edge case UI (超長標題、無圖片、空列表)

4. **Integration Test**
   - 訪客瀏覽新聞流程
   - 收藏文章流程
   - 投票流程
   - 廣播播放流程

5. **App 送審資料**
   - App Icon (需設計稿)
   - Splash Screen (需設計稿)
   - App Store 截圖 (5 張)
   - 隱私政策 URL
   - 功能描述文案

### 規格限制

- 此階段**不新增功能**，僅修復和打磨
- Integration test 使用 mock API (不依賴外部服務)
- 效能測試使用 `flutter run --profile` 模式

### 完成定義

```bash
flutter analyze                    # 0 issues
flutter test                       # 全部通過 (含所有 Phase 累積的測試)
flutter test integration_test/     # Integration test 全部通過
flutter build apk --release        # Release APK 編譯成功
flutter build ios --release        # Release IPA 編譯成功 (需要 signing)
```

**Integration Test 清單**:

| 測試 | 驗證流程 |
|------|---------|
| `guest_browse_test.dart` | 啟動 → 訪客進入 → 瀏覽新聞列表 → 點擊文章 → 閱讀 → 返回 |
| `bookmark_flow_test.dart` | 登入 → 瀏覽文章 → 收藏 → 至收藏列表確認 → 取消收藏 |
| `vote_flow_test.dart` | 登入 → 進入投票 → 選擇選項 → 確認 → 查看結果 |
| `radio_flow_test.dart` | 進入廣播 → 選分類 → 播放節目 → 暫停 → 返回確認 MiniPlayer |
| `auth_flow_test.dart` | 訪客 → 嘗試收藏 → 登入提示 → 登入 → 收藏成功 |

**累積測試數量**: ≥ 100 個 test cases (所有 Phase 合計)

**人工驗收**:
- [ ] 完整走過所有功能一遍 (golden path)
- [ ] 暗色模式所有頁面視覺正確
- [ ] 字級最大/最小時 UI 不破版
- [ ] 快速切換 Tab 不 crash
- [ ] 長時間背景播放不中斷 (30分鐘以上)

---

## 執行總覽

```
Phase 0  ──→  Phase 1  ──→  Phase 2  ──→  Phase 3  ──→  Phase 4  ──→  Phase 5  ──→  Phase 6  ──→  Phase 7
初始化       Core層       認證模組       新聞模組       廣播模組       投票/收藏      TTS/推播      打磨/送審
                                                                     /個人中心      /整合

累積測試:   0            ≥20           ≥35           ≥55           ≥75           ≥95           ≥110         ≥115+5 int
```

### 每個 Phase 的 Loop 指令範本

```
/loop

Phase N 執行中。

規格文件:
- docs/客新聞App_技術規格書_v1.md
- docs/模組細化規格書_v1.md
- docs/Loop執行計畫書_v1.md

請執行 Phase {N} 的範圍，遵守全域規格限制。

完成後執行驗收:
1. flutter analyze (0 issues)
2. flutter test (全部通過)
3. 確認測試數量 ≥ {下限}
4. 列出人工驗收清單供我確認

完成所有項目後，commit 並報告。
```

### Mock 切換策略

由於多個外部依賴尚未就緒，所有 Repository 使用介面 + 實作分離：

```dart
// 介面
abstract class NewsRepository {
  Future<PaginatedResult<NewsArticle>> getNewsList(...);
}

// 真實實作
class WpNewsRepository implements NewsRepository { ... }

// Mock 實作
class MockNewsRepository implements NewsRepository { ... }

// Provider 中切換
final newsRepositoryProvider = Provider<NewsRepository>((ref) {
  const useMock = bool.fromEnvironment('USE_MOCK', defaultValue: false);
  if (useMock) return MockNewsRepository();
  return WpNewsRepository(ref.read(wpApiClientProvider));
});
```

```bash
# 使用 Mock 資料執行
flutter run --dart-define=USE_MOCK=true

# 使用真實 API 執行
flutter run
```
