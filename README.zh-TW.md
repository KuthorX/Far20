<p align="center">
  <img src="docs/icon.png" width="96" height="96" alt="Far20 應用程式圖示" />
</p>

<h1 align="center">Far20</h1>

<p align="center">
  極簡、以象形符號為主的 macOS <strong>20-20-20</strong> 護眼應用程式。<br/>
  每看螢幕 20 分鐘，抬頭遠眺 20 英尺（約 6 公尺）外至少 20 秒。
</p>

<p align="center">
  <a href="README.md">English</a> ·
  <a href="README.zh-CN.md">简体中文</a> ·
  <strong>繁體中文</strong> ·
  <a href="README.ja.md">日本語</a>
</p>

---

## 設計理念

- **只專注一件事**：純粹落實 20-20-20 護眼循環，沒有冗餘設定頁、帳號系統、數據儀表板或多餘文字。
- **象形優先，極致減字**：以 20 刻度精密錶盤、客製光學象形符號與等寬數字傳達所有狀態與操作。
- **狀態列 + 獨立視窗雙型態**：常駐頂部**選單列（狀態列）**，也能以**獨立 App 視窗**開啟；關閉視窗不會結束程式，會繼續在狀態列安靜倒數。
- **柔和全螢幕毛玻璃遠眺覆層**：時間到時於所有外接與內建螢幕同步淡入低眩光暗墨綠毛玻璃覆層，以緩慢呼吸光環引導遠眺 20 秒，支援 `+5` 延後（`Space`）與跳過（`Esc`）。
- **自動感知離開與鎖定**：螢幕鎖定、休眠或無鍵盤滑鼠操作超過 3 分鐘自動暫停，回來後自動重新開始 20 分鐘週期（無需輔助使用權限）；手動暫停則永遠受到尊重，不會被解鎖覆蓋。
- **原生輕量**：純 SwiftUI + AppKit + `AVAudioEngine`（即時合成柔和頌缽提示音，零第三方相依套件，Release 執行檔僅 ~600 KB）。

## 介面預覽

| 獨立視窗 | 全螢幕毛玻璃遠眺覆層 |
| :---: | :---: |
| <img src="docs/standalone.png" width="240" alt="Far20 獨立視窗" /> | <img src="docs/rest-overlay.png" width="460" alt="Far20 全螢幕遠眺覆層" /> |

## 象形符號操作說明

| 符號 | 功能 | 快捷鍵 |
| :---: | --- | --- |
| `❚❚` / `▶` | 暫停 / 繼續 20 分鐘倒數 | — |
| `↺` | 重設倒數為 `20:00` | — |
| `⛰` | 立即進入 20 秒遠眺休息 | — |
| `🔊` / `🔇` | 開啟 / 關閉休息結束輕提示音 | — |
| `+5` | 延後 5 分鐘再提醒（遠眺覆層） | `Space` |
| `✕` | 跳過本次休息並重設 `20:00`（遠眺覆層） | `Esc` |
| `⌘W` | 關閉獨立視窗（狀態列繼續運作） | `⌘W` |
| `⌘Q` | 結束 Far20 | `⌘Q` |

---

## 眼部保健科普（成年人 vs 未成年人）

### 為什麼久盯螢幕會累？（共同機制）

- **眨眼次數大幅減少**：專注看螢幕時眨眼頻率常從每分鐘 15–20 次降到 5–7 次（且常為不完整眨眼），淚膜蒸發加快，引起乾澀與異物感。
- **睫狀肌持續緊繃**：長時間近距離對焦使調節肌肉無法放鬆，造成眼眶痠脹與抬頭看遠時的短暫模糊。

### 成年人（日常辦公與用眼舒緩）

