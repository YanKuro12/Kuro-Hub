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
local UserWebhookURL = ""
local EventStarted = false
local CurrentQuestName = nil

local SAVE_FOLDER = "Kuro-Hub"
local SAVE_FILE = SAVE_FOLDER .. "/config.json"
local SaveData = { Theme = "KuroDark", Toggles = {} }

local function LoadConfig()
    if isfolder and isfile and readfile then
        if not isfolder(SAVE_FOLDER) then makefolder(SAVE_FOLDER) end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(SAVE_FILE)) end)
        if ok and type(data) == "table" then
            SaveData.Theme = data.Theme or "KuroDark"
            SaveData.Toggles = data.Toggles or {}
        end
    end
end

local function WriteConfig()
    if writefile and isfolder then
        if not isfolder(SAVE_FOLDER) then makefolder(SAVE_FOLDER) end
        pcall(function() writefile(SAVE_FILE, HttpService:JSONEncode(SaveData)) end)
    end
end

LoadConfig()
Theme.Apply(SaveData.Theme)

local HomeTab = KuroWindow:AddTab("Home")
local FarmTab = KuroWindow:AddTab("Auto Farm")
local RaidTab = KuroWindow:AddTab("Raid")
local SettingsTab = KuroWindow:AddTab("Settings")

local SearchBar = Components.CreateSearchBar(HomeTab, Theme, "Search stats...", function(text) end)

-- Ganti Grid yang error dengan susunan manual
local StatsFrame = Instance.new("Frame")
StatsFrame.Size = UDim2.new(1, 0, 0, 150) 
StatsFrame.BackgroundTransparency = 1
StatsFrame.Parent = HomeTab

local Row1 = Instance.new("Frame")
Row1.Size = UDim2.new(1, 0, 0, 70)
Row1.BackgroundTransparency = 1
Row1.Parent = StatsFrame

local Row2 = Instance.new("Frame")
Row2.Size = UDim2.new(1, 0, 0, 70)
Row2.Position = UDim2.fromOffset(0, 75)
Row2.BackgroundTransparency = 1
Row2.Parent = StatsFrame

local Layout1 = Instance.new("UIListLayout")
Layout1.FillDirection = Enum.FillDirection.Horizontal
Layout1.Padding = UDim.new(0, 10)
Layout1.Parent = Row1

local Layout2 = Instance.new("UIListLayout")
Layout2.FillDirection = Enum.FillDirection.Horizontal
Layout2.Padding = UDim.new(0, 10)
Layout2.Parent = Row2

local LevelStat = Components.CreateStatCard(Row1, Theme, "Level")
LevelStat.card.Size = UDim2.new(0.5, -5, 1, 0) -- Setengah lebar

local BeliStat = Components.CreateStatCard(Row1, Theme, "Beli")
BeliStat.card.Size = UDim2.new(0.5, -5, 1, 0)

local FragStat = Components.CreateStatCard(Row2, Theme, "Fragments")
FragStat.card.Size = UDim2.new(0.5, -5, 1, 0)

local RaceStat = Components.CreateStatCard(Row2, Theme, "Race")
RaceStat.card.Size = UDim2.new(0.5, -5, 1, 0)

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local data = LP:FindFirstChild("Data")
            if data then
                if data:FindFirstChild("Level") then LevelStat.set(tostring(data.Level.Value)) end
                if data:FindFirstChild("Beli") then BeliStat.set(tostring(data.Beli.Value)) end
                if data:FindFirstChild("Fragments") then FragStat.set(tostring(data.Fragments.Value)) end
                if data:FindFirstChild("Race") then RaceStat.set(tostring(data.Race.Value)) end
            end
        end)
    end
end)

local function GetToggleState(name, default)
    if SaveData.Toggles[name] ~= nil then return SaveData.Toggles[name] end
    return default
end

local function SaveToggle(name, state)
    SaveData.Toggles[name] = state
    WriteConfig()
end

local AutoFarmCard = Components.CreateCard(FarmTab, Theme, "Main Features")

