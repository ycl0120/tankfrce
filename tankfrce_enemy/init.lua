-- license:GPL-3.0
-- Tank Force (tankfrce) 敵方坦克控制外掛（適用於 MAME 0.289+）
-- Tank Force (tankfrce) Enemy Tank Controller Plugin for MAME 0.289+
--
-- 操作方式（直接沿用 MAME 內建 P1~P10 通用輸入設定，支援鍵盤與搖桿／手把）：
-- Controls (binds directly to MAME General Inputs for Player 1-10; supports keyboard & joystick/gamepad):
--   方向鍵 / 搖桿 (P<n> Joystick)  : 按住時接管選中敵方坦克的移動方向；放開時交回原版 AI 自動移動
--                                    Hold to steer the selected enemy tank; release to hand back to native AI
--   按鈕 1 (P<n> Button 1, 預設)   : 手動讓選中敵方坦克發射子彈（已關閉原版自動開火，受冷卻節流）
--                                    Manually fire from the selected enemy tank (auto-fire suppressed, throttled)
--   按鈕 2 (P<n> Button 2, 預設)   : 循環切換畫面上存活且可控的敵方坦克（選中者以方框短暫標示）
--                                    Cycle through alive & controllable enemy tanks on screen (briefly highlighted)
--
-- 改鍵方式 / How to remap keys or joystick:
--   於 MAME 內按 Tab -> Input Settings -> Input Assignments (general) -> Player <CONTROL_PLAYER> Controls
--   Press Tab in MAME -> Input Settings -> Input Assignments (general) -> Player <CONTROL_PLAYER> Controls

local exports = {
	name = "tankfrce_enemy",
	version = "0.2.0",
	description = "Tank Force Enemy Controller (MAME P1-P10 / Joystick Support)",
	license = "GPL-3.0",
	author = { name = "ycl0120" }
}

local tankfrce_enemy = exports

-- ============================================================
-- 可調參數區（使用者可依手感直接調整）
-- Configurable Parameters (tune to match your preferences)
-- ============================================================
local CFG = {
	CONTROL_PLAYER       = 3,          -- 綁定的 MAME 玩家編號 (1..10，預設 3 可避開原版 P1/P2) / MAME player index (1..10; default 3 avoids P1/P2 conflict)
	FIRE_BUTTON          = 1,          -- 開火按鈕編號 (1..16，對應 P<n>_BUTTON1) / Fire button number (1..16; maps to P<n>_BUTTON1)
	SWITCH_BUTTON        = 2,          -- 切換敵人按鈕編號 (1..16，對應 P<n>_BUTTON2) / Target switch button number (1..16; maps to P<n>_BUTTON2)
	BOX_HIDE_SECONDS     = 1.0,        -- 選中後鎖定框自動消失秒數 (0 = 永不消失) / Seconds before lock-on box auto-hides (0 = never hide)
	FIRE_COOLDOWN_FRAMES = 61,         -- 射擊冷卻幀數 (tankfrce ~60.6 FPS，61 幀 ≈ 每秒 1 發) / Fire cooldown in frames (~60.6 FPS, 61 ≈ 1 shot/sec)
	AUTO_FIRE_SUPPRESS   = true,       -- true = 關閉被選中坦克的原版自動開火，完全由開火鍵控制 / Suppress native AI auto-fire on the controlled tank
	SUPPRESS_TIMER_VAL   = 0x40,       -- 抑制自動開火時維持的計時器值 (須 >= 2) / Timer value held while suppressing auto-fire (must be >= 2)
	FIRE_FLASH_FRAMES    = 8,          -- 鎖定框顯示期間開火閃黃幀數 / Frames to flash yellow on fire while the box is visible
	BOX_HALF_SIZE        = 9,          -- 鎖定框半徑 (像素，坦克為 16x16) / Lock-on box half-size in pixels (sprites are 16x16)
	BOX_COLOR            = 0xFF00FF66, -- 鎖定框主色 (亮綠 ARGB) / Lock-on box color (bright green, ARGB)
	BOX_OUTLINE_COLOR    = 0xCC000000, -- 鎖定框外描邊 (深黑半透明 ARGB) / Outer outline color (semi-transparent black, ARGB)
	BOX_FLASH_COLOR      = 0xFFFFEE33, -- 開火瞬間鎖定框閃爍色 (亮黃 ARGB) / Fire flash color (bright yellow, ARGB)
	SPRITE_OFFSET_X      = 0,          -- 鎖定框 X 軸微調 (像素) / Lock-on box X offset (pixels)
	SPRITE_OFFSET_Y      = 0,          -- 鎖定框 Y 軸微調 (像素) / Lock-on box Y offset (pixels)
	HUD_ENABLED          = true,       -- 正式作戰時是否於左上角顯示精簡狀態列 / Show compact top-left HUD during active combat
	HUD_X                = 2,          -- HUD X 座標 / HUD X position
	HUD_Y                = 2,          -- HUD Y 座標 / HUD Y position
	DEBUG                = false       -- 設為 true 於終端機輸出除錯訊息 / Set true to print debug logs to console
}

