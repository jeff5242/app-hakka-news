# 客新聞 App — 技術開發規格書

> **版本**: v1.0 | **日期**: 2026-04-20  
> **開發方**: 牛奶創意股份有限公司 (MilkIdea Corporation)  
> **提交給**: 財團法人客家公共傳播基金會 (HPCF)  
> **來源文件**: 客新聞App_規格確認與設計提案_v3.1 (2026-04-16)

---

## 目錄

1. [專案概述](#1-專案概述)
2. [待確認事項清單](#2-待確認事項清單)
3. [技術架構](#3-技術架構)
4. [設計規範 (Design Token)](#4-設計規範-design-token)
5. [頁面與功能規格](#5-頁面與功能規格)
6. [API 規格](#6-api-規格)
7. [資料模型](#7-資料模型)
8. [推播通知](#8-推播通知)
9. [專案時程](#9-專案時程)
10. [附件清單](#10-附件清單)

---

## 1. 專案概述

### 1.1 產品定位

「客新聞」App 是一款以客家文化為核心的新聞行動應用程式，整合文字新聞、AI 客語語音播報、議題投票、講客廣播電台等功能，服務對象涵蓋客家族群及關心客家文化的一般大眾。

### 1.2 技術選型

| 項目 | 技術 |
|------|------|
| 前端框架 | Flutter (iOS + Android 跨平台) |
| 新聞資料來源 | WordPress REST API (`hakkanews.tw`) |
| 廣播節目來源 | 講客廣播 API (`api.hakkaradio.org.tw`) |
| 登入方式 | LINE Login + Google Sign-In (SSO，不做簡訊認證) |
| 推播服務 | Firebase Cloud Messaging (FCM) |
| 編輯後台 | Vue 3 + Element Plus (後期處理) |
| 捐款功能 | 外跳 `donaten.hpcf.tw` (暫不內建金流) |

### 1.3 支援平台

- iOS 15.0+
- Android 8.0+ (API Level 26)

---

## 2. 待確認事項清單

### 2.1 高優先 — 影響開工

| # | 確認事項 | 說明 | 狀態 |
|---|---------|------|------|
| 1 | LINE Developer Console 帳號權限 | 需建立 Login Channel，審核約 1-2 週 | 待提供 |
| 2 | Google Cloud Console 專案權限 | 需要建立 OAuth Client ID | 待提供 |
| 3 | WordPress REST API 存取權限 | 確認 `hakkanews.tw` 的 WP REST API 未被限制 | 待確認 |
| 4 | 廣播 API 規格交付時程 | 已擬定 API 規格草案（見第6章） | 待確認 |
| 5 | TTS Plugin 升級意願 | 建議將 TTS MP3 URL 暴露至 WP REST meta | 建議 |

### 2.2 設計確認

| # | 確認事項 | 說明 | 狀態 |
|---|---------|------|------|
| 6 | App Icon / Splash Screen 設計稿 | 請提供或授權我方設計 | 待提供 |
| 7 | 網頁版 CSS / Design Token | 確保 App 與網頁一致 | 待確認 |
| 8 | 投票分類是否對齊新聞分類 | 建議對齊 | 建議對齊 |
| 9 | 人口學欄位哪些必填 | 建議全部選填 | 建議 |
| 10 | 推播文案範本 | 頭條、新投票、新節目三類 | 待提供 |

### 2.3 後期處理

| # | 確認事項 | 說明 | 狀態 |
|---|---------|------|------|
| 11 | 捐款金流方案 | 目前先外跳 `donaten.hpcf.tw` | TBD |
| 12 | 編輯後台 UI 設計 | 建議 Vue 3 + Element Plus | 待討論 |
| 13 | 影音模組詳細需求 | 是否需原生播放器 | 待討論 |
| 14 | 離線下載廣播 | 建議第二階段 | 第二階段 |

---

## 3. 技術架構

```
┌─────────────────────────────────────────────────┐
│                Flutter App (iOS/Android)         │
├─────────┬──────────┬───────────┬────────────────┤
│ 新聞模組 │ 廣播模組  │ 投票模組   │ 會員/設定模組   │
└────┬────┴────┬─────┴─────┬─────┴───────┬────────┘
     │         │           │             │
     ▼         ▼           ▼             ▼
┌─────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐
│ WP REST │ │ 講客廣播   │ │ 投票後端   │ │ LINE/    │
│ API     │ │ API      │ │ (自建)    │ │ Google   │
│hakkanews│ │hakkaradio│ │          │ │ OAuth    │
│  .tw    │ │ .org.tw  │ │          │ │          │
└─────────┘ └──────────┘ └──────────┘ └──────────┘
                                            │
                                       ┌────▼────┐
                                       │ Firebase │
                                       │ FCM     │
                                       └─────────┘
```

### 3.1 WP Proxy 中間層

建議在 Flutter 與 WordPress 之間設置一層輕量 API Proxy，用途：
- 快取熱門文章列表，降低 WP 負載
- 統一回傳格式（將 WP 回傳的 `rendered` HTML 處理為適合 App 顯示的格式）
- 整合 TTS MP3 URL 至新聞資料中
- 未來可擴充搜尋、推薦等功能

---

## 4. 設計規範 (Design Token)

### 4.1 設計風格

**溫潤編輯風 (Warm Editorial)** — 結合客家文化、現代新聞媒體、跨年齡層親和感。

### 4.2 色彩系統

| 用途 | 色碼 | 說明 |
|------|------|------|
| 主色 (客家橘) | `#F26522` | 按鈕、標籤、播放器等重點處 |
| 背景色 (暖灰) | `#F8F7F4` | 讓橘色更溫潤，長輩閱讀舒適 |

### 4.3 排版

| 項目 | 規格 |
|------|------|
| 圓角 | 12-16px，跟 iOS 趨勢一致 |
| 字型 | iOS: SF Pro / Android: Noto Sans CJK |
| 版型策略 | 上便當、下條列 (Bento Grid 吸睛 + 條列式快速瀏覽) |

---

## 5. 頁面與功能規格

### 5.1 登入畫面

| 項目 | 說明 |
|------|------|
| 佈局 | 品牌 Logo 居中 |
| 主要登入 | LINE 綠色按鈕（台灣覆蓋率最高） |
| 備選登入 | Google 白底描邊按鈕 |
| 訪客模式 | 底部「先逛逛，稍後再登入」引導訪客模式 |
| 認證方式 | 僅 SSO（LINE + Google），不做簡訊認證 |

### 5.2 訪客首頁 (Home)

首頁採用「混血式」版型：

**上半部 — Hero 區域**
- 大圖精選新聞 (Bento Grid)
- 講客廣播 LIVE 快捷卡片
- AI 客語標籤

**分類 Tab 導覽**
- 最新、客庄、政治、生活、科技、國際 ...（可水平滑動）

**下半部 — 新聞列表**
- 條列式新聞，每則包含：分類標籤、標題、時間、縮圖
- 支援下拉刷新 (Pull-to-Refresh)
- 支援無限滾動載入 (Infinite Scroll)

**底部 Tab Bar (5 Tab)**

| Tab | 名稱 | 功能 |
|-----|------|------|
| 1 | 新聞 | 首頁新聞列表 |
| 2 | 影音 | 影音內容（待討論） |
| 3 | 廣播 | 講客廣播電台 |
| 4 | 投票 | 議題投票 |
| 5 | More | 會員/設定/收藏 |

### 5.3 新聞詳情頁

| 功能 | 說明 |
|------|------|
| 文章顯示 | 分類標籤、標題、發布時間、來源、內文 (HTML rendered) |
| AI 語音播報 | 點擊按鈕切換播放狀態，顯示進度條與音訊波形 |
| 收藏 | 星號標記，支援離線查看 |
| 分享 | 系統分享 sheet (URL + 標題) |
| TTS 來源 | WordPress meta 中的 MP3 URL（需 #5 確認） |

### 5.4 議題投票頁

| 功能 | 說明 |
|------|------|
| 投票列表 | 顯示當前進行中的投票議題 |
| 投票互動 | 選擇選項後按「投下我的一票」 |
| 結果展示 | 即時顯示長條圖 + 百分比 |
| 限制 | 每人每題限投一次（以會員 ID 綁定） |

### 5.5 講客廣播播放器

| 功能 | 說明 |
|------|------|
| 全螢幕播放器 | 封面圖片、節目名稱、描述 |
| 播放控制 | 播放/暫停、上一集/下一集 |
| 進度條 | 可拖曳，需 MP3 CDN 支援 Range Request (HTTP 206) |
| 快轉/倒轉 | 15 秒 |
| 倍速播放 | 1x、1.25x、1.5x、2x |
| 背景播放 | 支援鎖屏 & 控制中心操作 |
| LIVE 直播 | 右上角 `● LIVE` 標籤，串接直播串流 |

### 5.6 More 頁面

| 項目 | 功能說明 |
|------|---------|
| 會員資訊 | 未登入顯示登入按鈕，已登入顯示頭像與暱稱 |
| 我的收藏 | 文章可標記 ★，支援離線查看 |
| AI 客語 | 新聞朗讀列表 |
| 贊助我們 | 外跳 `donaten.hpcf.tw` |
| 推播通知設定 | 各類型可個別開關 |
| 一般設定 | 字級 / 暗色模式 |
| 關於 / 服務條款 | 靜態頁面 |

---

## 6. API 規格

### 6.1 新聞 API — WordPress REST API

**Base URL**: `https://hakkanews.tw/wp-json/wp/v2`

#### 6.1.1 取得文章列表

```
GET /wp/v2/posts
```

**常用查詢參數**:

| 參數 | 類型 | 預設值 | 說明 |
|------|------|--------|------|
| `page` | int | 1 | 目前頁碼 |
| `per_page` | int | 10 | 每頁文章數 (max 100) |
| `categories` | string | — | 分類 ID，多個以逗號分隔 |
| `tags` | string | — | 標籤 ID，多個以逗號分隔 |
| `search` | string | — | 全文搜尋關鍵字 |
| `orderby` | string | date | 排序欄位: date, modified, title, relevance |
| `order` | string | desc | 排序方向: asc / desc |
| `after` | ISO8601 | — | 篩選此日期之後發布的文章 |
| `before` | ISO8601 | — | 篩選此日期之前發布的文章 |
| `sticky` | bool | — | 僅回傳置頂文章 |
| `status` | string | publish | 文章狀態 |
| `_embed` | — | — | 嵌入關聯資源（作者、分類、精選圖片） |

**Response 重要欄位**:

| 欄位 | 類型 | 說明 |
|------|------|------|
| `id` | int | 文章 ID |
| `title.rendered` | string | 標題 (HTML) |
| `content.rendered` | string | 內文 (HTML) |
| `excerpt.rendered` | string | 摘要 (HTML) |
| `date` | string | 發布時間 (site timezone) |
| `modified` | string | 最後修改時間 |
| `author` | int | 作者 ID |
| `featured_media` | int | 精選圖片 ID |
| `categories` | array[int] | 分類 ID 陣列 |
| `tags` | array[int] | 標籤 ID 陣列 |
| `link` | string | 文章網址 |
| `slug` | string | URL slug |
| `meta` | object | 自訂欄位（含 TTS MP3 URL） |

**分頁資訊** (Response Header):
- `X-WP-Total`: 文章總數
- `X-WP-TotalPages`: 總頁數

#### 6.1.2 取得單一文章

```
GET /wp/v2/posts/{id}
```

#### 6.1.3 取得分類列表

```
GET /wp/v2/categories
```

**常用查詢參數**:

| 參數 | 類型 | 說明 |
|------|------|------|
| `page` | int | 頁碼 |
| `per_page` | int | 每頁數量 |
| `orderby` | string | 排序: id, name, slug, count |
| `hide_empty` | bool | 隱藏無文章的分類 |
| `parent` | int | 父分類 ID |

**Response 欄位**:

| 欄位 | 類型 | 說明 |
|------|------|------|
| `id` | int | 分類 ID |
| `name` | string | 分類名稱 |
| `slug` | string | URL slug |
| `description` | string | 分類描述 |
| `parent` | int | 父分類 ID |
| `count` | int | 文章數量 |

#### 6.1.4 取得標籤

```
GET /wp/v2/tags
```

#### 6.1.5 取得媒體 (精選圖片)

```
GET /wp/v2/media/{id}
```

> **提示**: 使用 `_embed` 參數可在文章列表中直接取得嵌入的圖片 URL，避免額外 API 呼叫。

---

### 6.2 講客廣播 API

**Base URL**: `https://api.hakkaradio.org.tw`

> 以下為建議的 API 規格草案，待貴方工程師參考實作，輸出格式為 JSON。

#### API 1: 取得分類列表

```
GET /api/radio/categories
```

回傳所有廣播節目分類，含分類 ID、名稱、封面圖片。

**Response 範例**:
```json
{
  "categories": [
    { "id": 1, "name": "只想聽音樂", "cover": "https://..." },
    { "id": 2, "name": "客家文化", "cover": "https://..." },
    { "id": 3, "name": "生活資訊", "cover": "https://..." }
  ]
}
```

#### API 2: 取得某分類的節目列表 (分頁)

```
GET /api/radio/categories/{categoryId}/programs?page=1&page_size=20
```

**請求參數**:

| 參數 | 類型 | 必填 | 說明 |
|------|------|------|------|
| `categoryId` | int | 是 | 分類 ID |
| `page` | int | 否 | 頁碼，預設 1 |
| `page_size` | int | 否 | 每頁筆數，預設 20 |

**Response 欄位**:

| 欄位 | 類型 | 說明 |
|------|------|------|
| `id` | int | 節目 ID |
| `title` | string | 節目標題 |
| `duration_sec` | int | 音檔長度 (秒) |
| `cover` | string (URL) | 封面圖片 |
| `description` | string | 節目簡介 |
| `published_at` | ISO8601 | 發布日期 |
| `mp3_url` | string (URL) | MP3 檔案網址 (重要) |

#### API 3: 取得單一節目詳情

```
GET /api/radio/programs/{programId}
```

回傳單一節目的完整資訊，含 `mp3_url` 與 `related_programs` 陣列。

#### 技術需求

- MP3 CDN 需支援 **Range Request (HTTP 206)**，讓 App 可拖曳進度條
- MP3 是否有**防盜鏈機制**？若有，需提供簽 token URL 方式
- 是否需要**回報收聽統計**？建議 `POST /api/radio/programs/{id}/play`
- Response Header 建議含 `Content-Type: application/json` 與 CORS

#### 現有 API 參考

根據 `api.hakkaradio.org.tw/apidoc/` 文件，目前已有以下 endpoint 可參考：
- `GET /api/program/audiolistbytagid` — 依 tag ID 取得節目音檔列表

> **注意**: 實際 Podcast 節目的 ID 和分類將由貴方提供。

---

### 6.3 投票 API (自建後端)

需自建後端服務處理投票邏輯，建議規格：

#### 取得投票列表

```
GET /api/polls?status=active&page=1&per_page=20
```

#### 取得單一投票

```
GET /api/polls/{pollId}
```

**Response 範例**:
```json
{
  "id": 1,
  "title": "你覺得「壯壯卡」政策實用嗎？",
  "category": "生活議題",
  "options": [
    { "id": 1, "text": "非常實用，建議孩子使用", "votes": 1247 },
    { "id": 2, "text": "還好，拿著護照方不方便", "votes": 890 },
    { "id": 3, "text": "不太需要", "votes": 234 },
    { "id": 4, "text": "沒有意見", "votes": 156 }
  ],
  "total_votes": 2527,
  "voted_by_user": null,
  "expires_at": "2026-05-01T23:59:59+08:00",
  "created_at": "2026-04-15T10:00:00+08:00"
}
```

#### 投票

```
POST /api/polls/{pollId}/vote
Content-Type: application/json

{ "option_id": 1 }
```

**限制**: 每人每題限投一次，以會員 token 綁定。

---

### 6.4 會員 API

#### LINE Login 流程

```
1. App 開啟 LINE Login 頁面
2. 使用者授權後取得 authorization code
3. App 將 code 傳送至後端
4. 後端用 code 換取 LINE access_token + profile
5. 後端建立/更新會員，回傳 App JWT
```

#### Google Sign-In 流程

```
1. App 呼叫 Google Sign-In SDK
2. 取得 id_token
3. App 將 id_token 傳送至後端驗證
4. 後端建立/更新會員，回傳 App JWT
```

---

## 7. 資料模型

### 7.1 會員 (User)

| 欄位 | 類型 | 說明 |
|------|------|------|
| id | UUID | 主鍵 |
| provider | enum | `line` / `google` |
| provider_id | string | 第三方平台使用者 ID |
| nickname | string | 暱稱 |
| avatar_url | string | 頭像 |
| email | string? | 電子郵件 (選填) |
| demographics | JSON | 人口學資料 (全部選填) |
| created_at | datetime | 建立時間 |
| updated_at | datetime | 更新時間 |

### 7.2 收藏 (Bookmark)

| 欄位 | 類型 | 說明 |
|------|------|------|
| id | UUID | 主鍵 |
| user_id | UUID | 會員 ID |
| post_id | int | WP 文章 ID |
| post_title | string | 文章標題 (快取) |
| post_excerpt | string | 文章摘要 (快取) |
| post_thumbnail | string | 縮圖 URL (快取) |
| created_at | datetime | 收藏時間 |

### 7.3 投票紀錄 (VoteRecord)

| 欄位 | 類型 | 說明 |
|------|------|------|
| id | UUID | 主鍵 |
| user_id | UUID | 會員 ID |
| poll_id | int | 投票 ID |
| option_id | int | 選項 ID |
| created_at | datetime | 投票時間 |

### 7.4 推播偏好 (PushPreference)

| 欄位 | 類型 | 說明 |
|------|------|------|
| user_id | UUID | 會員 ID |
| breaking_news | bool | 頭條新聞 |
| new_poll | bool | 新投票 |
| new_program | bool | 新節目 |

---

## 8. 推播通知

### 8.1 推播類型

| 類型 | 觸發條件 | 文案範例 |
|------|---------|---------|
| 頭條新聞 | 編輯標記為頭條 | 「[客庄] 浪漫台三線藝術季開跑！」 |
| 新投票 | 新議題上架 | 「新議題：你覺得壯壯卡政策實用嗎？」 |
| 新節目 | 新廣播節目上架 | 「講客新節目：客家老歌精選 第24集」 |

### 8.2 技術實作

- 使用 Firebase Cloud Messaging (FCM)
- 使用者可在 More > 推播通知設定中個別開關各類型
- 以 FCM Topic 實作分類訂閱

---

## 9. 專案時程

| 週次 | 工作項目 | 天數 |
|------|---------|------|
| W1 | 資料庫設計、Auth API、WP Proxy | 5 |
| W2 | Flutter 專案架構、主題、路由、Auth 整合 | 5 |
| W3 | 新聞列表/詳情 + AI 語音播放 | 5 |
| W4 | 廣播串接 + 背景播放測試 | 5 |
| W5 | 投票前後端 + 圖表 | 5 |
| W6 | 收藏、推播、設定頁、捐款外跳 | 5 |
| W7 | 編輯後台 (投票題目管理) | 5 |
| W8 | 整合測試、效能調校 | 5 |
| W9 | App Store / Google Play 送審 + 修正 | 5 |

**合計約 9 週 (2.5 個月)**。捐款功能不含在內，待貴方提供規格後再估。

---

## 10. 附件清單

| 檔案名稱 | 內容說明 |
|---------|---------|
| 客新聞 App_新功能技術規格書_v3.1.md | 完整技術規格書 (Markdown) |
| hakkanews_login.jsx | 登入畫面互動 Mockup |
| hakkanews_home.jsx | 訪客首頁互動 Mockup |
| hakkanews_mockups.jsx | 功能頁面 Mockup (新聞/投票/播放器) |

---

## 附錄 A: WordPress REST API 快速參考

```bash
# 取得最新 10 篇文章（含嵌入資源）
GET https://hakkanews.tw/wp-json/wp/v2/posts?_embed

# 取得特定分類文章（分類 ID=5）
GET https://hakkanews.tw/wp-json/wp/v2/posts?categories=5&per_page=20

# 搜尋文章
GET https://hakkanews.tw/wp-json/wp/v2/posts?search=客家美食

# 取得所有分類
GET https://hakkanews.tw/wp-json/wp/v2/categories?hide_empty=true

# 取得置頂文章（用於 Hero 區域）
GET https://hakkanews.tw/wp-json/wp/v2/posts?sticky=true

# 取得單一文章
GET https://hakkanews.tw/wp-json/wp/v2/posts/123?_embed
```

## 附錄 B: 講客廣播 API 現有文件參考

現有 API 文件位於: `https://api.hakkaradio.org.tw/apidoc/`

已知 endpoint:
- `GET /api/program/audiolistbytagid` — 依 tag ID 取得節目音檔列表

待貴方確認提供:
- Podcast 節目的 ID 清單
- 節目分類對應表
- 是否有額外 API endpoint 可用
