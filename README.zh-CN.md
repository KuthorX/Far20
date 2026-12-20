<p align="center">
  <img src="docs/icon.png" width="96" height="96" alt="Far20 应用图标" />
</p>

<h1 align="center">Far20</h1>

<p align="center">
  极简、以象形符号为主的 macOS <strong>20-20-20</strong> 护眼应用。<br/>
  每看屏幕 20 分钟，抬头远眺 20 英尺（约 6 米）外至少 20 秒。
</p>

<p align="center">
  <a href="README.md">English</a> ·
  <strong>简体中文</strong> ·
  <a href="README.zh-TW.md">繁體中文</a> ·
  <a href="README.ja.md">日本語</a>
</p>

---

## 设计理念

- **只做一件事**：纯粹服务于 20-20-20 护眼周期，没有冗余设置页、账号体系、统计图表或说教文案。
- **象形优先，极致减字**：用 20 刻度表盘、定制光学象形符号与等宽数字传递全部状态与操作。
- **状态栏 + 独立窗口双形态**：常驻顶部**菜单栏（状态栏）**，也可作为**独立 App 窗口**打开；关闭窗口时不会退出，继续在状态栏静默守护。
- **柔和全屏毛玻璃远眺浮层**：到点时在所有外接/内置显示器上渐入低眩光暗墨绿毛玻璃浮层，配合呼吸节奏环引导远眺 20 秒，支持 `+5` 延后（`Space`）与跳过（`Esc`）。
- **自动感知离开与锁屏**：锁屏、息屏、系统休眠或无键鼠操作超过 3 分钟自动暂停，回来后自动重新开启 20 分钟周期（无需辅助功能权限）；手动暂停状态不会被锁屏解锁覆盖。
- **原生轻量**：纯 SwiftUI + AppKit + `AVAudioEngine`（代码实时合成柔和颂钵提示音，零第三方依赖，Release 二进制仅 ~600 KB）。

## 界面预览

| 独立窗口 | 全屏毛玻璃远眺浮层 |
| :---: | :---: |
| <img src="docs/standalone.png" width="240" alt="Far20 独立窗口" /> | <img src="docs/rest-overlay.png" width="460" alt="Far20 全屏远眺浮层" /> |

## 象形符号操作说明

| 符号 | 功能 | 快捷键 |
| :---: | --- | --- |
| `❚❚` / `▶` | 暂停 / 继续 20 分钟计时 | — |
| `↺` | 重置计时为 `20:00` | — |
| `⛰` | 立即进入 20 秒远眺休息 | — |
| `🔊` / `🔇` | 开启 / 关闭休息结束轻提示音 | — |
| `+5` | 延后 5 分钟再提醒（远眺浮层） | `Space` |
| `✕` | 跳过本次休息并重置 `20:00`（远眺浮层） | `Esc` |
| `⌘W` | 关闭独立窗口（状态栏继续运行） | `⌘W` |
| `⌘Q` | 退出 Far20 | `⌘Q` |

---

## 眼部保健科普（成年人 vs 未成年人）

### 为什么久盯屏幕会累？（共同机制）

- **眨眼次数锐减**：看屏幕时眨眼频率常从每分钟 15–20 次降到 5–7 次（且易出现不完整眨眼），泪膜蒸发加快，引起干涩、异物感。
- **睫状肌持续紧绷**：长时间近距离对焦使调节肌肉无法放松，导致眼眶酸胀与抬头看远时短暂模糊。

### 成年人（日常办公与用屏护眼）

- **坚持 20-20-20 法则（Far20 核心功能）**：每看屏幕 **20 分钟**，抬头远眺 **20 英尺（约 6 米）** 外至少 **20 秒**，直接放松睫状肌。
- **有意识完整眨眼 + 无防腐剂人工泪液**：发干时先慢节奏完整眨眼几次；必要时使用不含防腐剂的单支装人工泪液（如玻璃酸钠等），避免滥用含血管收缩剂的“去红血丝”眼药水。
- **屏幕与环境调整**：屏幕顶端略低于视线水平（微俯视可减少眼球暴露面积与泪液蒸发）；亮度与环境光匹配，避免关灯看亮屏及空调/风扇直吹面部。
- **温热敷与闭眼休息替代揉眼**：用 40–45°C 干净温热毛巾敷眼 5–10 分钟促进睑板腺油脂排出，或洗手后轻按太阳穴与眉骨周缘，**切勿直接用力按压眼球**。

### 未成年人（视力发育期与近视防控）

- **每天保证 ≥ 2 小时户外自然光活动**：户外高照度自然光可促进视网膜多巴胺分泌，是目前循证最明确、成本最低的延缓近视发生与进展的方法（阴天户外同样有效）。
- **控制近距离用眼距离与时长**：配合 20-20-20 法则，保持读写距离 ≥ 33 cm、屏幕距离更远；避免躺看、关灯看或晃动车厢看屏；非学习类电子屏单次尽量控制在 15–20 分钟内。
- **充足睡眠与定期眼科随访**：保证规律睡眠，建议每 3–6 个月到正规眼科检查视力与眼轴/屈光发育档案；确诊近视或散光应遵医嘱科学矫正，切勿轻信偏方或用力按压眼球。

> *提示：以上为日常护眼科普，不能替代医疗诊断。如出现持续眼痛、视力骤降、闪光感或明显充血，请及时就医。*

---

## 系统要求

- macOS 14.0（Sonoma）及以上
- 从源码构建需 Swift 6.0+ / Xcode Command Line Tools

## 构建与安装

```bash
# 运行单元测试
swift test

# 构建签名版应用包到 build/Far20.app
./scripts/build_app.sh

# 构建并直接安装到 /Applications/Far20.app
./scripts/build_app.sh --install

# 启动应用
open /Applications/Far20.app
```

## 目录结构

```text
Far20/
├── Package.swift
├── Resources/
│   └── Info.plist
├── Sources/
│   ├── Far20Core/                  # 可单测的纯 Swift 计时引擎与合成提示音
│   │   ├── TimerState.swift        # 状态、配置、格式化与进度计算
│   │   ├── TimerEngine.swift       # 防漂移截止时间状态机
│   │   └── ChimePlayer.swift       # AVAudioEngine 实时合成轻提示音
│   └── Far20App/                   # 原生 AppKit + SwiftUI macOS 客户端
│       ├── Far20App.swift          # 应用入口、双形态生命周期与心跳
│       ├── IdleMonitor.swift       # 锁屏 / 休眠 / HID 空闲监听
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
│       └── TimerEngineTests.swift  # 确定性状态机与边界格式化单测
└── scripts/
    ├── generate_icon.swift         # 程序化生成矢量 AppIcon.icns
    └── build_app.sh                # Release 编译、打包、签名与安装脚本
```

## 开源协议

[The Unlicense](LICENSE) — 释放至公共领域，无任何使用限制。
