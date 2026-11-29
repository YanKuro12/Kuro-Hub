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

local Tabs = {
    "Status",
    "Farm",
    "Farm Settings",
    "Boss Farm",
    "Prioritas Farm",
    "Misc Farm",
    "Quest",
    "Items",
    "Raid",
    "Dungeon",
    "Sea Event",
    "Island Event",
    "Race",
    "Fruit",
    "Teleport",
    "Shop",
    "Pvp",
    "Settings"
}

local TabObjects = {}

for _, tabName in ipairs(Tabs) do
    TabObjects[tabName] = KuroWindow:AddTab(tabName)
end

local function safeSet(stat, value)
    if stat and stat.set then
        pcall(function()
            stat.set(tostring(value))
        end)
    end
end

local function formatTime(seconds)
    seconds = math.max(0, math.floor(seconds))

    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local remainingSeconds = seconds % 60

    return string.format(
        "%d Hr(s), %d Min(s), %d Sec(s)",
        hours,
        minutes,
        remainingSeconds
    )
end

local function findWorkspaceObject(...)
    for _, name in ipairs({...}) do
        local object = workspace:FindFirstChild(name)

        if object then
            return object
        end
    end

    return nil
end

local statusGrid = Instance.new("Frame")
statusGrid.Name = "StatusGrid"
statusGrid.Size = UDim2.new(1, -5, 0, 0)
statusGrid.AutomaticSize = Enum.AutomaticSize.Y
statusGrid.BackgroundTransparency = 1
statusGrid.BorderSizePixel = 0
statusGrid.LayoutOrder = 1
statusGrid.Parent = TabObjects["Status"]

local gridLayout = Instance.new("UIGridLayout")
gridLayout.Name = "StatusLayout"
gridLayout.CellSize = UDim2.new(0.333, -5, 0, 88)
gridLayout.CellPadding = UDim2.new(0, 7, 0, 7)
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.Parent = statusGrid

-- Statistics
local statPlaceId = Components.CreateStatCard(
    statusGrid,
    Theme,
    "Place ID"
)

local statSession = Components.CreateStatCard(
    statusGrid,
    Theme,
    "Session Time"
)

local statServerAge = Components.CreateStatCard(
    statusGrid,
    Theme,
    "Server Age"
)

local statElite = Components.CreateStatCard(
    statusGrid,
    Theme,
    "Elite Progress"
)

local statKen = Components.CreateStatCard(
    statusGrid,
    Theme,
    "Ken Level"
)

local statCakePrince = Components.CreateStatCard(
    statusGrid,
    Theme,
    "Cake Prince"
)

local statMystic = Components.CreateStatCard(
    statusGrid,
    Theme,
    "Mystic Island"
)

local statMoon = Components.CreateStatCard(
    statusGrid,
    Theme,
    "Moon Status"
)

local statPrehistoric = Components.CreateStatCard(
    statusGrid,
    Theme,
    "Prehistoric Island"
)

safeSet(statPlaceId, game.PlaceId)

local startTime = tick()

task.spawn(function()
    while task.wait(1) do
        local success, err = pcall(function()
            -- Session
            safeSet(
                statSession,
                formatTime(tick() - startTime)
            )

            -- Server age
            safeSet(
                statServerAge,
                formatTime(workspace.DistributedGameTime)
            )

            -- Player data
            local data = LP:FindFirstChild("Data")

            if data then
                local ken = data:FindFirstChild("Ken")
                local elite = data:FindFirstChild("EliteHunter")

                safeSet(
                    statKen,
                    ken and ken.Value or "Unavailable"
                )

                safeSet(
                    statElite,
                    elite and elite.Value or "Unavailable"
                )
            else
                safeSet(statKen, "Unavailable")
                safeSet(statElite, "Unavailable")
            end

            -- Mystic Island
            local mystic = findWorkspaceObject(
                "Mystic Island",
                "MysticIsland"
            )

            safeSet(
                statMystic,
                mystic and "Found" or "Not Found"
            )

            local prehistoric = findWorkspaceObject(
                "Prehistoric Island",
                "PrehistoricIsland"
            )

            safeSet(
                statPrehistoric,
                prehistoric and "Found" or "Not Found"
            )

            -- These values need verified game-specific data.
            safeSet(statMoon, "Unavailable")
            safeSet(statCakePrince, "Unavailable")
        end)

        if not success then
            warn("[KuroHub] Status update error:", err)
        end
    end
end)

Components.CreateToggle(
    TabObjects["Farm"],
    Theme,
    "Auto Farm Level",
    "Teleport & attack mobs based on level",
    false,
    function(state)
        _G.KuroAutoFarm = state
    end
)

Components.CreateToggle(
    TabObjects["Farm"],
    Theme,
    "Auto Mastery",
    "Farms weapon mastery",
    false,
    function(state)
        _G.KuroAutoMastery = state
    end
)

