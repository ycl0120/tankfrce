# Tank Force — 敵方坦克控制外掛 (`tankfrce_enemy`)

[English](README.md) | **繁體中文** | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [한국어](README.ko.md)

![MAME](https://img.shields.io/badge/MAME-0.289%2B-blue)
![Version](https://img.shields.io/badge/Version-0.2.0-brightgreen)
![Language](https://img.shields.io/badge/Lua-MAME%20Plugin-2C2D72)
![Hardware](https://img.shields.io/badge/Arcade-Namco%20System%201-orange)
![License](https://img.shields.io/badge/License-GPL--3.0-green)

> **換你來當敵人！**
> 一個專為 Namco 經典大型電玩 ***Tank Force***（《坦克力量》，`tankfrce`）製作的實驗性 MAME Lua 外掛，讓玩家直接透過 MAME 內建的 **Player 1～10** 按鍵設定（**完整支援鍵盤、手把與街機搖桿**），即時接管畫面上任何一台存活的敵方坦克！

![tankfrce_enemy 實機示範](assets/tankfrce_enemy_demo_zh-TW.gif)

---

## 專案理念與初衷

經典街機之所以令人百玩不膩，是因為每一次挑戰都充滿樂趣；而如果能讓朋友直接**操控敵方角色**來對抗主角，原本熟悉的關卡瞬間就會變成充滿變數與笑聲的雙人對戰！

這是一個基於興趣發起的實驗性專案（`v0.2.0`）——由一個簡單的玩法點子出發，並全程透過 **Antigravity CLI**（AI）協助實作與整理。雖然還有很多可以繼續優化的空間，但希望能藉此拋磚引玉：**完全不需要修改原版 ROM**，只要透過 MAME 的 Lua 外掛介面動態讀寫記憶體，就能在保留原版遊戲物理碰撞、砲口火花、音效與 AI 的前提下，讓玩家自由接管敵方角色。

這個架構不只適用於《Tank Force》——全世界的玩家與開發者都可以套用相同的思路，**為自己喜愛的任何經典街機遊戲開發「敵方控制外掛」**！（詳見下方〈[將這個點子帶到更多經典遊戲](#將這個點子帶到更多經典遊戲)〉）

---

## 核心特色

- **原生支援 MAME P1～P10 按鍵與搖桿**：直接讀取 MAME 的通用輸入設定（預設綁定 **Player 3** 以避開原版 P1／P2 衝突，可在參數改為 `1..10`），同時支援**鍵盤、手把與街機搖桿**，而且在 MAME `Tab` 選單改鍵後**立即生效**！
- **即時切換敵方目標**：在畫面上所有存活且可控的敵方載具（綠坦、灰裝甲車及後續關卡各種車種）之間循環切換；若目前操控的坦克被擊毀，會自動切換至下一台存活敵軍。
- **手動／AI 無縫切換**：按住方向鍵／搖桿即接管移動方向（多鍵同時按時優先採用最新方向，過彎順手）；放開立即交回原版 AI，牆壁碰撞完全保留。
- **手動節流開火**：抑制被選中坦克的原版自動開火，改由玩家手動觸發原版開火機制（保留砲口火花、音效與子彈碰撞），內建射擊冷卻節流（預設約每秒 1 發）。
- **鎖定框自動隱藏＆畫面零殘留**：選中或自動換目標時亮綠框顯示 `1.0` 秒後自動消失（可透過 `BOX_HIDE_SECONDS` 調整，設 `0` 則永不消失）；遇到標題畫面、過場換關或 Game Over 時，會自動同時隱藏鎖定框與 HUD，畫面完全乾淨。
- **零 ROM 修改＆不受 Bank Switching 影響**：透過 Namco System 1 的 `:c117` 實體位址空間存取記憶體，完全不受 MC6809 Bank Switching 干擾，支援 `tankfrce` 及其所有 clone 版本（`^tankfrce`）。

---

## 環境需求與安裝方式

### 環境需求
- **MAME**：`0.289` 或以上版本（已於 Windows 11 實測）
- **遊戲 ROM**：`tankfrce`（Namco System 1 — *Tank Force* 或相容 clone 版本）
- MAME 官方網站：[https://www.mamedev.org/](https://www.mamedev.org/)
- MAME 官方文件：[https://docs.mamedev.org/index.html](https://docs.mamedev.org/index.html)

### 安裝步驟
1. Clone 或下載本儲存庫（或直接至 **Releases** 下載打包好的 ZIP）。
2. 將 `tankfrce_enemy` 資料夾複製到你的 MAME `plugins` 目錄下：
   ```text
   <MAME_DIR>\plugins\tankfrce_enemy\
   ├── init.lua
   └── plugin.json
   ```
3. 啟動 MAME 並啟用此外掛：

   **方式一：命令列啟動**
   ```powershell
   mame tankfrce -plugins -plugin tankfrce_enemy
   ```

   **方式二：MAME 介面或 `plugin.ini`**
   - 開啟 MAME → **Plugins** → 啟用 **Tank Force Enemy Controller (MAME P1-P10 / Joystick Support)**；或
   - 於 `plugin.ini` 加入 `tankfrce_enemy 1`（並確認 `mame.ini` 中 `plugins 1`）。

---

## 操作方式與 HUD 說明

### 按鍵與搖桿操作（沿用 MAME 通用輸入，預設 Player 3）

預設綁定 **MAME Player 3**（`CONTROL_PLAYER = 3`），可完全避開雙人模式中 P1／P2 的按鍵衝突；你也可以在 [`tankfrce_enemy/init.lua`](tankfrce_enemy/init.lua) 中改為 `1`～`10` 任一玩家槽位。

| MAME 輸入設定（預設 P3） | 功能 |
| :--- | :--- |
| **`P3 Joystick Up / Down / Left / Right`** | 按住時接管選中敵方坦克的移動方向；放開時交回原版 AI |
| **`P3 Button 1`**（`FIRE_BUTTON = 1`） | 手動讓選中的敵方坦克發射子彈（受冷卻時間節流） |
| **`P3 Button 2`**（`SWITCH_BUTTON = 2`） | 循環切換鎖定畫面上存活且可控的敵方坦克（並顯示鎖定框） |

**如何自訂鍵盤按鍵或綁定搖桿／手把：**
1. 遊戲中按 **`Tab`** 開啟 MAME 選單。
2. 進入 **Input Settings → Input Assignments (general) → Player 3 Controls**（或你設定的 `CONTROL_PLAYER` 編號）。
3. 依喜好設定 **Up / Down / Left / Right**、**Button 1**（開火）與 **Button 2**（切換敵人），支援任何鍵盤與手把／搖桿，設定完立刻生效！

### 左上角 HUD 狀態列

僅於正式作戰時顯示（標題畫面、過場換關與 Game Over 時會自動與鎖定框一起隱藏）：
```text
P3:T1/4 ^[MAN] R:RDY
```
- `P3`：目前綁定的 MAME 玩家編號（`CONTROL_PLAYER`）
- `T1/4`：目前鎖定第 `1` 號槽位，畫面上共有 `4` 台可控敵方坦克
- `^` / `>` / `v` / `<`：目前坦克朝向（上／右／下／左）
- `[MAN]` / `[AI]`：目前處於手動操控（`MAN`）或交由原版 AI 行動（`AI`）
- `R:RDY` / `R:42`：開火就緒（`RDY`）或剩餘冷卻幀數

---

## 可調參數（`CFG`）

你可直接編輯 [`tankfrce_enemy/init.lua`](tankfrce_enemy/init.lua) 頂部的 `CFG` 區塊（程式內所有註解皆為繁體中文與英文並列）：

| 參數 | 預設值 | 說明 |
| :--- | :--- | :--- |
| `CONTROL_PLAYER` | `3` | 綁定的 MAME 玩家編號（`1..10`） |
| `FIRE_BUTTON` | `1` | 開火按鈕編號（`1..16`，對應 `P<n>_BUTTON1`） |
| `SWITCH_BUTTON` | `2` | 切換敵人按鈕編號（`1..16`，對應 `P<n>_BUTTON2`） |
| `BOX_HIDE_SECONDS` | `1.0` | 選中或自動換目標後鎖定框自動消失秒數（`0` = 永不消失） |
| `FIRE_COOLDOWN_FRAMES` | `61` | 射擊冷卻幀數（約 60.6 FPS → 每秒最多觸發 1 次） |
| `AUTO_FIRE_SUPPRESS` | `true` | `true` 表示關閉被選中坦克的原版自動開火，完全由開火鍵控制 |
| `SUPPRESS_TIMER_VAL` | `0x40` | 抑制自動開火時維持的安全倒數值（須 `>= 2`） |
| `FIRE_FLASH_FRAMES` | `8` | 鎖定框可見期間開火閃爍亮黃色的幀數 |
| `BOX_HALF_SIZE` | `9` | 鎖定框半徑（像素，原版坦克為 16×16） |
| `BOX_COLOR` | `0xFF00FF66` | 鎖定框主色（亮綠，ARGB） |
| `BOX_OUTLINE_COLOR` | `0xCC000000` | 鎖定框外描邊色（深黑半透明，ARGB） |
| `BOX_FLASH_COLOR` | `0xFFFFEE33` | 開火瞬間鎖定框閃爍色（亮黃，ARGB） |
| `SPRITE_OFFSET_X` / `Y` | `0` / `0` | 鎖定框 X / Y 軸像素微調 |
| `HUD_ENABLED` | `true` | 正式作戰時是否顯示左上角精簡狀態列 |
| `DEBUG` | `false` | 設為 `true` 時於終端機輸出除錯訊息 |

---

## 技術架構與記憶體地圖

### 執行流程

```mermaid
flowchart LR
    A["on_reset<br/>綁定 :c117 記憶體空間<br/>與 MAME P1-P10 輸入"] --> B["on_frame<br/>偵測 +0x04/+0x24 活躍度並<br/>掃描 12 個槽位 (0x300A00)"]
    B --> C{"正式作戰中?<br/>+0x04 每幀遞變"}
    C -- 否 --> Z["清空目標並同時隱藏<br/>鎖定框與 HUD"]
    C -- 是 --> D["切換鍵：切換槽位<br/>並重設鎖定框倒數"]
    C -- 是 --> E["方向／搖桿：寫入 +0x07<br/>並維持 +0x09 轉向計時器"]
    C -- 是 --> F["開火鍵：寫入 +0x21 = 0x01<br/>或以 0x40 抑制自動開火"]
    G["on_frame_done"] --> H["繪製鎖定框 (timer > 0)<br/>與左上角 HUD"]
```

### Namco System 1 (`:c117`) 敵方物件記憶體位址

透過 `manager.machine.devices[":c117"].spaces["program"]` 直接存取：

- **起始位址**：`0x300A00`（涵蓋 `0x300A00..0x300F80`）
- **槽位數量**：`12`（`0..11`）
- **結構體大小（Stride）**：`0x80`（每槽 128 bytes）
- **戰場有效座標範圍**：`X <= 272`、`Y <= 212`（288×224 橫向畫面，右側為 ENEMY 計數欄）

| 偏移量 | 常數名稱 | 說明 |
| :--- | :--- | :--- |
| `+0x01` | `OFF_DEAD_FLAG` | Bit 7 (`0x80`) = 已擊毀／停用之空槽（須排除） |
| `+0x03` | `OFF_TYPE_ACTIVE` | Bit 7 (`0x80`) = 敵方載具啟用旗標；低 7 位為車種 ID |
| `+0x04` | `OFF_TICK` | 每幀活躍度計數器（戰鬥進行中每幀遞變；換關、過場、標題與 Game Over 時靜止） |
| `+0x07` | `OFF_DIR` | 方向碼（低 2 位：`0`=上、`1`=右、`2`=下、`3`=左；Bit 7 `0x80` = 原地連發開火姿態） |
| `+0x09` | `OFF_TURN_TIMER` | 原版 AI 轉向計時器（手動操控且 `<= 2` 時補回 `0x10`，防止 AI 隨機改向） |
| `+0x0D` | `OFF_POS_X` | 螢幕 X 座標（8-bit 整數部分） |
| `+0x10` | `OFF_POS_Y` | 螢幕 Y 座標（8-bit 整數部分） |
| `+0x21` | `OFF_FIRE_TIMER` | 原版開火倒數計時器（由 `0x01` 遞減至 `0x00` 時發射子彈；平時維持 `0x40` 抑制自動開火） |
| `+0x22` | `OFF_ALIVE_FLAG` | 非 0 = 場上存活作戰中（`0` = 已擊毀或未進場） |
| `+0x24` | `OFF_FIRE_ANIM` | 原版開火／連發動作計時器（非 0 表示正處於開火後座或連發蓄力序列中） |
| `+0x30` | `OFF_READY_FLAG` | Bit 7 (`0x80`) = 已完成出生進場、可正常移動與作戰 |

---

## 將這個點子帶到更多經典遊戲！

`tankfrce_enemy` 背後的設計模式可以套用到 MAME 中數以百計的經典街機遊戲——想像一下能操控敵方戰機、幽靈、小兵甚至關卡反派！

以下是將這個概念移植到其他 MAME 遊戲的 5 個步驟：

1. **找到正確的記憶體空間**：使用 MAME 除錯器（`mame <rom> -debug`）或 Lua Console 找出主 CPU 或匯流排的記憶體空間（若硬體有 Bank Switching，優先使用像 `:c117` 這樣的實體位址空間）。
2. **定位敵方物件陣列**：在敵人出生、移動、被擊毀時觀察 RAM 變化，找出陣列起始位址、最大槽位數與固定結構體大小（常見為 `0x20`、`0x40` 或 `0x80` bytes）。
3. **辨識存活與活躍旗標**：找出「啟用／種類」、「存活／死亡」、「進場完成」、`(X, Y)` 座標與每幀活躍計數器，確保過場與 Game Over 時自動隱藏畫面疊加。
4. **與原版引擎協作**：不要硬改座標去瞬移角色，而是寫入敵人的**方向碼**與**攻擊／開火倒數計時器**（並在按住方向鍵時延後 AI 轉向計時器），讓原版遊戲自然處理牆壁碰撞、動畫、音效與判定！
5. **串接 MAME 通用輸入與視覺回饋**：使用 `ioport:token_to_input_type` + `ioport:type_seq` + `input:seq_pressed` 原生支援鍵盤與搖桿，並於 `emu.register_frame_done` 繪製鎖定框與 HUD。

---

## 目前限制與未來改進方向

本外掛目前仍屬於持續進化的實驗性版本（`v0.2.0`），還有不少可以優化的空間：

- **僅支援覆寫移動方向**：按住方向鍵／搖桿只會改變坦克移動方向，尚未實作讓敵方坦克手動原地停車的功能。
- **單一目標控制**：同一時間僅能控制一台敵方坦克，尚未支援多人同時控制多台敵軍。
- **MAME 內建外掛設定選單**：目前 `CONTROL_PLAYER` 與 `BOX_HIDE_SECONDS` 需編輯 `init.lua`，未來可考慮加入 MAME 內建選單介面直接調整。
- **各關卡邊界情況**：部分後期特殊車種或特定關卡情境可能仍有待進一步測試與微調。

非常歡迎提出建議、回報問題（Issue）或直接送出 Pull Request 一起改進！

---

## 支持與贊助

如果你喜歡這個點子，也想支持我繼續補貼開發與 AI 工具費用、將「敵方控制外掛」帶到更多經典街機遊戲，歡迎到 Ko-fi 請我喝杯咖啡：

[![Ko-fi](https://img.shields.io/badge/Ko--fi-Support%20this%20project-FF5E5B?logo=ko-fi&logoColor=white)](https://ko-fi.com/ycl0120)

---

## 授權條款與聲明

本專案採用 **GNU General Public License v3.0 (GPL-3.0)** 授權——詳見 [LICENSE](LICENSE) 檔案。

- **維護者**：`ycl0120`（玩法構想與實機測試）
- **開發方式**：程式碼與文件由 **Antigravity CLI**（AI）生成
- **聲明**：本專案為非官方、非商業性質之 MAME Lua 外掛，僅供個人娛樂與技術研究交流，**不包含任何遊戲 ROM、執行檔或受版權保護之遊戲素材**。
