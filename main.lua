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

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local KuroWindow = Window.Create(Theme, Components)

local Tabs = {
    "Status", "Farm", "Farm Settings", "Boss Farm", "Prioritas Farm", 
    "Misc Farm", "Quest", "Items", "Raid", "Dungeon", 
    "Sea Event", "Island Event", "Race", "Fruit", "Teleport", 
    "Shop", "Pvp", "Settings"
}

local TabObjects = {}
for _, tabName in ipairs(Tabs) do
    TabObjects[tabName] = KuroWindow:AddTab(tabName)
end

local LevelStat = Components.CreateStatCard(TabObjects["Status"], Theme, "Level")
LevelStat.card.Position = UDim2.fromOffset(10, 10)
LevelStat.card.Size = UDim2.fromOffset(215, 65)

local BeliStat = Components.CreateStatCard(TabObjects["Status"], Theme, "Beli")
BeliStat.card.Position = UDim2.fromOffset(235, 10)
BeliStat.card.Size = UDim2.fromOffset(215, 65)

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

local Toggle1 = Components.CreateToggle(TabObjects["Farm"], Theme, "Auto Farm Level", "Teleport & attack mobs based on level", false, function(state)
    _G.KuroAutoFarm = state
    if state then
        Scripts.AutoFarm(QuestData, nil)
    end
end)
Toggle1.card.Position = UDim2.fromOffset(10, 10)
Toggle1.card.Size = UDim2.fromOffset(440, 50)

local Toggle2 = Components.CreateToggle(TabObjects["Farm"], Theme, "Auto Chest", "Teleport to closest chest", false, function(state)
    _G.KuroAutoChest = state
end)
Toggle2.card.Position = UDim2.fromOffset(10, 70)
Toggle2.card.Size = UDim2.fromOffset(440, 50)

local ToggleBuso = Components.CreateToggle(TabObjects["Farm Settings"], Theme, "Auto Buso", "Auto activate Buso Haki", false, function(state)
    _G.KuroAutoBuso = state
end)
ToggleBuso.card.Position = UDim2.fromOffset(10, 10)
ToggleBuso.card.Size = UDim2.fromOffset(440, 50)

local WebhookBox = Components.CreateTextbox(TabObjects["Settings"], Theme, "Discord Webhook URL", "Paste link webhook di sini", "https://discord.com/api/webhooks/...", "", function(text)
    if text ~= "" and string.find(text, "discord") then
        Webhook.SendConnection(text)
        Events.Start(text, Webhook)
    end
end)
WebhookBox.Parent.Position = UDim2.fromOffset(10, 10)
WebhookBox.Parent.Size = UDim2.fromOffset(440, 75)