local GAME_FPS = 60.6 -- Tank Force 畫面更新率 / Tank Force native refresh rate (Hz)

-- ============================================================
-- Tank Force (Namco System 1 / :c117) 記憶體位址定義（已實機探測驗證）
-- Tank Force (Namco System 1 / :c117) Memory Map (verified on hardware/MAME)
-- 透過 :c117 實體位址空間存取，完全不受 MC6809 Bank Switching 影響
-- Accessed via :c117 physical address space, immune to MC6809 bank switching
-- ============================================================
local RAM = {
	ENEMY_BASE      = 0x300A00, -- 敵方坦克物件陣列起始位址（涵蓋 0x300A00..0x300F80）/ Enemy tank entity array base address
	ENEMY_SLOTS     = 12,       -- 掃描槽位上限 (0..11，涵蓋所有關卡與特殊車種槽位) / Max enemy slots (0..11)
	ENEMY_STRIDE    = 0x80,     -- 每槽結構體大小 (128 bytes) / Struct stride per slot (128 bytes)

	-- 槽位內偏移量 / Per-slot struct offsets
	OFF_DEAD_FLAG   = 0x01,     -- Bit 7 (0x80) = 已擊毀／停用之空槽 (須排除) / Destroyed or inactive ghost slot (exclude)
	OFF_TYPE_ACTIVE = 0x03,     -- Bit 7 (0x80) = 敵方載具啟用旗標；低 7 位為車種 ID / Active flag (Bit 7); low 7 bits = vehicle type ID
	OFF_TICK        = 0x04,     -- 活躍度計數器：戰鬥進行中每幀遞變；換關／過場／Game Over 時靜止 / Per-frame liveness ticker (freezes on transition/Game Over)
	OFF_DIR         = 0x07,     -- 方向碼：低 2 位 0=上, 1=右, 2=下, 3=左；Bit 7 (0x80)=原地連發開火姿態 / Facing dir (low 2 bits: 0=U,1=R,2=D,3=L; Bit 7=stationary fire stance)
	OFF_TURN_TIMER  = 0x09,     -- 原版 AI 轉向計時器 / Native AI turn countdown timer
	OFF_POS_X       = 0x0D,     -- 螢幕 X 座標 (8-bit 整數部分) / Screen X coordinate (8-bit integer)
	OFF_POS_Y       = 0x10,     -- 螢幕 Y 座標 (8-bit 整數部分) / Screen Y coordinate (8-bit integer)
	OFF_FIRE_TIMER  = 0x21,     -- 原版開火倒數計時器 (由 0x01 遞減至 0x00 時發射子彈) / Native fire countdown (0x01 -> 0x00 triggers shot)
	OFF_ALIVE_FLAG  = 0x22,     -- 非 0 = 場上存活作戰中 (0 = 已擊毀或未進場) / Non-zero = alive in combat (0 = destroyed/not spawned)
	OFF_FIRE_ANIM   = 0x24,     -- 原版開火／連發動作計時器 (非 0 表示正處於開火後座或連發蓄力序列中) / Native fire/burst sequence timer (non-zero = firing/burst in progress)
	OFF_READY_FLAG  = 0x30,     -- Bit 7 (0x80) = 已完成出生進場、可正常移動與作戰 / Bit 7 = spawn animation finished & ready

	-- 戰場有效座標範圍 (288x224 橫向畫面，右側為 ENEMY 計數欄)
	-- Valid playfield bounds (288x224 horizontal screen; right panel is ENEMY counter)
	PLAYFIELD_MAX_X = 272,
	PLAYFIELD_MAX_Y = 212,

	-- 模擬靜止容忍幀數：若連續超過此幀數所有敵軍 +0x04 皆未變動，判定為過場／換關／Game Over
	-- Idle threshold: if no controllable enemy's +0x04 ticks for this many frames, combat is paused/ended
	SIM_IDLE_LIMIT  = 4
}

