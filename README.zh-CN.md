# Tank Force — 敌方坦克控制插件 (`tankfrce_enemy`)

[English](README.md) | [繁體中文](README.zh-TW.md) | **简体中文** | [日本語](README.ja.md) | [한국어](README.ko.md)

![MAME](https://img.shields.io/badge/MAME-0.289%2B-blue)
![Version](https://img.shields.io/badge/Version-0.2.0-brightgreen)
![Language](https://img.shields.io/badge/Lua-MAME%20Plugin-2C2D72)
![Hardware](https://img.shields.io/badge/Arcade-Namco%20System%201-orange)
![License](https://img.shields.io/badge/License-GPL--3.0-green)

> **换你来当敌人！**
> 一个专为 Namco 经典街机游戏 ***Tank Force***（《坦克力量》，`tankfrce`）制作的实验性 MAME Lua 插件，让玩家直接通过 MAME 内置的 **Player 1～10** 按键设置（**完整支持键盘、手柄与街机摇杆**），实时接管画面上任意一台存活的敌方坦克！

![tankfrce_enemy 实机演示](assets/tankfrce_enemy_demo_zh-CN.gif)

---

## 项目理念与初衷

经典街机之所以百玩不厌，是因为每一次闯关都充满乐趣；如果能让朋友直接**操控敌方角色**来对抗主角，原本熟悉的关卡瞬间就会变成充满变数与笑声的双人对战！

这是一个基于兴趣发起的实验性项目（`v0.2.0`）——由一个简单的玩法点子出发，并全程通过 **Antigravity CLI**（AI）协助实现与整理。虽然还有很多可以继续优化的空间，但希望能借此抛砖引玉：**完全不需要修改原版 ROM**，只需借助 MAME 的 Lua 插件接口动态读写内存，就能在保留原版游戏物理碰撞、炮口火花、音效与 AI 的前提下，让玩家自由接管敌方角色。

这一思路并不局限于《Tank Force》——全世界的玩家和开发者都可以套用相同的架构，**为自己喜爱的任何经典街机游戏开发“敌方控制插件”**！（详见下方《[将这个创意带到更多经典游戏](#将这个创意带到更多经典游戏)》）

---

## 核心特性

- **原生支持 MAME P1～P10 按键与摇杆**：直接读取 MAME 通用输入设置（默认绑定 **Player 3** 以避开原版 P1／P2 冲突，可在参数改为 `1..10`），同时支持**键盘、手柄与街机摇杆**，在 MAME `Tab` 菜单改键后**立即生效**！
- **实时切换敌方目标**：在画面上所有存活且可控的敌方载具（绿坦、灰装甲车及后续关卡各类车种）之间循环切换；若当前操控的坦克被击毁，会自动切换至下一台存活敌军。
- **手动／AI 无缝切换**：按住方向键／摇杆即接管移动方向（多键同时按时优先采用最新方向，转向顺滑）；松开立即交回原版 AI，墙壁碰撞完整保留。
- **手动节流开火**：抑制被选中坦克的原版自动开火，改由玩家手动触发原版开火机制（保留炮口火花、音效与子弹碰撞），内置射击冷却节流（默认约每秒 1 发）。
- **锁定框自动隐藏＆画面零残留**：选中或自动换目标时亮绿框显示 `1.0` 秒后自动消失（可通过 `BOX_HIDE_SECONDS` 调整，设 `0` 则永不消失）；遇到标题画面、过场换关或 Game Over 时，会自动同时隐藏锁定框与 HUD，画面完全干净。
- **零 ROM 修改＆不受 Bank Switching 影响**：通过 Namco System 1 的 `:c117` 物理地址空间访问内存，完全不受 MC6809 Bank Switching 干扰，支持 `tankfrce` 及其所有 clone 版本（`^tankfrce`）。

---

## 环境要求与安装方式

### 环境要求
- **MAME**：`0.289` 或以上版本（已在 Windows 11 实测）
- **游戏 ROM**：`tankfrce`（Namco System 1 — *Tank Force* 或兼容 clone 版本）
- MAME 官方网站：[https://www.mamedev.org/](https://www.mamedev.org/)
- MAME 官方文档：[https://docs.mamedev.org/index.html](https://docs.mamedev.org/index.html)

### 安装步骤
1. Clone 或下载本仓库（或直接到 **Releases** 下载打包好的 ZIP）。
2. 将 `tankfrce_enemy` 文件夹复制到你的 MAME `plugins` 目录下：
   ```text
   <MAME_DIR>\plugins\tankfrce_enemy\
   ├── init.lua
   └── plugin.json
   ```
3. 启动 MAME 并启用该插件：

   **方式一：命令行启动**
   ```powershell
   mame tankfrce -plugins -plugin tankfrce_enemy
   ```

   **方式二：MAME 界面或 `plugin.ini`**
   - 打开 MAME → **Plugins** → 启用 **Tank Force Enemy Controller (MAME P1-P10 / Joystick Support)**；或
   - 在 `plugin.ini` 中添加 `tankfrce_enemy 1`（并确认 `mame.ini` 中 `plugins 1`）。

---

## 操作方式与 HUD 说明

### 按键与摇杆操作（沿用 MAME 通用输入，默认 Player 3）

默认绑定 **MAME Player 3**（`CONTROL_PLAYER = 3`），可完全避开双人模式中 P1／P2 的按键冲突；你也可以在 [`tankfrce_enemy/init.lua`](tankfrce_enemy/init.lua) 中改为 `1`～`10` 任意玩家槽位。

| MAME 输入设置（默认 P3） | 功能 |
| :--- | :--- |
| **`P3 Joystick Up / Down / Left / Right`** | 按住时接管选中敌方坦克的移动方向；松开时交回原版 AI |
| **`P3 Button 1`**（`FIRE_BUTTON = 1`） | 手动让选中的敌方坦克发射子弹（受冷却时间节流） |
| **`P3 Button 2`**（`SWITCH_BUTTON = 2`） | 循环切换锁定画面上存活且可控的敌方坦克（并显示锁定框） |

**如何自定义键盘按键或绑定摇杆／手柄：**
1. 游戏中按 **`Tab`** 打开 MAME 菜单。
2. 进入 **Input Settings → Input Assignments (general) → Player 3 Controls**（或你设置的 `CONTROL_PLAYER` 编号）。
3. 按喜好设置 **Up / Down / Left / Right**、**Button 1**（开火）与 **Button 2**（切换敌人），支持任意键盘与手柄／摇杆，设置完立即生效！

### 左上角 HUD 状态栏

仅在正式作战时显示（标题画面、过场换关与 Game Over 时会自动与锁定框一起隐藏）：
```text
P3:T1/4 ^[MAN] R:RDY
```
- `P3`：当前绑定的 MAME 玩家编号（`CONTROL_PLAYER`）
- `T1/4`：当前锁定第 `1` 号槽位，画面上共有 `4` 台可控敌方坦克
- `^` / `>` / `v` / `<`：当前坦克朝向（上／右／下／左）
- `[MAN]` / `[AI]`：当前处于手动操控（`MAN`）或交由原版 AI 行动（`AI`）
- `R:RDY` / `R:42`：开火就绪（`RDY`）或剩余冷却帧数

---

## 可调参数（`CFG`）

你可以直接编辑 [`tankfrce_enemy/init.lua`](tankfrce_enemy/init.lua) 顶部的 `CFG` 配置表（代码内所有注释均为繁体中文与英文并列）：

| 参数 | 默认值 | 说明 |
| :--- | :--- | :--- |
| `CONTROL_PLAYER` | `3` | 绑定的 MAME 玩家编号（`1..10`） |
| `FIRE_BUTTON` | `1` | 开火按钮编号（`1..16`，对应 `P<n>_BUTTON1`） |
| `SWITCH_BUTTON` | `2` | 切换敌人按钮编号（`1..16`，对应 `P<n>_BUTTON2`） |
| `BOX_HIDE_SECONDS` | `1.0` | 选中或自动换目标后锁定框自动消失秒数（`0` = 永不消失） |
| `FIRE_COOLDOWN_FRAMES` | `61` | 射击冷却帧数（约 60.6 FPS → 每秒最多触发 1 次） |
| `AUTO_FIRE_SUPPRESS` | `true` | `true` 表示关闭被选中坦克的原版自动开火，完全由开火键控制 |
| `SUPPRESS_TIMER_VAL` | `0x40` | 抑制自动开火时维持的安全倒数值（须 `>= 2`） |
| `FIRE_FLASH_FRAMES` | `8` | 锁定框可见期间开火闪烁亮黄色的帧数 |
| `BOX_HALF_SIZE` | `9` | 锁定框半径（像素，原版坦克为 16×16） |
| `BOX_COLOR` | `0xFF00FF66` | 锁定框主色（亮绿，ARGB） |
| `BOX_OUTLINE_COLOR` | `0xCC000000` | 锁定框外描边色（深黑半透明，ARGB） |
| `BOX_FLASH_COLOR` | `0xFFFFEE33` | 开火瞬间锁定框闪烁色（亮黄，ARGB） |
| `SPRITE_OFFSET_X` / `Y` | `0` / `0` | 锁定框 X / Y 轴像素微调 |
| `HUD_ENABLED` | `true` | 正式作战时是否显示左上角精简状态栏 |
| `DEBUG` | `false` | 设为 `true` 时在终端输出调试信息 |

---

## 技术架构与内存地图

### 执行流程

```mermaid
flowchart LR
    A["on_reset<br/>绑定 :c117 内存空间<br/>与 MAME P1-P10 输入"] --> B["on_frame<br/>检测 +0x04/+0x24 活跃度并<br/>扫描 12 个槽位 (0x300A00)"]
    B --> C{"正式作战中?<br/>+0x04 每帧递变"}
    C -- 否 --> Z["清空目标并同时隐藏<br/>锁定框与 HUD"]
    C -- 是 --> D["切换键：切换槽位<br/>并重设锁定框倒数"]
    C -- 是 --> E["方向／摇杆：写入 +0x07<br/>并维持 +0x09 转向计时器"]
    C -- 是 --> F["开火键：写入 +0x21 = 0x01<br/>或以 0x40 抑制自动开火"]
    G["on_frame_done"] --> H["绘制锁定框 (timer > 0)<br/>与左上角 HUD"]
```

### Namco System 1 (`:c117`) 敌方对象内存地址

通过 `manager.machine.devices[":c117"].spaces["program"]` 直接访问：

- **起始地址**：`0x300A00`（涵盖 `0x300A00..0x300F80`）
- **槽位数量**：`12`（`0..11`）
- **结构体大小（Stride）**：`0x80`（每槽 128 字节）
- **战场有效坐标范围**：`X <= 272`、`Y <= 212`（288×224 横向画面，右侧为 ENEMY 计数栏）

| 偏移量 | 常量名称 | 说明 |
| :--- | :--- | :--- |
| `+0x01` | `OFF_DEAD_FLAG` | Bit 7 (`0x80`) = 已击毁／停用的空槽（需排除） |
| `+0x03` | `OFF_TYPE_ACTIVE` | Bit 7 (`0x80`) = 敌方载具启用标志；低 7 位为车种 ID |
| `+0x04` | `OFF_TICK` | 每帧活跃度计数器（战斗进行中每帧递变；换关、过场、标题与 Game Over 时静止） |
| `+0x07` | `OFF_DIR` | 方向码（低 2 位：`0`=上、`1`=右、`2`=下、`3`=左；Bit 7 `0x80` = 原地连发开火姿态） |
| `+0x09` | `OFF_TURN_TIMER` | 原版 AI 转向计时器（手动操控且 `<= 2` 时补回 `0x10`，防止 AI 随机改向） |
| `+0x0D` | `OFF_POS_X` | 屏幕 X 坐标（8-bit 整数部分） |
| `+0x10` | `OFF_POS_Y` | 屏幕 Y 坐标（8-bit 整数部分） |
| `+0x21` | `OFF_FIRE_TIMER` | 原版开火倒计时器（由 `0x01` 递减至 `0x00` 时发射子弹；平时维持 `0x40` 抑制自动开火） |
| `+0x22` | `OFF_ALIVE_FLAG` | 非 0 = 场上存活作战中（`0` = 已击毁或未进场） |
| `+0x24` | `OFF_FIRE_ANIM` | 原版开火／连发动作计时器（非 0 表示正处于开火后座或连发蓄力序列中） |
| `+0x30` | `OFF_READY_FLAG` | Bit 7 (`0x80`) = 已完成出生进场、可正常移动与作战 |

---

## 将这个创意带到更多经典游戏！

`tankfrce_enemy` 背后的设计模式可以复用到 MAME 中数以百计的经典街机游戏——想象一下亲自操控敌方战机、幽灵、小兵甚至关卡反派！

以下是将这一思路移植到其他 MAME 游戏的 5 个步骤：

1. **找到正确的内存空间**：使用 MAME 调试器（`mame <rom> -debug`）或 Lua Console 定位主 CPU 或总线的内存空间（若硬件存在 Bank Switching，优先选用像 `:c117` 这样的物理地址空间）。
2. **定位敌方对象数组**：在敌人出生、移动、被击毁时观察 RAM 变化，找出数组起始地址、最大槽位数及固定结构体大小（常见为 `0x20`、`0x40` 或 `0x80` 字节）。
3. **识别存活与活跃标志**：找出“启用／种类”、“存活／死亡”、“进场完成”、`(X, Y)` 坐标及每帧活跃计数器，确保过场与 Game Over 时自动隐藏画面叠加。
4. **与原版引擎协作**：不要强改坐标瞬移角色，而是写入敌人的**方向码**与**攻击／开火倒计时器**（并在按住方向键时延后 AI 转向计时器），让原版游戏自然处理墙壁碰撞、动画、音效与判定！
5. **对接 MAME 通用输入与视觉反馈**：使用 `ioport:token_to_input_type` + `ioport:type_seq` + `input:seq_pressed` 原生支持键盘与摇杆，并在 `emu.register_frame_done` 中绘制锁定框与 HUD。

---

## 当前限制与未来改进方向

本插件目前仍处于持续完善的实验性版本（`v0.2.0`），还有不少可以优化的地方：

- **仅支持覆写移动方向**：按住方向键／摇杆只会改变坦克移动方向，尚未实现让敌方坦克手动原地停车的功能。
- **单一目标控制**：同一时间只能控制一台敌方坦克，尚未支持多人同时控制多台敌军。
- **MAME 内置插件设置菜单**：目前 `CONTROL_PLAYER` 与 `BOX_HIDE_SECONDS` 需编辑 `init.lua`，未来可考虑加入 MAME 内置菜单直接调整。
- **各关卡边界情况**：部分后期特殊车种或特定关卡场景可能仍需进一步测试与微调。

非常欢迎提出建议、反馈问题（Issue）或直接提交 Pull Request 一起改进！

---

## 支持与赞助

如果你喜欢这个创意，也想支持我补贴开发与 AI 工具费用、把“敌方控制插件”带到更多经典街机游戏，欢迎到 Ko-fi 请我喝杯咖啡：

[![Ko-fi](https://img.shields.io/badge/Ko--fi-Support%20this%20project-FF5E5B?logo=ko-fi&logoColor=white)](https://ko-fi.com/ycl0120)

---

## 开源协议与声明

本项目基于 **GNU General Public License v3.0 (GPL-3.0)** 协议开源——详见 [LICENSE](LICENSE) 文件。

- **维护者**：`ycl0120`（玩法构想与实机测试）
- **开发方式**：代码与文档由 **Antigravity CLI**（AI）生成
- **声明**：本项目为非官方、非商业性质的 MAME Lua 插件，仅供个人娱乐与技术研究交流，**不包含任何游戏 ROM、二进制文件或受版权保护的游戏素材**。
