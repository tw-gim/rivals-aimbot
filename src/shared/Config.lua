--[[
	共用設定（ModuleScript）

	這個檔案會同步到 ReplicatedStorage/Shared，
	伺服器端和客戶端都可以 require 它。
	所有可調整的數值集中放這裡，之後改平衡不用去翻邏輯程式碼。
]]

local Config = {
	-- 額外管理員的 UserId 填在這裡，例如：[12345678] = true
	-- 遊戲建立者不用填，本來就有權限。
	ExtraAdmins = {},

	-- 訓練場的 PlaceId 填在這裡，例如：[1234567890] = true
	-- 在訓練場裡，每位玩家都可以使用體驗指令（!god、!speed、!jump、!reset）。
	-- 不在清單裡的場所（例如正式對戰），就只有管理員能用。
	-- PlaceId 可以在 Studio 的 Game Settings 或遊戲網址裡找到。
	TrainingPlaceIds = {},

	-- 移動速度：Normal 是平常的速度，Fast 是 !speed 開啟時的速度
	NormalWalkSpeed = 16,
	FastWalkSpeed = 50,

	-- 跳躍力道：Normal 是平常的力道，High 是 !jump 開啟時的力道
	NormalJumpPower = 50,
	HighJumpPower = 100,

	-- 血量上限：Normal 是平常的上限，God 是 !god 開啟時的上限
	NormalMaxHealth = 100,
	GodMaxHealth = 9999,

	-- 訓練場靶子：數量、血量、倒下後幾秒重生
	TargetCount = 5,
	TargetHealth = 100,
	TargetRespawnSeconds = 2,

	-- 移動靶：左右移動的範圍（格）與速度，設 0 就是固定靶
	TargetMoveRange = 3,
	TargetMoveSpeed = 1.2,
}

-- 凍結設定表，避免執行時被其他程式不小心改掉。
-- 要改數值請直接改這個檔案，不要在其他程式裡修改 Config。
table.freeze(Config.ExtraAdmins)
table.freeze(Config.TrainingPlaceIds)
return table.freeze(Config)