-- 方向定義（已由實機寫入驗證）/ Direction constants (verified by live RAM writes)
local DIRS = {
	UP    = 0,
	RIGHT = 1,
	DOWN  = 2,
	LEFT  = 3
}

local DIR_ARROW = {
	[0] = "^",
	[1] = ">",
	[2] = "v",
	[3] = "<"
}

-- ============================================================
-- 執行期狀態 / Runtime State
-- ============================================================
local state = {
	enabled         = false,
	mem             = nil,
	screen          = nil,
	player_num      = 3,     -- 實際綁定的玩家編號 (1..10) / Effective MAME player number (1..10)
	input_defs      = {},    -- { UP/DOWN/LEFT/RIGHT/FIRE/SWITCH = { type=..., player=... } }
	prev_pressed    = {},    -- 上一幀按鍵狀態（供邊緣觸發判斷）/ Previous-frame pressed state (for edge detection)
	prev_ticks      = {},    -- 上一幀各槽位 +0x04 數值 / Previous-frame +0x04 values per slot
	sim_idle_frames = 999,   -- 敵軍模擬連續靜止幀數 / Consecutive frames without enemy simulation ticks
	sim_active      = false, -- 目前是否處於正式作戰狀態 / Whether active enemy combat simulation is running
	active_slot     = nil,   -- 目前鎖定的敵方坦克槽位 (0..ENEMY_SLOTS-1) 或 nil / Currently locked enemy slot or nil
	box_timer       = 0,     -- 鎖定框剩餘顯示幀數 (BOX_HIDE_SECONDS > 0 時生效) / Remaining frames to show lock-on box
	fire_cd         = 0,     -- 開火冷卻倒數 (幀數) / Fire cooldown countdown (frames)
	fire_flash      = 0,     -- 鎖定框開火閃爍倒數 (幀數) / Fire flash countdown (frames)
	manual_dir      = nil,   -- 當幀是否由玩家手動接管方向 / Manual direction override for this frame (or nil)
	last_dir_key    = nil,   -- 最近按下的方向鍵（支援多鍵同時按時順暢切換）/ Most recently pressed direction
	fire_count      = 0      -- 本局手動觸發開火總次數（除錯／驗證用）/ Total manual shots fired (debug/testing)
}

-- ============================================================
-- 工具函式 / Helper Functions
-- ============================================================
local function clamp(val, lo, hi)
	if val < lo then return lo end
	if val > hi then return hi end
	return val
end

local function is_supported_game()
	local rom = emu.romname()
	if not rom then return false end
	return rom:match("^tankfrce") ~= nil
end

local function slot_addr(slot)
	return RAM.ENEMY_BASE + slot * RAM.ENEMY_STRIDE
end

-- 重設鎖定框顯示倒數計時 / Reset the lock-on box auto-hide timer
local function reset_box_timer()
	if CFG.BOX_HIDE_SECONDS and CFG.BOX_HIDE_SECONDS > 0 then
		state.box_timer = math.max(1, math.floor(CFG.BOX_HIDE_SECONDS * GAME_FPS + 0.5))
	else
		state.box_timer = 0
	end
end

