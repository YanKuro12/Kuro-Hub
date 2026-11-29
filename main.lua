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

-- Isi Tab Status (Statistik)
local LevelStat = Components.CreateStatCard(TabObjects["Status"], Theme, "Level")
LevelStat.card.Position = UDim2.fromOffset(10, 10)
LevelStat.card.Size = UDim2.fromOffset(200, 65)

local BeliStat = Components.CreateStatCard(TabObjects["Status"], Theme, "Beli")
BeliStat.card.Position = UDim2.fromOffset(220, 10)
BeliStat.card.Size = UDim2.fromOffset(200, 65)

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

local FarmCard = Components.CreateCard(TabObjects["Farm"], Theme, "Auto Farm")
FarmCard.Position = UDim2.fromOffset(10, 10)
FarmCard.Size = UDim2.fromOffset(400, 180)

local Toggle1 = Components.CreateToggle(FarmCard, Theme, "Auto Farm Level", "Teleport & attack mobs based on level", false, function(state)
    _G.KuroAutoFarm = state
    if state then
        Scripts.AutoFarm(QuestData, nil)
    end
end)
Toggle1.card.Position = UDim2.fromOffset(10, 40)
Toggle1.card.Size = UDim2.fromOffset(380, 50)

local Toggle2 = Components.CreateToggle(FarmCard, Theme, "Auto Chest", "Teleport to closest chest", false, function(state)
    _G.KuroAutoChest = state
end)
Toggle2.card.Position = UDim2.fromOffset(10, 100)
Toggle2.card.Size = UDim2.fromOffset(380, 50)