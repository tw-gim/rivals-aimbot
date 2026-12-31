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

print("[Client] Main.client.lua loaded")