Components.CreateToggle(AutoFarmCard, Theme, "Auto Farm Level", "Teleport & attack mobs based on level", GetToggleState("AutoFarm", false), function(state)
    _G.KuroAutoFarm = state
    SaveToggle("AutoFarm", state)
    if state then
        Scripts.AutoFarm(QuestData, CurrentQuestName)
    end
end)

Components.CreateToggle(AutoFarmCard, Theme, "Auto Chest", "Teleport to closest chest", GetToggleState("AutoChest", false), function(state)
    _G.KuroAutoChest = state
    SaveToggle("AutoChest", state)
end)

Components.CreateToggle(AutoFarmCard, Theme, "Auto Buso", "Auto activate Buso", GetToggleState("AutoBuso", false), function(state)
    _G.KuroAutoBuso = state
    SaveToggle("AutoBuso", state)
end)

task.spawn(function()
    while task.wait(0.5) do
        if _G.KuroAutoChest and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            local chests = workspace:FindFirstChild("ChestModels")
            if chests then
                local closest = nil
                local dist = math.huge
                for _, chest in ipairs(chests:GetChildren()) do
                    local pos = chest:GetPivot().Position
                    local d = (pos - LP.Character.HumanoidRootPart.Position).Magnitude
                    if d < dist then
                        dist = d
                        closest = chest
                    end
                end
                if closest and dist < 500 then
                    LP.Character.HumanoidRootPart.CFrame = closest:GetPivot()
                    task.wait(0.5)
                end
            end
        end
        
        if _G.KuroAutoBuso and LP.Character then
            if not LP.Character:FindFirstChild("HasBuso") then
                local Remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
                local CommF = Remotes and Remotes:FindFirstChild("CommF_")
                if CommF then pcall(function() CommF:InvokeServer("Buso") end) end
            end
        end
    end
end)

local RaidCard = Components.CreateCard(RaidTab, Theme, "Raid Features")
Components.CreateToggle(RaidCard, Theme, "Auto Buy Chip", "Beli chip raid otomatis", GetToggleState("BuyChip", false), function(state)
    _G.KuroRaidBuyChip = state
    SaveToggle("BuyChip", state)
end)
Components.CreateToggle(RaidCard, Theme, "Auto Start Raid", "Mulai raid otomatis", GetToggleState("StartRaid", false), function(state)
    _G.KuroRaidStart = state
    SaveToggle("StartRaid", state)
end)

local WebhookCard = Components.CreateCard(SettingsTab, Theme, "Webhook Settings")
Components.CreateTextbox(WebhookCard, Theme, "Discord Webhook URL", "Paste link webhook di sini", "https://discord.com/api/webhooks/...", "", function(text)
    UserWebhookURL = text
    if text ~= "" and string.find(text, "discord") then
        Webhook.SendConnection(UserWebhookURL)
        if not EventStarted then
            EventStarted = true
            Events.Start(UserWebhookURL, Webhook)
        end
    end
end)

local ThemeCard = Components.CreateCard(SettingsTab, Theme, "Theme Selector")
local ThemeGrid = Instance.new("Frame")
ThemeGrid.Size = UDim2.new(1, 0, 0, 0)
ThemeGrid.AutomaticSize = Enum.AutomaticSize.Y
ThemeGrid.BackgroundTransparency = 1
ThemeGrid.Parent = ThemeCard

local TGrid = Instance.new("UIGridLayout")
TGrid.CellSize = UDim2.fromOffset(80, 70)
TGrid.CellPadding = UDim2.fromOffset(8, 8)
TGrid.Parent = ThemeGrid

local function RefreshThemes()
    for _, child in ipairs(ThemeGrid:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    local current = Theme.Current.name
    for themeName, _ in pairs(Theme.List) do
        Components.CreateThemeCard(ThemeGrid, Theme, themeName, current, function(selectedTheme)
            Theme.Apply(selectedTheme)
            SaveData.Theme = selectedTheme
            WriteConfig()
            RefreshThemes()
        end)
    end
end
RefreshThemes()