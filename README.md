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

## 管理員體驗模式

伺服器端 `AdminDemo.server.lua` 提供遊戲建立者專用的測試指令：

- `!god`：無敵模式開／關
- `!speed`：加速開／關
- `!jump`：高跳開／關
- `!reset`：恢復正常數值

這些功能由伺服器控制，只在自己的遊戲裡生效。

## 注意：Rojo 同步範圍

`default.project.json` 只管理三個指定的 Script：`AdminDemo`、`Main` 和 `Shared/Config`。這樣 Rojo 同步時不會刪除 Studio 裡其他自己加的檔案。之後要新增由 Rojo 管理的檔案，再把那個檔案明確加進 `default.project.json`。
