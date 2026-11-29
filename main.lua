local LibraryURL = "https://raw.githubusercontent.com/YanKuro12/Kuro-Hub/main/Library/main.lua"
local KuroLib = loadstring(game:HttpGet(LibraryURL))()
local ScriptsURL = "https://raw.githubusercontent.com/YanKuro12/Kuro-Hub/main/script.lua"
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
local RunService = game:GetService("RunService")

local KuroWindow = Window.Create(Theme, Components)
local UserWebhookURL = ""
local EventStarted = false

local SAVE_FOLDER = "Kuro-Hub"
local SAVE_FILE = SAVE_FOLDER .. "/config.json"
local SaveData = { Theme = "Gold", Toggles = {} }

local function LoadConfig()
    if isfolder and isfile and readfile then
        if not isfolder(SAVE_FOLDER) then makefolder(SAVE_FOLDER) end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(SAVE_FILE)) end)
        if ok and type(data) == "table" then
            SaveData.Theme = data.Theme or "Gold"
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

HomeTab:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 10)
local SearchBar = Components.CreateSearchBar(HomeTab, Theme, "Search stats...", function(text) end)

local StatsFrame = Instance.new("Frame")
StatsFrame.Size = UDim2.new(1, 0, 0, 0)
StatsFrame.AutomaticSize = Enum.AutomaticSize.Y
StatsFrame.BackgroundTransparency = 1
StatsFrame.Parent = HomeTab

local Grid = Instance.new("UIGridLayout")
Grid.CellSize = UDim2.new(0.48, 0, 0, 45)
Grid.CellPadding = UDim2.fromOffset(5, 5)
Grid.Parent = StatsFrame

local LevelStat = Components.CreateStatCard(StatsFrame, Theme, "Level")
local BeliStat = Components.CreateStatCard(StatsFrame, Theme, "Beli")
local FragStat = Components.CreateStatCard(StatsFrame, Theme, "Fragments")
local RaceStat = Components.CreateStatCard(StatsFrame, Theme, "Race")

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

local function GetClosestMob()
    local mobs = workspace:FindFirstChild("Enemies")
    if not mobs then return nil end
    local closest = nil
    local dist = math.huge
    for _, mob in ipairs(mobs:GetChildren()) do
        local hum = mob:FindFirstChild("Humanoid")
        local root = mob:FindFirstChild("HumanoidRootPart")
        if hum and root and hum.Health > 0 then
            local d = (root.Position - LP.Character.HumanoidRootPart.Position).Magnitude
            if d < dist then
                dist = d
                closest = root
            end
        end
    end
    return closest
end

local function AttackMobs()
    local tool = LP.Character:FindFirstChildOfClass("Tool")
    if not tool then return end
    
    local VirtualUser = game:GetService("VirtualUser")
    VirtualUser:CaptureController()
    VirtualUser:ClickButton1(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    
    local args = { [1] = "TAP" }
    tool:FindFirstChild("RemoteEvent"):FireServer(unpack(args))
end

local AutoFarmCard = Components.CreateCard(FarmTab, Theme, "Main Features")
Components.CreateToggle(AutoFarmCard, Theme, "Auto Farm Level", "Teleport & attack mobs", GetToggleState("AutoFarm", false), function(state)
    _G.KuroAutoFarm = state
    SaveToggle("AutoFarm", state)
end)

Components.CreateToggle(AutoFarmCard, Theme, "Auto Buso", "Auto activate Buso", GetToggleState("AutoBuso", false), function(state)
    _G.KuroAutoBuso = state
    SaveToggle("AutoBuso", state)
end)

task.spawn(function()
    while task.wait() do
        if _G.KuroAutoFarm and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
            local target = GetClosestMob()
            if target then
                LP.Character.HumanoidRootPart.CFrame = target.CFrame * CFrame.new(0, 0, 5)
                AttackMobs()
            end
        end
        
        if _G.KuroAutoBuso then
            if LP.Character and LP.Character:FindFirstChild("Humanoid") then
                local hasBuso = LP.Character:FindFirstChild("HasBuso")
                if not hasBuso then
                    local args = { [1] = "Buso" }
                    game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
                end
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