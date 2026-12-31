-- 管理員體驗模式（伺服器端）
-- 只在自己的遊戲裡生效，由伺服器檢查權限後才開啟功能。

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local enabled = {}

local function isAdmin(player)
	if player.UserId == game.CreatorId then
		return true
	end
	return Config.ExtraAdmins[player.UserId] == true
end

local function humanoidOf(player)
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function resetStats(player)
	local humanoid = humanoidOf(player)
	if not humanoid then
		return
	end
	enabled[player.UserId] = {}
	humanoid.MaxHealth = Config.NormalMaxHealth
	humanoid.Health = math.min(humanoid.Health, humanoid.MaxHealth)
	humanoid.WalkSpeed = Config.NormalWalkSpeed
	humanoid.UseJumpPower = true
	humanoid.JumpPower = Config.NormalJumpPower
end

local function handleCommand(player, message)
	if not isAdmin(player) then
		return
	end

	local humanoid = humanoidOf(player)
	if not humanoid then
		return
	end

	local state = enabled[player.UserId] or {}
	enabled[player.UserId] = state

	local command = string.lower(message)

	if command == "!god" then
		state.god = not state.god
		humanoid.MaxHealth = state.god and Config.GodMaxHealth or Config.NormalMaxHealth
		humanoid.Health = humanoid.MaxHealth
	elseif command == "!speed" then
		state.speed = not state.speed
		humanoid.WalkSpeed = state.speed and Config.FastWalkSpeed or Config.NormalWalkSpeed
	elseif command == "!jump" then
		state.jump = not state.jump
		humanoid.UseJumpPower = true
		humanoid.JumpPower = state.jump and Config.HighJumpPower or Config.NormalJumpPower
	elseif command == "!reset" then
		resetStats(player)
	end
end

Players.PlayerAdded:Connect(function(player)
	player.Chatted:Connect(function(message)
		handleCommand(player, message)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	enabled[player.UserId] = nil
end)

-- 無敵模式開啟時持續補滿血量
task.spawn(function()
	while true do
		task.wait(0.2)
		for _, player in Players:GetPlayers() do
			local state = enabled[player.UserId]
			local humanoid = humanoidOf(player)
			if state and state.god and humanoid and humanoid.Health > 0 then
				humanoid.Health = humanoid.MaxHealth
			end
		end
	end
end)

print("[Server] AdminDemo.server.lua loaded")
