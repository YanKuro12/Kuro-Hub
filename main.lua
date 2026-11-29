local LibraryURL = "https://raw.githubusercontent.com/YanKuro12/Library/main/main.lua"
local ScriptsURL = "https://raw.githubusercontent.com/YanKuro12/Kuro-Hub/main/script.lua"

local KuroLib = loadstring(game:HttpGet(LibraryURL))()
local Scripts = loadstring(game:HttpGet(ScriptsURL))()

local Theme = KuroLib.Theme
local Components = KuroLib.Components
local Window = KuroLib.Window
local Webhook = KuroLib.Webhook
local Events = KuroLib.Events
local QuestData = KuroLib.Quest

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local KuroWindow = Window.Create(Theme, Components)

local HomeTab = KuroWindow:AddTab("Home")
local FarmTab = KuroWindow:AddTab("Auto Farm")
local SettingsTab = KuroWindow:AddTab("Settings")

-- Konten Home (Statistik)
local LevelStat = Components.CreateStatCard(HomeTab, Theme, "Level")
LevelStat.card.Position = UDim2.fromOffset(10, 10)
LevelStat.card.Size = UDim2.fromOffset(180, 60)

local BeliStat = Components.CreateStatCard(HomeTab, Theme, "Beli")
BeliStat.card.Position = UDim2.fromOffset(200, 10)
BeliStat.card.Size = UDim2.fromOffset(180, 60)

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local data = LP:FindFirstChild("Data")
            if data then
                if data:FindFirstChild("Level") then LevelStat.set(tostring(data.Level.Value)) end
                if data:FindFirstChild("Beli") then BeliStat.set(tostring(data.Beli.Value)) end
            end
        end)
    end
end)

-- Konten Auto Farm
local Toggle1 = Components.CreateToggle(FarmTab, Theme, "Auto Farm Level", "Teleport & attack mobs", false, function(state)
    _G.KuroAutoFarm = state
    if state then
        Scripts.AutoFarm(QuestData, nil)
    end
end)
Toggle1.card.Position = UDim2.fromOffset(10, 10)
Toggle1.card.Size = UDim2.fromOffset(360, 50)

-- Konten Settings (Webhook)
local WebhookBox = Components.CreateTextbox(SettingsTab, Theme, "Webhook URL", "Paste link Discord", "https://discord.com/...", "", function(text)
    print("Webhook diset:", text)
end)
WebhookBox.Parent.Position = UDim2.fromOffset(10, 10)
WebhookBox.Parent.Size = UDim2.fromOffset(360, 75)