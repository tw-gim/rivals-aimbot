--[[
	客戶端入口（LocalScript）

	這個檔案會同步到 StarterPlayerScripts，只在玩家自己的裝置上執行。
	適合放在這裡的東西：
	- GUI 選單的顯示與按鈕點擊
	- 鍵盤、滑鼠、觸控輸入
	- 鏡頭與畫面效果

	不適合只放在這裡的東西：
	- 血量、速度、傷害等會影響遊戲公平性的數值
	- 發獎勵、扣貨幣、判定勝負

	上面那些要透過 RemoteEvent 通知伺服器，由伺服器檢查後再處理，
	這樣玩家自己改客戶端程式也沒辦法直接作弊。
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

-- ===== 體驗模式快捷鍵 =====
-- G：無敵開／關
-- H：加速開／關
-- J：高跳開／關
-- K：全部重置
--
-- 按鍵只負責送出指令名稱，真正開不開啟由伺服器決定：
-- 訓練場裡所有玩家都能用，正式對戰只有管理員能用。
local HOTKEYS: { [Enum.KeyCode]: string } = {
	[Enum.KeyCode.G] = "!god",
	[Enum.KeyCode.H] = "!speed",
	[Enum.KeyCode.J] = "!jump",
	[Enum.KeyCode.K] = "!reset",
}

local commandRemote = ReplicatedStorage:WaitForChild("AdminDemoCommand", 10)

if commandRemote then
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		-- 正在打字聊天時不要觸發快捷鍵
		if gameProcessed then
			return
		end

		local command = HOTKEYS[input.KeyCode]
		if command then
			commandRemote:FireServer(command)
		end
	end)
else
	warn("[Client] 找不到 AdminDemoCommand，快捷鍵未啟用")
end

-- ===== 體驗模式 GUI（手機也能按）=====
-- 只有伺服器說可以用的玩家（訓練場或管理員）才會看到按鈕。
local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TrainingGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local hitsLabel = Instance.new("TextLabel")
hitsLabel.AnchorPoint = Vector2.new(0.5, 0)
hitsLabel.Position = UDim2.new(0.5, 0, 0, 10)
hitsLabel.Size = UDim2.fromOffset(220, 32)
hitsLabel.BackgroundTransparency = 0.4
hitsLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
hitsLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
hitsLabel.Font = Enum.Font.GothamBold
hitsLabel.TextSize = 18
hitsLabel.Parent = screenGui

local function refreshHits()
	hitsLabel.Text = "訓練擊倒：" .. tostring(localPlayer:GetAttribute("TrainingHits") or 0)
end
localPlayer:GetAttributeChangedSignal("TrainingHits"):Connect(refreshHits)
refreshHits()

local buttonBar = Instance.new("Frame")
buttonBar.AnchorPoint = Vector2.new(0.5, 1)
buttonBar.Position = UDim2.new(0.5, 0, 1, -16)
buttonBar.Size = UDim2.fromOffset(360, 48)
buttonBar.BackgroundTransparency = 1
buttonBar.Parent = screenGui

local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Padding = UDim.new(0, 8)
layout.Parent = buttonBar

local BUTTONS = {
	{ text = "無敵 G", command = "!god" },
	{ text = "加速 H", command = "!speed" },
	{ text = "高跳 J", command = "!jump" },
	{ text = "重置 K", command = "!reset" },
}

for _, info in BUTTONS do
	local button = Instance.new("TextButton")
	button.Size = UDim2.fromOffset(84, 48)
	button.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 16
	button.Text = info.text
	button.Parent = buttonBar
	button.Activated:Connect(function()
		if commandRemote then
			commandRemote:FireServer(info.command)
		end
	end)
end

local function refreshVisibility()
	local canUse = localPlayer:GetAttribute("CanUseDemo") == true
	buttonBar.Visible = canUse
	hitsLabel.Visible = canUse
end
localPlayer:GetAttributeChangedSignal("CanUseDemo"):Connect(refreshVisibility)
refreshVisibility()

print("[Client] Main.client.lua loaded")
