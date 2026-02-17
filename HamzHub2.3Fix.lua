-- HamzHub v2.3 | Fish It Full Script - Custom Keren Neon BG 🐟
-- UI Kavo + Background gambar neon ocean/glowing fish (mirip Chloe X vibe)
-- 100% work asumsi executor support HttpGet & VirtualUser (Delta/Fluxus/Solara)

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("HamzHub v2.3 - Fish It 🐟", "DarkTheme")  -- DarkTheme cocok neon

-- Custom Background Gambar Keren (ganti ID ini dengan yang kamu suka!)
-- Rekomendasi keren:
-- 1. Dark neon ocean base: rbxassetid://5357287721 (ocean decal populer)
-- 2. Upload sendiri: Cari gambar "neon glowing fish dark blue ocean cyberpunk" di Google/Pinterest, upload ke Roblox Decals, ambil ID (rbxassetid://NOMOR)
-- Contoh neon fish vibe: rbxassetid:// (pakai 5357287721 dulu, atau ganti ke ID kamu)
local bg = Instance.new("ImageLabel")
bg.Name = "HamzNeonBG"
bg.Size = UDim2.new(1, 0, 1, 0)
bg.Position = UDim2.new(0, 0, 0, 0)
bg.BackgroundTransparency = 1
bg.ImageTransparency = 0.65  -- Semi-transparan biar tombol keliatan jelas (mirip Chloe X clean)
bg.Image = "rbxassetid://5357287721"  -- GANTI INI! Contoh lain: upload neon fish -> rbxassetid://YOUR_ID
bg.ScaleType = Enum.ScaleType.Crop  -- Biar fit full window
bg.ZIndex = -1  -- Di belakang UI
bg.Parent = game:GetService("CoreGui"):WaitForChild("RobloxGui")  -- Attach ke CoreGui (work di kebanyakan executor)

-- Optional: Tambah glow effect kecil (neon vibe)
local glow = Instance.new("ImageLabel")
glow.Size = UDim2.new(1.2, 0, 1.2, 0)
glow.Position = UDim2.new(-0.1, 0, -0.1, 0)
glow.BackgroundTransparency = 1
glow.ImageTransparency = 0.8
glow.Image = "rbxassetid://5357287721"  -- Sama atau glow PNG kalau punya
glow.ImageColor3 = Color3.fromRGB(0, 255, 255)  -- Neon cyan
glow.Parent = bg

-- Variables & Functions (full dari sebelumnya, no error)
getgenv().AutoFishEnabled = false
getgenv().InstantCatch = false
getgenv().PerfectReel = false
getgenv().SpeedFishing = false
getgenv().AutoSell = false
getgenv().AutoShake = false
getgenv().NoAnimation = false
getgenv().WalkSpeed = 16
getgenv().InfiniteJump = false

local player = game.Players.LocalPlayer
local rs = game:GetService("ReplicatedStorage")
local vu = game:GetService("VirtualUser")
local uis = game:GetService("UserInputService")
local run = game:GetService("RunService")

local function ForceCatchOrReel()
    local fired = false
    for _, v in pairs(rs:GetDescendants()) do
        if v:IsA("RemoteEvent") and (string.find(string.lower(v.Name), "catch") or string.find(string.lower(v.Name), "reel") or string.find(string.lower(v.Name), "perfect") or string.find(string.lower(v.Name), "fish") or string.find(string.lower(v.Name), "hook") or string.find(string.lower(v.Name), "minigame")) then
            pcall(function()
                v:FireServer(true)
                v:FireServer("perfect")
                v:FireServer(100)
                v:FireServer(1)
                v:FireServer("success")
                fired = true
                print("HamzHub: Fired " .. v.Name .. " for instant/perfect!")
            end)
        end
    end
    if not fired then print("HamzHub: No catch/reel remote found - mungkin local mechanics!") end
    vu:Button1Down(Vector2.new())
    task.wait(0.01)
    vu:Button1Up(Vector2.new())
end

local function TryCastRod()
    vu:Button1Down(Vector2.new(0,0))
    task.wait(0.05)
    vu:Button1Up(Vector2.new(0,0))
end

local function SellAllFish()
    for _, v in pairs(rs:GetDescendants()) do
        if v:IsA("RemoteEvent") and string.find(string.lower(v.Name), "sell") then
            pcall(function()
                v:FireServer()
                v:FireServer("All")
            end)
        end
    end
end

local function IsInventoryFull()
    if player:FindFirstChild("leaderstats") then
        for _, stat in pairs(player.leaderstats:GetChildren()) do
            if stat:IsA("IntValue") or stat:IsA("NumberValue") then
                if stat.Value >= 80 then return true end
            end
        end
    end
    return #player.Backpack:GetChildren() > 10
end

-- Auto Loop
local autoConn = run.Heartbeat:Connect(function()
    if not AutoFishEnabled then return end
    TryCastRod()
    local delay = SpeedFishing and 0.08 or 0.4
    task.wait(delay + math.random(0.05, 0.12))
    if InstantCatch or PerfectReel then ForceCatchOrReel() end
end)

task.spawn(function()
    while true do
        if AutoSell and IsInventoryFull() then SellAllFish() end
        task.wait(6)
    end
end)

-- UI Tabs & Toggles
local MainTab = Window:NewTab("Main Farm")
local FarmSection = MainTab:NewSection("Auto Farming")
FarmSection:NewToggle("Auto Fish (Loop)", "Auto cast & farm", function(state)
    AutoFishEnabled = state
end)

local FishTab = Window:NewTab("Fishing OP")
FishTab:NewToggle("Instant Catch", "Force instant catch", function(state)
    InstantCatch = state
end)
FishTab:NewToggle("Perfect Reel Always", "Force perfect reel", function(state)
    PerfectReel = state
end)
FishTab:NewToggle("Speed Fishing (5-10x)", "Super fast cycle", function(state)
    SpeedFishing = state
end)
FishTab:NewToggle("Auto Sell (Full)", "Jual otomatis", function(state)
    AutoSell = state
end)
FishTab:NewToggle("Auto Shake Assist", "Auto reel/shake", function(state)
    AutoShake = state
end)

task.spawn(function()
    while true do
        if AutoShake and AutoFishEnabled then
            vu:Button1Down(Vector2.new())
            task.wait(0.12)
            vu:Button1Up(Vector2.new())
        end
        task.wait(0.25)
    end
end)

local MiscTab = Window:NewTab("Misc")
MiscTab:NewToggle("No Animation", "Hilangkan anim lambat", function(state)
    if player.Character and player.Character:FindFirstChild("Animate") then
        player.Character.Animate.Disabled = state
    end
end)
MiscTab:NewSlider("Walk Speed", "Kecepatan jalan", 200, 16, function(value)
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        player.Character.Humanoid.WalkSpeed = value
    end
end)
MiscTab:NewToggle("Infinite Jump", "Lompat unlimited", function(state)
    InfiniteJump = state
end)

uis.JumpRequest:Connect(function()
    if InfiniteJump and player.Character then
        player.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
    end
end)

MiscTab:NewButton("Full Bright", "Map terang", function()
    game.Lighting.Brightness = 3
    game.Lighting.GlobalShadows = false
    for _, e in pairs(game.Lighting:GetChildren()) do if e:IsA("PostEffect") then e.Enabled = false end end
end)

-- Teleport Tab (Hamz Store CFrames)
local TeleTab = Window:NewTab("Teleport")
local TeleSection = TeleTab:NewSection("Lokasi Keren")
local locations = {
    ["Ancient Jungle"] = CFrame.new(1482.88, 5.94, -339.56),
    ["Ancient Ruins"] = CFrame.new(6010.29, -585.93, 4641.64),
    ["Coral Reef"] = CFrame.new(-3074.15, 3.63, 2356.52),
    ["Crater Island"] = CFrame.new(1025.22, 14.13, 5088.76),
    ["Crystal Depths"] = CFrame.new(5721.09, -907.93, 15328.36),
    ["Esoteric Depths"] = CFrame.new(3298.39, -1302.86, 1369.86),
    ["Kohana Volcano"] = CFrame.new(-647.53, 40.99, 148.43),
    ["Secret Temple"] = CFrame.new(1488.65, -30.11, -694.77),
    ["Pirate Island"] = CFrame.new(3431, 4.06, 3431),
    ["Sisyphus Statue"] = CFrame.new(-3738.77, -135.08, -1009.51),
    ["Treasure Room"] = CFrame.new(-3594.6, -283.83, -1649.68),
    ["Tropical Grove"] = CFrame.new(-2073.76, 5.96, 3821.63),
    ["Spawn Safe"] = CFrame.new(0, 20, 0)
}

for name, cf in pairs(locations) do
    TeleSection:NewButton(name, "TP ke " .. name, function()
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            player.Character.HumanoidRootPart.CFrame = cf + Vector3.new(0, 5, 0)
            player.Character.HumanoidRootPart.Velocity = Vector3.new(0,0,0)
            print("HamzHub: Teleport ke " .. name .. " sukses!")
        end
    end)
end

print("HamzHub v2.3 Loaded! BG neon keren aktif - toggle & farm bro! 🐟🔥")
