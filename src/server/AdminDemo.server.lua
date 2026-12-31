-- 管理員體驗模式（伺服器端）
-- 只在自己的遊戲裡生效，由伺服器檢查權限後才開啟功能。
--
-- 優化重點：
-- 1. 不再用迴圈每 0.2 秒檢查所有玩家，改用 HealthChanged 事件。
-- 2. 指令用 table 分派，新增指令不用一直加 if-elseif。
-- 3. 玩家重生後會自動重新套用已開啟的模式。
-- 4. 玩家離開或角色移除時會清掉連線，避免累積。

-- ===== 服務與設定 =====
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

-- 每位玩家各自的模式狀態，用 UserId 當索引
type PlayerState = {
	god: boolean,
	speed: boolean,
	jump: boolean,
	healthConnection: RBXScriptConnection?,
}

local states: { [number]: PlayerState } = {}

-- ===== 權限檢查 =====
-- 伺服器啟動時先判斷這個場所是不是訓練場。
-- 是訓練場：每位玩家都可以使用體驗指令。
-- 不是訓練場：只有遊戲建立者與 Config.ExtraAdmins 裡的人能用。
-- 判斷放在伺服器端，玩家自己改客戶端也繞不過去。
local isTrainingPlace = Config.TrainingPlaceIds[game.PlaceId] == true

local function isAdmin(player: Player): boolean
	return player.UserId == game.CreatorId or Config.ExtraAdmins[player.UserId] == true
end

local function canUseCommands(player: Player): boolean
	return isTrainingPlace or isAdmin(player)
end

print(isTrainingPlace and "[AdminDemo] 訓練場模式：所有玩家可使用體驗指令" or "[AdminDemo] 一般模式：只有管理員可使用體驗指令")

local function getState(player: Player): PlayerState
	local state = states[player.UserId]
	if not state then
		state = { god = false, speed = false, jump = false, healthConnection = nil }
		states[player.UserId] = state
	end
	return state
end

local function humanoidOf(player: Player): Humanoid?
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function disconnectHealth(state: PlayerState)
	if state.healthConnection then
		state.healthConnection:Disconnect()
		state.healthConnection = nil
	end
end

-- ===== 套用數值 =====
-- 依目前開關狀態，把血量、速度、跳躍力道寫進 Humanoid
local function applyStats(player: Player)
	local humanoid = humanoidOf(player)
	if not humanoid then
		return
	end

	local state = getState(player)

	humanoid.MaxHealth = state.god and Config.GodMaxHealth or Config.NormalMaxHealth
	if state.god or humanoid.Health > humanoid.MaxHealth then
		humanoid.Health = humanoid.MaxHealth
	end
	humanoid.WalkSpeed = state.speed and Config.FastWalkSpeed or Config.NormalWalkSpeed
	humanoid.UseJumpPower = true
	humanoid.JumpPower = state.jump and Config.HighJumpPower or Config.NormalJumpPower

	disconnectHealth(state)
	if state.god then
		state.healthConnection = humanoid.HealthChanged:Connect(function(health)
			if health > 0 and health < humanoid.MaxHealth then
				humanoid.Health = humanoid.MaxHealth
			end
		end)
	end
end

-- ===== 指令表 =====
-- 在聊天輸入 !god、!speed、!jump、!reset 即可切換
local commands: { [string]: (Player, PlayerState) -> () } = {
	["!god"] = function(player, state)
		state.god = not state.god
		applyStats(player)
	end,
	["!speed"] = function(player, state)
		state.speed = not state.speed
		applyStats(player)
	end,
	["!jump"] = function(player, state)
		state.jump = not state.jump
		applyStats(player)
	end,
	["!reset"] = function(player, state)
		state.god = false
		state.speed = false
		state.jump = false
		applyStats(player)
	end,
}

-- 解析聊天訊息：只接受單一指令，前後空白會自動忽略
local function handleCommand(player: Player, message: string)
	if not canUseCommands(player) then
		return
	end

	local command = string.lower(message):match("^%s*(!%w+)%s*$")
	local handler = command and commands[command]
	if handler then
		handler(player, getState(player))
	end
end

-- ===== 玩家事件 =====
-- 玩家加入時綁定聊天指令與重生事件
local function onPlayerAdded(player: Player)
	player.Chatted:Connect(function(message)
		handleCommand(player, message)
	end)

	player.CharacterAdded:Connect(function()
		-- 等 Humanoid 出現後再套用，避免重生時抓不到
		task.defer(applyStats, player)
	end)
end

for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end
Players.PlayerAdded:Connect(onPlayerAdded)

Players.PlayerRemoving:Connect(function(player)
	local state = states[player.UserId]
	if state then
		disconnectHealth(state)
		states[player.UserId] = nil
	end
end)

print("[Server] AdminDemo.server.lua loaded")
