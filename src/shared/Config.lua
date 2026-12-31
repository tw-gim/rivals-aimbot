-- 共用設定。數值集中放這裡，之後調整不用去改邏輯程式碼。

local Config = {
	-- 額外管理員的 UserId 填在這裡，例如：[12345678] = true
	ExtraAdmins = {},
	NormalWalkSpeed = 16,
	FastWalkSpeed = 50,
	NormalJumpPower = 50,
	HighJumpPower = 100,
	NormalMaxHealth = 100,
	GodMaxHealth = 9999,
}

-- 凍結設定表，避免執行時被其他程式不小心改掉
table.freeze(Config.ExtraAdmins)
return table.freeze(Config)