local masteryModes = {
    "Level",
    "Bones",
    "Cake"
}

_G.KuroMasteryMode = masteryModes[1]

local masteryBox = Components.CreateTextbox(
    TabObjects["Farm"],
    Theme,
    "Mastery Spot",
    "Enter: Level, Bones, or Cake",
    "Mastery mode",
    masteryModes[1],
    function(text)
        local value = string.lower(tostring(text))

        for _, mode in ipairs(masteryModes) do
            if value == string.lower(mode) then
                _G.KuroMasteryMode = mode
                return
            end
        end

        warn("[KuroHub] Invalid mastery mode:", text)
    end
)

Components.CreateToggle(
    TabObjects["Farm Settings"],
    Theme,
    "Auto Buso",
    "Auto activate Buso Haki",
    false,
    function(state)
        _G.KuroAutoBuso = state
    end
)

Components.CreateToggle(
    TabObjects["Farm Settings"],
    Theme,
    "Auto Ken",
    "Auto activate Ken Haki",
    false,
    function(state)
        _G.KuroAutoKen = state
    end
)

Components.CreateToggle(
    TabObjects["Farm Settings"],
    Theme,
    "Bring Mob",
    "Pull mobs towards you",
    false,
    function(state)
        _G.KuroBringMob = state
    end
)

Components.CreateToggle(
    TabObjects["Boss Farm"],
    Theme,
    "Auto Raid",
    "Auto buy chip and start raid",
    false,
    function(state)
        _G.KuroAutoRaid = state
    end
)

Components.CreateToggle(
    TabObjects["Boss Farm"],
    Theme,
    "Instant Kill (Risk)",
    "Instantly kill bosses",
    false,
    function(state)
        _G.KuroInstantKill = state
    end
)


Components.CreateToggle(
    TabObjects["Dungeon"],
    Theme,
    "Auto Dungeon",
    "Auto join and clear dungeon",
    false,
    function(state)
        _G.KuroAutoDungeon = state
    end
)

Components.CreateToggle(
    TabObjects["Prioritas Farm"],
    Theme,
    "Enable Priority",
    "Pause farm if event triggers",
    false,
    function(state)
        _G.KuroFarmPriority = state
    end
)

local priorityEvents = {
    "None",
    "Raid",
    "Tyrant",
    "Cake Prince"
}

_G.KuroPriorityType = priorityEvents[1]

local priorityBox = Components.CreateTextbox(
    TabObjects["Prioritas Farm"],
    Theme,
    "Priority Event",
    "Enter: None, Raid, Tyrant, Cake Prince",
    "Priority event",
    priorityEvents[1],
    function(text)
        local value = string.lower(tostring(text))

        for _, eventName in ipairs(priorityEvents) do
            if value == string.lower(eventName) then
                _G.KuroPriorityType = eventName
                return
            end
        end

        warn("[KuroHub] Invalid priority event:", text)
    end
)

_G.KuroWebhook = ""

local webhookBox = Components.CreateTextbox(
    TabObjects["Settings"],
    Theme,
    "Discord Webhook URL",
    "Paste your Discord webhook URL",
    "https://discord.com/api/webhooks/...",
    "",
    function(text)
        text = tostring(text)

        if text == "" then
            _G.KuroWebhook = ""
            return
        end

        if string.find(text, "discord.com/api/webhooks/", 1, true) then
            _G.KuroWebhook = text
        else
            warn("[KuroHub] Invalid webhook URL")
        end
    end
)

local themeCard = Components.CreateCard(
    TabObjects["Settings"],
    Theme,
    "Appearance"
)

local themeGrid = Instance.new("Frame")
themeGrid.Name = "ThemeGrid"
themeGrid.Size = UDim2.new(1, 0, 0, 0)
themeGrid.AutomaticSize = Enum.AutomaticSize.Y
themeGrid.BackgroundTransparency = 1
themeGrid.BorderSizePixel = 0
themeGrid.Parent = themeCard

local themeGridLayout = Instance.new("UIGridLayout")
themeGridLayout.Name = "ThemeGridLayout"
themeGridLayout.CellSize = UDim2.new(0.333, -5, 0, 75)
themeGridLayout.CellPadding = UDim2.new(0, 7, 0, 7)
themeGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
themeGridLayout.Parent = themeGrid

local themeNames = {}

for themeName in pairs(Theme.List) do
    table.insert(themeNames, themeName)
end

table.sort(themeNames)

for _, themeName in ipairs(themeNames) do
    Components.CreateThemeCard(
        themeGrid,
        Theme,
        themeName,
        Theme.Current.name,
        function(selectedName)
            Theme.Apply(selectedName)
        end
    )
end

print("[KuroHub] Main UI initialized successfully.")