-- 解析並保存 MAME P1..P10 通用輸入類型（支援鍵盤與搖桿／手把）
-- Resolve MAME P1..P10 General Input types (supports keyboard & joystick/gamepad)
local function bind_mame_inputs()
	local ioport = manager.machine.ioport
	local p = clamp(math.floor(tonumber(CFG.CONTROL_PLAYER) or 3), 1, 10)
	local b_fire = clamp(math.floor(tonumber(CFG.FIRE_BUTTON) or 1), 1, 16)
	local b_switch = clamp(math.floor(tonumber(CFG.SWITCH_BUTTON) or 2), 1, 16)

	state.player_num = p
	state.input_defs = {}
	state.prev_pressed = {}

	local tokens = {
		UP     = string.format("P%d_JOYSTICK_UP", p),
		DOWN   = string.format("P%d_JOYSTICK_DOWN", p),
		LEFT   = string.format("P%d_JOYSTICK_LEFT", p),
		RIGHT  = string.format("P%d_JOYSTICK_RIGHT", p),
		FIRE   = string.format("P%d_BUTTON%d", p, b_fire),
		SWITCH = string.format("P%d_BUTTON%d", p, b_switch)
	}

	for action, token in pairs(tokens) do
		local itype, iplayer = ioport:token_to_input_type(token)
		if itype then
			state.input_defs[action] = { type = itype, player = iplayer }
		elseif CFG.DEBUG then
			emu.print_warning(string.format("[tankfrce_enemy] 無法解析輸入代碼 / Unknown input token: %s", token))
		end
		state.prev_pressed[action] = false
	end
end

-- 即時讀取 MAME 通用輸入是否按下（在 Tab 選單改鍵後立即生效）
-- Poll live MAME General Input sequence (reflects Tab-menu remaps immediately)
local function is_action_pressed(ioport, inp, action)
	local def = state.input_defs[action]
	if not def then return false end
	local seq = ioport:type_seq(def.type, def.player, "standard")
	if not seq then return false end
	return inp:seq_pressed(seq)
end

-- 判斷指定槽位是否為「場上存活且可控制」的敵方坦克（通用識別全遊戲所有車種）
-- Check whether a slot holds a live, controllable enemy vehicle (all vehicle types)
local function is_controllable(slot)
	local m = state.mem
	if not m or slot == nil or slot < 0 or slot >= RAM.ENEMY_SLOTS then
		return false
	end
	local base = slot_addr(slot)
	-- Bit 7 = 敵方載具啟用，低 7 位為車種 ID / Bit 7 = active enemy vehicle, low 7 bits = type ID
	local type_active = m:read_u8(base + RAM.OFF_TYPE_ACTIVE)
	if (type_active & 0x80) == 0 then
		return false
	end
	-- 排除已擊毀停用的幽靈槽位 / Exclude destroyed or inactive ghost slots
	local dead_flag = m:read_u8(base + RAM.OFF_DEAD_FLAG)
	if (dead_flag & 0x80) ~= 0 then
		return false
	end
	local alive_flag = m:read_u8(base + RAM.OFF_ALIVE_FLAG)
	if alive_flag == 0 then
		return false
	end
	local ready = m:read_u8(base + RAM.OFF_READY_FLAG)
	if (ready & 0x80) == 0 then
		return false
	end
	local x = m:read_u8(base + RAM.OFF_POS_X)
	local y = m:read_u8(base + RAM.OFF_POS_Y)
	if (x == 0 and y == 0) or x > RAM.PLAYFIELD_MAX_X or y > RAM.PLAYFIELD_MAX_Y then
		return false
	end
	return true
end

-- 偵測敵軍模擬是否處於活躍戰鬥中（過場／換關／標題／Game Over 時 +0x04 會完全靜止）
-- Detect whether active enemy combat simulation is running (+0x04 freezes on transition/title/Game Over)
local function update_sim_liveness()
	local m = state.mem
	local any_controllable = false
	local any_ticked = false

	for s = 0, RAM.ENEMY_SLOTS - 1 do
		if is_controllable(s) then
			any_controllable = true
			local base = slot_addr(s)
			-- 同時追蹤 +0x04 (移動計數) 與 +0x24 (開火／連發動作計數)，避免 0x83 連發車種原地蓄力時誤判為靜止
			-- Track both +0x04 (movement tick) and +0x24 (fire/burst anim timer) so stationary burst-firing tanks stay active
			local sig = (m:read_u8(base + RAM.OFF_TICK) << 8) | m:read_u8(base + RAM.OFF_FIRE_ANIM)
			if state.prev_ticks[s] ~= nil and state.prev_ticks[s] ~= sig then
				any_ticked = true
			end
			state.prev_ticks[s] = sig
		else
			state.prev_ticks[s] = nil
		end
	end

	if any_ticked then
		state.sim_idle_frames = 0
		state.sim_active = true
	else
		if any_controllable then
			state.sim_idle_frames = state.sim_idle_frames + 1
		else
			state.sim_idle_frames = RAM.SIM_IDLE_LIMIT + 1
		end
		if state.sim_idle_frames > RAM.SIM_IDLE_LIMIT then
			state.sim_active = false
		end
	end

	return state.sim_active
