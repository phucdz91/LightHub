-- =====================================================
--  LightHub v2.2 | Ném thức ăn cho động vật
--  Creator: LightDev
--  FIXED: Lỗi getgenv
-- =====================================================

-- KIỂM TRA MÔI TRƯỜNG / ENVIRONMENT CHECK
local gameEnv = game -- Delta Executor dùng trực tiếp game
if not gameEnv then
    print("❌ Lỗi: Không tìm thấy game! Hãy vào Roblox game trước!")
    return
end

local Players = gameEnv:GetService("Players")
local plr = Players.LocalPlayer

-- Đợi nhân vật load
repeat wait() until plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")

-- =====================================================
--  CẤU HÌNH / CONFIG
-- =====================================================

local config = {
    language = "vi", -- "vi" hoặc "en"
    speedBoost = 2.0,
    autoThrow = true,
    infiniteFood = true,
    antiBan = true
}

-- =====================================================
--  NGÔN NGỮ / LANGUAGE
-- =====================================================

local lang = {
    vi = {
        title = "🎯 LIGHT HUB",
        creator = "👤 Creator: LightDev",
        version = "📌 Version: 2.2",
        features = "📋 TÍNH NĂNG:",
        speed = "   • Speed Boost: x" .. config.speedBoost,
        auto = "   • Auto Throw: Bật",
        food = "   • Infinite Food: Bật",
        anti = "   • Anti-Ban: Bật",
        loaded = "✅ LightHub đã tải thành công!",
        warning = "⚠️ Dùng vừa phải để tránh bị phát hiện!"
    },
    en = {
        title = "🎯 LIGHT HUB",
        creator = "👤 Creator: LightDev",
        version = "📌 Version: 2.2",
        features = "📋 FEATURES:",
        speed = "   • Speed Boost: x" .. config.speedBoost,
        auto = "   • Auto Throw: Enabled",
        food = "   • Infinite Food: Enabled",
        anti = "   • Anti-Ban: Enabled",
        loaded = "✅ LightHub loaded successfully!",
        warning = "⚠️ Use moderately to avoid detection!"
    }
}

local function L(key)
    return lang[config.language][key] or lang.en[key]
end

-- =====================================================
--  UI / GIAO DIỆN
-- =====================================================

local function showUI()
    print("")
    print("========================================")
    print(L("title"))
    print(L("creator"))
    print(L("version"))
    print("========================================")
    print(L("features"))
    print(L("speed"))
    print(L("auto"))
    print(L("food"))
    print(L("anti"))
    print("========================================")
    print(L("loaded"))
    print(L("warning"))
    print("========================================")
    print("")
end

-- =====================================================
--  ANTI-BAN / CHỐNG BAN
-- =====================================================

local vu = gameEnv:GetService("VirtualUser")
local ts = gameEnv:GetService("TeleportService")

-- Chống AFK
local function antiAFK()
    spawn(function()
        while config.antiBan do
            pcall(function()
                vu:CaptureController()
                vu:ClickButton2(Vector2.new())
                local char = plr.Character
                if char and char.HumanoidRootPart then
                    char.HumanoidRootPart.CFrame = char.HumanoidRootPart.CFrame + 
                        Vector3.new(math.random(-2,2)/10, 0, math.random(-2,2)/10)
                end
            end)
            wait(math.random(180, 300))
        end
    end)
end

-- Auto server hop
local function serverHop()
    plr:KickConnect(function(reason)
        if reason and config.antiBan then
            local bad = {"hack", "exploit", "ban", "kick", "cheat"}
            for _, v in ipairs(bad) do
                if reason:lower():find(v) then
                    pcall(function()
                        ts:Teleport(gameEnv.PlaceId)
                    end)
                    break
                end
            end
        end
    end)
end

-- Chống teleport detection
local function antiTeleport()
    local lastPos
    gameEnv:GetService("RunService").RenderStepped:Connect(function()
        pcall(function()
            local root = plr.Character and plr.Character.HumanoidRootPart
            if root then
                if lastPos and (root.Position - lastPos).Magnitude > 50 then
                    root.CFrame = CFrame.new(lastPos)
                end
                lastPos = root.Position
            end
        end)
    end)
end

-- =====================================================
--  TÍNH NĂNG CHÍNH / MAIN FEATURES
-- =====================================================

-- Tìm động vật
local function findAnimal()
    local nearest, dist = nil, 30
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v.PrimaryPart then
            local name = v.Name:lower()
            if name:find("animal") or name:find("zoo") or name:find("creature") then
                local d = (v.PrimaryPart.Position - plr.Character.HumanoidRootPart.Position).Magnitude
                if d < dist then
                    nearest, dist = v, d
                end
            end
        end
    end
    return nearest
end

-- Speed Boost
local function speedBoost()
    spawn(function()
        while true do
            pcall(function()
                local char = plr.Character
                if char then
                    local humanoid = char:FindFirstChildOfClass("Humanoid")
                    if humanoid then
                        humanoid.WalkSpeed = math.min(16 * config.speedBoost, 25)
                        humanoid.JumpPower = math.min(50 * config.speedBoost, 75)
                    end
                end
            end)
            wait(1)
        end
    end)
end

-- Auto Throw
local function autoThrow()
    spawn(function()
        while config.autoThrow do
            pcall(function()
                local animal = findAnimal()
                if animal and animal.PrimaryPart then
                    plr.Character.HumanoidRootPart.CFrame = CFrame.new(
                        plr.Character.HumanoidRootPart.Position,
                        animal.PrimaryPart.Position
                    )
                    
                    for _, v in pairs(gameEnv:GetService("ReplicatedStorage"):GetDescendants()) do
                        if v:IsA("RemoteEvent") then
                            local name = v.Name:lower()
                            if name:find("throw") or name:find("feed") then
                                v:FireServer(animal.PrimaryPart.Position, "Meat", plr.Name)
                            end
                        end
                    end
                end
            end)
            wait(math.random(5, 15) / 100)
        end
    end)
end

-- Infinite Food
local function infiniteFood()
    spawn(function()
        while config.infiniteFood do
            pcall(function()
                for _, v in pairs(plr.Backpack:GetChildren()) do
                    if v:IsA("Tool") then
                        local name = v.Name:lower()
                        if name:find("food") or name:find("meat") then
                            local ammo = v:FindFirstChild("Ammo") or v:FindFirstChild("Amount")
                            if ammo and ammo.Value < 50 then
                                ammo.Value = 50
                            end
                        end
                    end
                end
            end)
            wait(5)
        end
    end)
end

-- =====================================================
--  KHỞI CHẠY / INITIALIZE
-- =====================================================

showUI()

if config.antiBan then
    antiAFK()
    serverHop()
    antiTeleport()
end

speedBoost()
if config.autoThrow then autoThrow() end
if config.infiniteFood then infiniteFood() end

plr:GetPropertyChangedSignal("Character"):Connect(function()
    wait(1)
    speedBoost()
end)

-- =====================================================
--  CREDITS / GHI CHÚ
-- =====================================================
--  LightHub v2.2
--  Made by LightDev
--  Cảm ơn bạn đã sử dụng!
--  Thanks for using LightHub!
-- =====================================================
