# My Roblox Game

這是一個用 Rojo 管理的 Roblox 遊戲專案骨架，程式碼放在 GitHub，用 VS Code 編輯，再同步到 Roblox Studio。

## 結構

- `src/server/`：伺服器端 Script，會同步到 ServerScriptService
- `src/client/`：客戶端 LocalScript，會同步到 StarterPlayerScripts
- `src/shared/`：共用 ModuleScript，會同步到 ReplicatedStorage/Shared
- `default.project.json`：Rojo 專案設定

## 使用方式

1. 安裝 Rojo（VS Code 擴充功能與 Studio 外掛）
2. 在專案資料夾執行 `rojo serve`
3. 在 Roblox Studio 開啟 Rojo 外掛並連線同步
4. 修改程式碼後用 Git commit / push 到 GitHub

## 體驗模式（訓練場／管理員）

伺服器端 `AdminDemo.server.lua` 提供體驗功能，由伺服器依場所決定誰能使用：

- **訓練場**：把訓練場的 PlaceId 填進 `src/shared/Config.lua` 的 `TrainingPlaceIds`，該場所裡每位玩家都能使用。
- **其他場所（例如正式對戰）**：只有遊戲建立者與 `Config.ExtraAdmins` 裡的管理員能使用。

### 快捷鍵（不用打指令）

| 按鍵 | 功能 |
| --- | --- |
| G | 無敵開／關 |
| H | 加速開／關 |
| J | 高跳開／關 |
| K | 全部重置 |

### 聊天指令（備用）

- `!god`：無敵模式開／關
- `!speed`：加速開／關
- `!jump`：高跳開／關
- `!reset`：恢復正常數值

快捷鍵與指令都只把指令名稱送給伺服器，伺服器檢查場所與權限後才生效。這些功能只在自己的遊戲裡運作。

## 注意：Rojo 同步範圍

`default.project.json` 只管理三個指定的 Script：`AdminDemo`、`Main` 和 `Shared/Config`。這樣 Rojo 同步時不會刪除 Studio 裡其他自己加的檔案。之後要新增由 Rojo 管理的檔案，再把那個檔案明確加進 `default.project.json`。