end

-- 從 start_slot 起往後循環尋找下一台可控敵方坦克 / Find next controllable enemy slot starting from start_slot
local function find_next_controllable(start_slot)
	local start = start_slot or 0
	for step = 0, RAM.ENEMY_SLOTS - 1 do
		local idx = (start + step) % RAM.ENEMY_SLOTS
		if is_controllable(idx) then
			return idx
		end
	end
	return nil
end

-- 計算目前畫面上共有幾台可控敵方坦克 / Count controllable enemy tanks currently on screen
local function count_controllable()
	local n = 0
	for i = 0, RAM.ENEMY_SLOTS - 1 do
		if is_controllable(i) then
			n = n + 1
		end
	end
	return n
end

-- 讀取方向輸入（支援鍵盤與搖桿，同時按住多鍵時優先最新按下的方向）
-- Poll directional inputs (keyboard/joystick; prioritizes most recently pressed key)
local function poll_direction(pressed, just_pressed)
	if just_pressed.UP then state.last_dir_key = "UP"
	elseif just_pressed.DOWN then state.last_dir_key = "DOWN"
	elseif just_pressed.LEFT then state.last_dir_key = "LEFT"
	elseif just_pressed.RIGHT then state.last_dir_key = "RIGHT"
	end

	if state.last_dir_key and pressed[state.last_dir_key] then
		return DIRS[state.last_dir_key]
	end

	-- 回退至目前仍有按住的方向 / Fall back to any currently held direction
	for _, name in ipairs({ "UP", "DOWN", "LEFT", "RIGHT" }) do
		if pressed[name] then
			state.last_dir_key = name
			return DIRS[name]
		end
	end

	state.last_dir_key = nil
	return nil
end

-- 供自動化測試腳本查詢內部狀態的唯讀介面 / Read-only handle for automated testing scripts
tankfrce_enemy._state = state
tankfrce_enemy._cfg = CFG

-- ============================================================
-- MAME 生命週期回呼 / MAME Lifecycle Callbacks
-- ============================================================
local function on_reset()
	state.enabled         = false
	state.mem             = nil
	state.screen          = nil
	state.prev_ticks      = {}
	state.sim_idle_frames = RAM.SIM_IDLE_LIMIT + 1
	state.sim_active      = false
	state.active_slot     = nil
	state.box_timer       = 0
	state.fire_cd         = 0
	state.fire_flash      = 0
	state.manual_dir      = nil
	state.last_dir_key    = nil
	state.fire_count      = 0

	if not is_supported_game() then
		return
	end

	local c117 = manager.machine.devices[":c117"]
	if not c117 or not c117.spaces["program"] then
		emu.print_error("[tankfrce_enemy] 無法取得 :c117 program 記憶體空間 / Failed to access :c117 program space")
		return
	end

	state.mem    = c117.spaces["program"]
	state.screen = manager.machine.screens[":screen"]
	bind_mame_inputs()

	state.enabled = true
	if CFG.DEBUG then
		emu.print_info(string.format(
			"[tankfrce_enemy] 已啟用 / Enabled (%s) | P%d B%d=Fire B%d=Switch | BOX_HIDE=%.2fs",
			tostring(emu.romname()), state.player_num, CFG.FIRE_BUTTON, CFG.SWITCH_BUTTON, CFG.BOX_HIDE_SECONDS))
	end
end