- **實踐 20-20-20 法則（Far20 核心功能）**：每看螢幕 **20 分鐘**，抬頭遠眺 **20 英尺（約 6 公尺）** 外至少 **20 秒**，直接放鬆睫狀肌。
- **有意識完整眨眼 + 無防腐劑人工淚液**：感到乾澀時先慢節奏完整眨眼數次；必要時選用不含防腐劑的單支裝人工淚液（如玻尿酸鈉配方），避免頻繁使用含血管收縮劑的「去紅血絲」眼藥水。
- **螢幕與環境調整**：螢幕頂端略低於視線水平（微微俯視可減少眼球暴露面積與淚液蒸發）；亮度與環境光協調，避免關燈看亮螢幕與冷氣／電扇直吹臉部。
- **溫熱敷與閉眼休息取代揉眼**：以 40–45°C 乾淨溫熱毛巾敷眼 5–10 分鐘促進瞼板腺油脂分泌，或洗手後輕按太陽穴與眉骨周緣，**切勿直接用力按壓眼球**。

### 未成年人（視力發育期與近視防控）

- **每日累計 ≥ 2 小時戶外自然光活動**：戶外高照度自然光可促進視網膜多巴胺分泌，是目前實證最明確、延緩近視發生與加深的核心日常習慣（陰天戶外同樣有效）。
- **控制近距離用眼距離與單次時長**：搭配 20-20-20 法則，維持閱讀距離 ≥ 33 cm、使用螢幕保持更遠距離；避免躺看、在昏暗環境或行進車廂中看螢幕；非學習用途螢幕建議每次控制在 15–20 分鐘內。
- **充足睡眠與定期眼科追蹤**：維持充足睡眠，建議每 3–6 個月定期至眼科檢查視力與屈光／眼軸變化；確診近視或散光應遵醫囑科學矯正，切勿輕信偏方或用力按壓眼球。

> *提醒：以上僅供日常保健參考，無法取代專業醫療診斷。若出現持續眼痛、視力驟降、閃光感或明顯充血，請盡速就醫。*

---

## 系統需求

- macOS 14.0（Sonoma）或以上版本
- 從原始碼建置需 Swift 6.0+ / Xcode Command Line Tools

## 建置與安裝

```bash
# 執行單元測試
swift test

# 建置並簽署應用程式至 build/Far20.app
./scripts/build_app.sh

# 建置並直接安裝至 /Applications/Far20.app
./scripts/build_app.sh --install

# 啟動應用程式
open /Applications/Far20.app
```

## 專案結構

```text
Far20/
├── Package.swift
├── Resources/
│   └── Info.plist
├── Sources/
│   ├── Far20Core/                  # 可測試的純 Swift 計時核心與合成音效
│   │   ├── TimerState.swift        # 狀態、設定、格式化與進度計算
│   │   ├── TimerEngine.swift       # 防漂移截止時間狀態機
│   │   └── ChimePlayer.swift       # AVAudioEngine 即時合成輕提示音
│   └── Far20App/                   # 原生 AppKit + SwiftUI macOS 用戶端
│       ├── Far20App.swift          # 程式進入點、雙型態生命週期與心跳
│       ├── IdleMonitor.swift       # 鎖定 / 休眠 / HID 閒置監聽
│       ├── StatusBarController.swift
│       ├── StatusBarIconRenderer.swift
│       ├── RestOverlayController.swift
│       └── Views/
│           ├── ThemeAndPictograms.swift
│           ├── PrecisionDialView.swift
│           ├── PictogramControlBar.swift
│           ├── PopoverView.swift
│           ├── StandaloneWindowView.swift
│           └── RestOverlayView.swift
├── Tests/
│   └── Far20CoreTests/
│       └── TimerEngineTests.swift  # 確定性狀態機與邊界格式化測試
└── scripts/
    ├── generate_icon.swift         # 程式化產生向量 AppIcon.icns
    └── build_app.sh                # Release 編譯、封裝、簽署與安裝腳本
```

## 授權條款

[The Unlicense](LICENSE) — 釋出至公眾領域，無任何使用限制。
