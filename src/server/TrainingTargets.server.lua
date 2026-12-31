--[[
	訓練場靶子（伺服器端）

	只在訓練場（Config.TrainingPlaceIds）或 Studio 測試時啟用。
	會在出生點前方生成一排假人靶子：
	- 用武器打假人，或直接點假人，都會扣血
	- 打倒假人後，擊倒者的 TrainingHits 屬性 +1
	- 假人倒下幾秒後會在原位置附近重新生成

	命中數存在玩家屬性 TrainingHits，客戶端 GUI 會顯示出來。
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local isTrainingPlace = Config.TrainingPlaceIds[game.PlaceId] == true
if not isTrainingPlace and not RunService:IsStudio() then
	print("[TrainingTargets] 不是訓練場，靶子不啟用")
	return
end

-- 靶子生成基準點：第一個 SpawnLocation 前方，沒有出生點就用原點前方
local function getBaseCFrame(): CFrame
	for _, descendant in workspace:GetDescendants() do
		if descendant:IsA("SpawnLocation") then
			return descendant.CFrame * CFrame.new(0, 0, -30)
		end
	end
	return CFrame.new(0, 3, -30)
end

local folder = workspace:FindFirstChild("TrainingTargets")
if folder then
	folder:Destroy()
end
folder = Instance.new("Folder")
folder.Name = "TrainingTargets"
folder.Parent = workspace

local function creditHit(userId: number?)
	if not userId then
		return
	end
	local player = Players:GetPlayerByUserId(userId)
	if player then
		player:SetAttribute("TrainingHits", (player:GetAttribute("TrainingHits") or 0) + 1)
	end
end

-- 記錄每個靶子的基準位置，讓它可以左右移動
local movingTargets: { { root: BasePart, head: BasePart, basePosition: Vector3, phase: number } } = {}

RunService.Heartbeat:Connect(function()
	if Config.TargetMoveRange <= 0 then
		return
	end
	local now = os.clock()
	for _, target in movingTargets do
		if target.root.Parent then
			local offset = math.sin(now * Config.TargetMoveSpeed + target.phase) * Config.TargetMoveRange
			target.root.Position = target.basePosition + Vector3.new(offset, 0, 0)
			target.head.Position = target.basePosition + Vector3.new(offset, 1.8, 0)
		end
	end
end)

local spawnTarget: (number) -> ()

spawnTarget = function(slot: number)
	local base = getBaseCFrame()
	local offsetX = (slot - (Config.TargetCount + 1) / 2) * 8
	local position = (base * CFrame.new(offsetX, 3, -math.random(0, 10))).Position

	local model = Instance.new("Model")
	model.Name = "TargetDummy"

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2, 2, 1)
	root.Position = position
	root.Anchored = true
	root.Color = Color3.fromRGB(255, 170, 60)
	root.Material = Enum.Material.SmoothPlastic
	root.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(1.4, 1.4, 1.4)
	head.Position = position + Vector3.new(0, 1.8, 0)
	head.Anchored = true
	head.Color = Color3.fromRGB(255, 220, 180)
	head.Material = Enum.Material.SmoothPlastic
	head.Parent = model

	local humanoid = Instance.new("Humanoid")
	humanoid.MaxHealth = Config.TargetHealth
	humanoid.Health = Config.TargetHealth
	humanoid.DisplayName = "靶子"
	humanoid.Parent = model

	model.PrimaryPart = root
	model.Parent = folder
	table.insert(movingTargets, {
		root = root,
		head = head,
		basePosition = position,
		phase = slot * 1.3,
	})

	-- 沒有武器時也能點假人練習：點一下扣一半血
	for _, part in { root, head } do
		local click = Instance.new("ClickDetector")
		click.MaxActivationDistance = 200
		click.Parent = part
		click.MouseClick:Connect(function(player)
			model:SetAttribute("LastHitBy", player.UserId)
			humanoid:TakeDamage(Config.TargetHealth / 2)
		end)
	end

	-- 被武器打中時，記下最後攻擊者（武器系統有寫 creator 標籤時）
	humanoid.Died:Connect(function()
		local creator = humanoid:FindFirstChild("creator")
		local userId = model:GetAttribute("LastHitBy")
		if creator and creator:IsA("ObjectValue") and creator.Value then
			userId = creator.Value.UserId
		end
		creditHit(userId)
		task.delay(Config.TargetRespawnSeconds, function()
			model:Destroy()
			spawnTarget(slot)
		end)
	end)
end

for slot = 1, Config.TargetCount do
	spawnTarget(slot)
end

local function onPlayerAdded(player: Player)
	if player:GetAttribute("TrainingHits") == nil then
		player:SetAttribute("TrainingHits", 0)
	end
end

for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end
Players.PlayerAdded:Connect(onPlayerAdded)

print("[TrainingTargets] 靶子已生成，共 " .. Config.TargetCount .. " 個")