local function on_frame()
	if not state.enabled or not state.mem then
		return
	end

	-- 遞減冷卻、閃爍與鎖定框自動隱藏計時 / Tick down cooldown, flash, and box auto-hide timers
	if state.fire_cd > 0 then
		state.fire_cd = state.fire_cd - 1
	end
	if state.fire_flash > 0 then
		state.fire_flash = state.fire_flash - 1
	end
	if state.box_timer > 0 then
		state.box_timer = state.box_timer - 1
	end

	-- 讀取所有綁定動作的當前狀態與邊緣觸發狀態 / Poll all bound actions & compute rising edges
	local ioport = manager.machine.ioport
	local inp = manager.machine.input
	local pressed = {}
	local just_pressed = {}
	for _, action in ipairs({ "UP", "DOWN", "LEFT", "RIGHT", "FIRE", "SWITCH" }) do
		local cur = is_action_pressed(ioport, inp, action)
		pressed[action] = cur
		just_pressed[action] = cur and (not state.prev_pressed[action])
		state.prev_pressed[action] = cur
	end

	-- 0. 檢查戰鬥模擬是否活躍；若為標題、換關、過場或 Game Over，清空目標並隱藏畫面疊加
	-- 0. Check combat liveness; clear lock-on & hide overlay during title, stage transition, or Game Over
	if not update_sim_liveness() then
		state.active_slot  = nil
		state.box_timer    = 0
		state.fire_flash   = 0
		state.manual_dir   = nil
		state.last_dir_key = nil
		return
	end

	-- 1. 驗證當前目標；若不存在或已擊毀／離場，自動切換至下一台存活敵方坦克並重設顯示框計時
	-- 1. Validate current target; auto-switch to next alive enemy and reset box timer if lost
	if not is_controllable(state.active_slot) then
		local next_start = state.active_slot and ((state.active_slot + 1) % RAM.ENEMY_SLOTS) or 0
		local found = find_next_controllable(next_start)
		if found ~= state.active_slot then
			state.active_slot = found
			if found ~= nil then
				reset_box_timer()
			end
		end
	end

	-- 2. 切換按鈕邊緣觸發：循環切換畫面上任一可控敵方坦克並重新顯示鎖定框
	-- 2. Switch button rising edge: cycle to next controllable enemy and show lock-on box
	if just_pressed.SWITCH then
		local next_start = state.active_slot and ((state.active_slot + 1) % RAM.ENEMY_SLOTS) or 0
		local switched = find_next_controllable(next_start)
		if switched ~= nil then
			state.active_slot = switched
			reset_box_timer()
			if CFG.DEBUG then
				emu.print_info(string.format("[tankfrce_enemy] 切換鎖定 / Target -> slot #%d", switched))
			end
		end
	end

	-- 若全場無可控敵方坦克則直接返回 / Return early if no controllable enemy exists
	if state.active_slot == nil then
		state.manual_dir = nil
		return
	end

	local base = slot_addr(state.active_slot)
	local m = state.mem
	local cur_dir = m:read_u8(base + RAM.OFF_DIR)
	local fire_anim = m:read_u8(base + RAM.OFF_FIRE_ANIM)
	-- 判斷該坦克是否正處於開火／連發蓄力姿態（例如 0x83 連發車種會設 OFF_DIR Bit 7 並倒數 +0x24，期間 +0x21 必須維持 0x00）
	-- Check whether the tank is mid-fire/burst stance (e.g., type 0x83 sets OFF_DIR Bit 7 & ticks +0x24 while requiring +0x21 == 0x00)
	local in_fire_stance = (fire_anim > 0) or ((cur_dir & 0x80) ~= 0)

	-- 3. 方向接管：按住時覆寫方向碼（原版引擎自動阻擋穿牆）；放開時交回原版 AI
	-- 3. Direction override: hold to steer (native wall collision intact); release to hand back to AI
	local want_dir = poll_direction(pressed, just_pressed)
	state.manual_dir = want_dir
	if want_dir ~= nil and not in_fire_stance then
		m:write_u8(base + RAM.OFF_DIR, want_dir)
		-- 適度保持 AI 轉向計時器非 0，避免原版 AI 在玩家按住方向鍵期間隨機改向
		-- Keep AI turn timer > 2 while steering so native AI does not randomly turn away
		if m:read_u8(base + RAM.OFF_TURN_TIMER) <= 2 then
			m:write_u8(base + RAM.OFF_TURN_TIMER, 0x10)
		end
	end

	-- 4. 開火控制：關閉被選中坦克的原版自動開火，改由開火按鈕以冷卻節流觸發
	-- 4. Fire control: suppress native AI auto-fire on selected tank; fire manually with cooldown
	if pressed.FIRE and state.fire_cd == 0 and not in_fire_stance then
		-- 寫入 0x01 讓原版引擎於本幀／下一幀自然發射子彈（含原版砲口火花、音效與碰撞）
		-- Write 0x01 to trigger native engine shot (preserving muzzle flash, SFX, and collision)
		m:write_u8(base + RAM.OFF_FIRE_TIMER, 0x01)
		state.fire_cd    = math.max(1, CFG.FIRE_COOLDOWN_FRAMES)
		state.fire_flash = CFG.FIRE_FLASH_FRAMES
		state.fire_count = state.fire_count + 1
		if CFG.DEBUG then
			emu.print_info(string.format("[tankfrce_enemy] 手動開火 / Manual fire! slot #%d (total %d)",
				state.active_slot, state.fire_count))
		end
	elseif CFG.AUTO_FIRE_SUPPRESS and not in_fire_stance then
		-- 非手動觸發幀且非連發開火姿態時，將原版開火倒數維持在安全值，徹底抑制原版自動開火
		-- Hold fire timer at safe value to suppress auto-fire; skip first 2 frames after manual trigger and during active burst stance
		local just_fired = (state.fire_cd >= CFG.FIRE_COOLDOWN_FRAMES - 1)
		if not just_fired then
			m:write_u8(base + RAM.OFF_FIRE_TIMER, CFG.SUPPRESS_TIMER_VAL)
		end
	end
