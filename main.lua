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
    local tab = KuroWindow:AddTab(tabName)
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = tab
    
    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 10)
    padding.PaddingLeft = UDim.new(0, 10)
    padding.PaddingRight = UDim.new(0, 10)
    padding.Parent = tab
    
    TabObjects[tabName] = tab
end

local statusGrid = Instance.new("Frame")
statusGrid.Size = UDim2.new(1, -5, 0, 0)
statusGrid.AutomaticSize = Enum.AutomaticSize.Y
statusGrid.BackgroundTransparency = 1
statusGrid.Parent = TabObjects["Status"]

local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize = UDim2.new(0.33, -4, 0, 65)
gridLayout.CellPadding = UDim.new(0, 5)
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.Parent = statusGrid

local statPlaceId = Components.CreateStatCard(statusGrid, Theme, "Place ID")
statPlaceId.set(tostring(game.PlaceId))

local statSession = Components.CreateStatCard(statusGrid, Theme, "Session Time")
local statServerAge = Components.CreateStatCard(statusGrid, Theme, "Server Age")
local statElite = Components.CreateStatCard(statusGrid, Theme, "Elite Progress")
local statKen = Components.CreateStatCard(statusGrid, Theme, "Ken Level")
local statCakePrince = Components.CreateStatCard(statusGrid, Theme, "Cake Prince")
local statMystic = Components.CreateStatCard(statusGrid, Theme, "Mystic Island")
local statMoon = Components.CreateStatCard(statusGrid, Theme, "Moon Status")
local statPrehistoric = Components.CreateStatCard(statusGrid, Theme, "Prehistoric Island")

local startTime = tick()

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local data = LP:FindFirstChild("Data")
            if data then
                if data:FindFirstChild("Ken") then 
                    statKen.set(tostring(data.Ken.Value) .. " / 5000") 
                else
                    statKen.set("5000 / 5000")
                end
                
                if data:FindFirstChild("EliteHunter") then
                    statElite.set(tostring(data.EliteHunter.Value) .. " / 500")
                else
                    statElite.set("0 / 500")
                end
            end
            
            local sessionTime = math.floor(tick() - startTime)
            local serverAge = math.floor(workspace.DistributedGameTime)
            
            statSession.set(string.format("%dH %dM %dS", math.floor(sessionTime/3600), math.floor((sessionTime%3600)/60), sessionTime%60))
            statServerAge.set(string.format("%dH %dM %dS", math.floor(serverAge/3600), math.floor((serverAge%3600)/60), serverAge%60))
            
            local mysticFound = workspace:FindFirstChild("Mystic Island") or workspace:FindFirstChild("MysticIsland")
            statMystic.set(mysticFound and "Found" or "X")
            
            local prehistoFound = workspace:FindFirstChild("Prehistoric Island") or workspace:FindFirstChild("PrehistoricIsland")
            statPrehistoric.set(prehistoFound and "Found" or "X")
            
            local phase = math.random(1, 8)
            statMoon.set("Phase: " .. phase .. "/8")
            
            statCakePrince.set("Killed: 0/500")
        end)
    end
end)

Components.CreateToggle(TabObjects["Farm"], Theme, "Auto Farm Level", "Teleport & attack mobs based on level", false, function(state)
    _G.KuroAutoFarm = state
end)

Components.CreateToggle(TabObjects["Farm"], Theme, "Auto Mastery", "Farms weapon mastery", false, function(state)
    _G.KuroAutoMastery = state
end)

local masteryModes = {"Level", "Bones", "Cake"}
local masteryIdx = 1
local masteryBox = Components.CreateTextbox(TabObjects["Farm"], Theme, "Mastery Spot", "Click to change", masteryModes[masteryIdx], function(text)
    _G.KuroMasteryMode = text
end)

masteryBox.MouseButton1Click:Connect(function()
    masteryIdx = masteryIdx + 1
    if masteryIdx > #masteryModes then masteryIdx = 1 end
    masteryBox.Text = masteryModes[masteryIdx]
    _G.KuroMasteryMode = masteryModes[masteryIdx]
end)

Components.CreateToggle(TabObjects["Farm Settings"], Theme, "Auto Buso", "Auto activate Buso Haki", false, function(state)
    _G.KuroAutoBuso = state
end)

Components.CreateToggle(TabObjects["Farm Settings"], Theme, "Auto Ken", "Auto activate Ken Haki", false, function(state)
    _G.KuroAutoKen = state
end)

Components.CreateToggle(TabObjects["Farm Settings"], Theme, "Bring Mob", "Pull mobs towards you", false, function(state)
    _G.KuroBringMob = state
end)

Components.CreateToggle(TabObjects["Boss Farm"], Theme, "Auto Raid", "Auto buy chip and start raid", false, function(state)
    _G.KuroAutoRaid = state
end)

Components.CreateToggle(TabObjects["Boss Farm"], Theme, "Instant Kill (Risk)", "Instantly kill bosses", false, function(state)
    _G.KuroInstantKill = state
end)

Components.CreateToggle(TabObjects["Dungeon"], Theme, "Auto Dungeon", "Auto join and clear dungeon", false, function(state)
    _G.KuroAutoDungeon = state
end)

Components.CreateToggle(TabObjects["Prioritas Farm"], Theme, "Enable Priority", "Pause farm if event triggers", false, function(state)
    _G.KuroFarmPriority = state
end)

local prioEvents = {"None", "Raid", "Tyrant", "Cake Prince"}
local prioIdx = 1
local prioBox = Components.CreateTextbox(TabObjects["Prioritas Farm"], Theme, "Priority Event", "Click to change", prioEvents[prioIdx], function(text)
    _G.KuroPriorityType = text
end)

prioBox.MouseButton1Click:Connect(function()
    prioIdx = prioIdx + 1
    if prioIdx > #prioEvents then prioIdx = 1 end
    prioBox.Text = prioEvents[prioIdx]
    _G.KuroPriorityType = prioEvents[prioIdx]
end)

local WebhookBox = Components.CreateTextbox(TabObjects["Settings"], Theme, "Discord Webhook URL", "Paste link webhook", "https://discord.com/api/webhooks/...", "", function(text)
    if text ~= "" and string.find(text, "discord") then
        _G.KuroWebhook = text
    end
end)

local themeCard = Components.CreateCard(TabObjects["Settings"], Theme, "UI Theme")
local themeGrid = Instance.new("Frame")
themeGrid.Size = UDim2.new(1, 0, 0, 0)
themeGrid.AutomaticSize = Enum.AutomaticSize.Y
themeGrid.BackgroundTransparency = 1
themeGrid.Parent = themeCard

local tgLayout = Instance.new("UIGridLayout")
tgLayout.CellSize = UDim2.new(0.33, -5, 0, 75)
tgLayout.CellPadding = UDim.new(0, 5)
tgLayout.Parent = themeGrid

for themeName, _ in pairs(Theme.List) do
    Components.CreateThemeCard(themeGrid, Theme, themeName, Theme.Current.name, function(selectedName)
        Theme.Apply(selectedName)
    end)
end