end

local function on_frame_done()
	if not state.enabled or not state.screen or not state.mem then
		return
	end

	-- 非正式作戰狀態（標題、換關、過場、Game Over）或無鎖定目標時，保持畫面完全乾淨
	-- Keep screen completely clean outside active combat (title, stage transition, Game Over)
	if not state.sim_active or state.active_slot == nil or not is_controllable(state.active_slot) then
		return
	end

	local scr = state.screen
	local base = slot_addr(state.active_slot)
	local box_visible = (CFG.BOX_HIDE_SECONDS == 0) or (state.box_timer > 0)
	local box_color = (state.fire_flash > 0) and CFG.BOX_FLASH_COLOR or CFG.BOX_COLOR

	-- 僅於鎖定框可見期間繪製外描邊與主鎖定框（隱藏期間開火保持隱藏）
	-- Draw lock-on box only while visible (stays hidden when firing after auto-hide)
	if box_visible then
		local raw_x = state.mem:read_u8(base + RAM.OFF_POS_X)
		local raw_y = state.mem:read_u8(base + RAM.OFF_POS_Y)
		local cx = raw_x + CFG.SPRITE_OFFSET_X
		local cy = raw_y + CFG.SPRITE_OFFSET_Y
		local r = CFG.BOX_HALF_SIZE

		scr:draw_box(cx - r - 1, cy - r - 1, cx + r + 1, cy + r + 1, CFG.BOX_OUTLINE_COLOR, 0x00000000)
		scr:draw_box(cx - r,     cy - r,     cx + r,     cy + r,     box_color,             0x00000000)
	end

	-- 正式作戰時於左上角顯示精簡狀態列 / Compact top-left HUD during active combat
	if CFG.HUD_ENABLED then
		local cur_dir = state.mem:read_u8(base + RAM.OFF_DIR)
		local arrow = DIR_ARROW[cur_dir & 0x03] or "?"
		local mode = (state.manual_dir ~= nil) and "MAN" or "AI"
		local cd_str = (state.fire_cd == 0) and "RDY" or string.format("%02d", state.fire_cd)
		local total = count_controllable()
		local hud_color = (state.fire_flash > 0) and CFG.BOX_FLASH_COLOR or CFG.BOX_COLOR
		local hud_text = string.format("P%d:T%d/%d %s[%s] R:%s",
			state.player_num, state.active_slot + 1, total, arrow, mode, cd_str)
		scr:draw_text(CFG.HUD_X, CFG.HUD_Y, hud_text, hud_color, 0xCC000000)
	end
end

-- ============================================================
-- 外掛入口（務必以模組層級變數保存訂閱，避免被 Lua GC 回收）
-- Plugin Entry Point (retain subscriptions at module scope to avoid Lua GC)
-- ============================================================
local reset_sub, frame_sub

function tankfrce_enemy.startplugin()
	reset_sub = emu.add_machine_reset_notifier(on_reset)
	frame_sub = emu.add_machine_frame_notifier(on_frame)
	emu.register_frame_done(on_frame_done, "tankfrce_enemy_hud")
end

return exports
