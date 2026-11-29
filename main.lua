local LibraryURL = "https://raw.githubusercontent.com/YanKuro12/Library/main/main.lua"
local ScriptsURL = "https://raw.githubusercontent.com/YanKuro12/Kuro-Hub/main/script.lua"

local KuroLib = loadstring(game:HttpGet(LibraryURL))()

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer

local Theme = KuroLib.Theme
local Components = KuroLib.Components
local Window = KuroLib.Window
local Webhook = KuroLib.Webhook
local Events = KuroLib.Events
local QuestData = KuroLib.Quest

local KuroWindow = Window.Create(Theme, Components)

local Tabs = {
    { Name = "Status", Icon = "rbxassetid://10723407389" },
    { Name = "Farm", Icon = "rbxassetid://10734975486" },
    { Name = "Farm Settings", Icon = "rbxassetid://10734950309" },
    { Name = "Boss Farm", Icon = "rbxassetid://10734962068" },
    { Name = "Prioritas Farm", Icon = "rbxassetid://10734966248" },
    { Name = "Misc Farm" },
    { Name = "Quest" },
    { Name = "Items" },
    { Name = "Raid" },
    { Name = "Dungeon" },
    { Name = "Sea Event" },
    { Name = "Island Event" },
    { Name = "Race" },
    { Name = "Fruit" },
    { Name = "Teleport", Icon = "rbxassetid://10734886004" },
    { Name = "Shop", Icon = "rbxassetid://10734956210" },
    { Name = "Pvp" },
    { Name = "Settings", Icon = "rbxassetid://10734950309" }
}

local TabObjects = {}

for _, tabInfo in ipairs(Tabs) do
    TabObjects[tabInfo.Name] = KuroWindow:AddTab(tabInfo.Name, tabInfo.Icon)
end

local function safeSet(stat, value)
    if stat and stat.set then
        pcall(function()
            stat.set(tostring(value))
        end)
    end
end

local function formatNumber(value)
    local num = tonumber(value)
    if not num then
        return "Unavailable"
    end

    local absNum = math.abs(num)
    if absNum >= 1e12 then
        return string.format("%.2fT", num / 1e12)
    elseif absNum >= 1e9 then
        return string.format("%.2fB", num / 1e9)
    elseif absNum >= 1e6 then
        return string.format("%.2fM", num / 1e6)
    elseif absNum >= 1e3 then
        return string.format("%.2fK", num / 1e3)
    end

    return tostring(math.floor(num))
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

local function findLocation(locationName, mapModelName)
    local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
    if locations and locations:FindFirstChild(locationName) then
        return true
    end

    local map = workspace:FindFirstChild("Map")
    if map and mapModelName and map:FindFirstChild(mapModelName) then
        return true
    end

    if workspace:FindFirstChild(locationName) or (mapModelName and workspace:FindFirstChild(mapModelName)) then
        return true
    end

    return false
end

local MOON_TEXTURES = {
    ["9709149431"] = "Full Moon (100%)",
    ["9709149052"] = "Waxing Gibbous (75%)",
    ["9709150401"] = "Waning Gibbous (75%)",
    ["9709143733"] = "First Quarter (50%)",
    ["9709149680"] = "Third Quarter (50%)",
    ["9709135895"] = "Waxing Crescent (25%)",
    ["9709139597"] = "Waning Crescent (25%)",
    ["9709150086"] = "New Moon (0%)"
}

local function getMoonStatus()
    local sky = Lighting:FindFirstChildOfClass("Sky")
    if not sky then
        return "Unavailable"
    end

    local moonId = string.match(tostring(sky.MoonTextureId or ""), "%d+")
    local phase = MOON_TEXTURES[moonId] or "Unknown"
    local isNight = (Lighting.ClockTime >= 18 or Lighting.ClockTime < 5)

    return phase .. (isNight and " [Night]" or " [Day]")
end

local function createGridSection(parent, titleText, layoutOrder)
    local card = Components.CreateCard(parent, Theme, titleText)
    card.LayoutOrder = layoutOrder

    local grid = Instance.new("Frame")
    grid.Name = "GridContainer"
    grid.Size = UDim2.new(1, 0, 0, 0)
    grid.AutomaticSize = Enum.AutomaticSize.Y
    grid.BackgroundTransparency = 1
    grid.BorderSizePixel = 0
    grid.LayoutOrder = 1
    grid.Parent = card

    local gridLayout = Instance.new("UIGridLayout")
    gridLayout.CellSize = UDim2.new(0.5, -4, 0, 68)
    gridLayout.CellPadding = UDim2.new(0, 7, 0, 7)
    gridLayout.FillDirectionMaxCells = 2
    gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
    gridLayout.Parent = grid

    return grid
end

-- ==========================================
-- 1. STATUS TAB
-- ==========================================
local profileCard = Instance.new("Frame")
profileCard.Name = "ProfileCard"
profileCard.Size = UDim2.new(1, -5, 0, 68)
profileCard.BackgroundColor3 = Theme.Current.surface
profileCard.BorderSizePixel = 0
profileCard.LayoutOrder = 1
profileCard.Parent = TabObjects["Status"]

Theme.Register(profileCard, "BackgroundColor3", "surface")

local profileCorner = Instance.new("UICorner")
profileCorner.CornerRadius = UDim.new(0, 10)
profileCorner.Parent = profileCard

local profileStroke = Instance.new("UIStroke")
profileStroke.Color = Theme.Current.border
profileStroke.Thickness = 1
profileStroke.Transparency = 0.4
profileStroke.Parent = profileCard

Theme.Register(profileStroke, "Color", "border")

local avatarImg = Instance.new("ImageLabel")
avatarImg.Name = "Avatar"
avatarImg.Size = UDim2.fromOffset(48, 48)
avatarImg.Position = UDim2.fromOffset(10, 10)
avatarImg.BackgroundColor3 = Theme.Current.surfaceAlt
avatarImg.BorderSizePixel = 0
avatarImg.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150"
avatarImg.Parent = profileCard

Theme.Register(avatarImg, "BackgroundColor3", "surfaceAlt")

local avatarCorner = Instance.new("UICorner")
avatarCorner.CornerRadius = UDim.new(1, 0)
avatarCorner.Parent = avatarImg

local avatarStroke = Instance.new("UIStroke")
avatarStroke.Color = Theme.Current.accent
avatarStroke.Thickness = 1.5
avatarStroke.Parent = avatarImg

Theme.Register(avatarStroke, "Color", "accent")

local displayLabel = Instance.new("TextLabel")
displayLabel.Name = "DisplayName"
displayLabel.Size = UDim2.new(1, -78, 0, 20)
displayLabel.Position = UDim2.fromOffset(68, 13)
displayLabel.BackgroundTransparency = 1
displayLabel.Text = LP.DisplayName
displayLabel.TextColor3 = Theme.Current.text
displayLabel.Font = Enum.Font.GothamBold
displayLabel.TextSize = 14
displayLabel.TextXAlignment = Enum.TextXAlignment.Left
displayLabel.TextTruncate = Enum.TextTruncate.AtEnd
displayLabel.Parent = profileCard

Theme.Register(displayLabel, "TextColor3", "text")

local userLabel = Instance.new("TextLabel")
userLabel.Name = "Username"
userLabel.Size = UDim2.new(1, -78, 0, 16)
userLabel.Position = UDim2.fromOffset(68, 35)
userLabel.BackgroundTransparency = 1
userLabel.Text = "@" .. LP.Name
userLabel.TextColor3 = Theme.Current.textMuted
userLabel.Font = Enum.Font.Gotham
userLabel.TextSize = 11
userLabel.TextXAlignment = Enum.TextXAlignment.Left
userLabel.TextTruncate = Enum.TextTruncate.AtEnd
userLabel.Parent = profileCard

Theme.Register(userLabel, "TextColor3", "textMuted")

local accountGrid = createGridSection(TabObjects["Status"], "Account Data", 2)

local statLevel = Components.CreateStatCard(accountGrid, Theme, "Level")
local statBeli = Components.CreateStatCard(accountGrid, Theme, "Beli")
local statFragments = Components.CreateStatCard(accountGrid, Theme, "Fragments")
local statRace = Components.CreateStatCard(accountGrid, Theme, "Race")
local statKen = Components.CreateStatCard(accountGrid, Theme, "Ken Level")
local statElite = Components.CreateStatCard(accountGrid, Theme, "Elite Hunter")

local serverGrid = createGridSection(TabObjects["Status"], "Server Data", 3)

local statPlaceId = Components.CreateStatCard(serverGrid, Theme, "Place ID")
local statSession = Components.CreateStatCard(serverGrid, Theme, "Session Time")
local statServerAge = Components.CreateStatCard(serverGrid, Theme, "Server Age")
local statCakePrince = Components.CreateStatCard(serverGrid, Theme, "Cake Prince")
local statMirage = Components.CreateStatCard(serverGrid, Theme, "Mirage Island")
local statPrehistoric = Components.CreateStatCard(serverGrid, Theme, "Prehistoric Island")
local statFrozen = Components.CreateStatCard(serverGrid, Theme, "Frozen Dimension")
local statKitsune = Components.CreateStatCard(serverGrid, Theme, "Kitsune Island")
local statMoon = Components.CreateStatCard(serverGrid, Theme, "Moon Status")

safeSet(statPlaceId, game.PlaceId)

local cachedCakeStatus = "Not Spawned"
local cachedEliteCount = "Unavailable"
local cachedKenExp = "Unavailable"

-- Thread terpisah tiap 6 detik untuk remote CommF_ agar tidak membebani server/FPS
task.spawn(function()
    while true do
        pcall(function()
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            local commF = remotes and remotes:FindFirstChild("CommF_")
            if not commF or not LP.Character then
                return
            end

            local cakeRes = commF:InvokeServer("CakePrinceSpawner")
            if type(cakeRes) == "string" then
                local left = string.match(cakeRes, "%d+")
                if left then
                    local killed = math.max(0, 500 - tonumber(left))
                    cachedCakeStatus = killed .. "/500"
                elseif string.find(string.lower(cakeRes), "open", 1, true) then
                    cachedCakeStatus = "Portal Ready"
                end
            end

            local eliteRes = commF:InvokeServer("EliteHunter", "Progress")
            if type(eliteRes) == "string" then
                local count = string.match(eliteRes, "%d+")
                if count then
                    cachedEliteCount = count .. " Defeated"
                end
            end

            local kenRes = commF:InvokeServer("KenTalk", "Check")
            if type(kenRes) == "number" or type(kenRes) == "string" then
                cachedKenExp = tostring(kenRes)
            end
        end)

        task.wait(6)
    end
end)

local startTime = tick()

task.spawn(function()
    while task.wait(1) do
        local success, err = pcall(function()
            -- Account Data
            local data = LP:FindFirstChild("Data")
            if data then
                local level = data:FindFirstChild("Level")
                local beli = data:FindFirstChild("Beli")
                local fragments = data:FindFirstChild("Fragments")
                local race = data:FindFirstChild("Race")

                safeSet(statLevel, level and tostring(level.Value) or "Unavailable")
                safeSet(statBeli, beli and ("$" .. formatNumber(beli.Value)) or "Unavailable")
                safeSet(statFragments, fragments and formatNumber(fragments.Value) or "Unavailable")
                safeSet(statRace, race and tostring(race.Value) or "Unavailable")
            end

            safeSet(statKen, cachedKenExp)
            safeSet(statElite, cachedEliteCount)

            -- Server Data
            safeSet(statSession, formatTime(tick() - startTime))
            safeSet(statServerAge, formatTime(workspace.DistributedGameTime))

            local enemies = workspace:FindFirstChild("Enemies")
            local doughKing = (enemies and enemies:FindFirstChild("Dough King"))
                or ReplicatedStorage:FindFirstChild("Dough King")
            local cakePrince = (enemies and enemies:FindFirstChild("Cake Prince"))
                or ReplicatedStorage:FindFirstChild("Cake Prince")

            if doughKing then
                safeSet(statCakePrince, "Dough King")
            elseif cakePrince then
                safeSet(statCakePrince, "Spawned")
            else
                safeSet(statCakePrince, cachedCakeStatus)
            end

            safeSet(statMirage, findLocation("Mirage Island", "MysticIsland") and "Found" or "Not Found")
            safeSet(statPrehistoric, findLocation("Prehistoric Island", "PrehistoricIsland") and "Found" or "Not Found")
            safeSet(statFrozen, findLocation("Frozen Dimension", "FrozenDimension") and "Found" or "Not Found")
            safeSet(statKitsune, findLocation("Kitsune Island", "KitsuneIsland") and "Found" or "Not Found")
            safeSet(statMoon, getMoonStatus())
        end)

        if not success then
            warn("[KuroHub] Status update error:", err)
        end
    end
end)
local farmLeft, farmRight = Components.CreateColumns(TabObjects["Farm"])

local mainFarmSec = Components.CreateSection(farmLeft, Theme, "Main")

Components.CreateToggle(
    mainFarmSec,
    Theme,
    "Auto Farm Level",
    "Teleport & attack mobs based on level",
    false,
    function(state)
        _G.KuroAutoFarm = state
    end
)

Components.CreateToggle(
    mainFarmSec,
    Theme,
    "Accept Quest at NPC",
    "Automatically take quest from quest giver",
    false,
    function(state)
        _G.KuroAcceptQuest = state
    end
)

local masterySec = Components.CreateSection(farmRight, Theme, "Mastery")

local masteryModes = { "Level", "Bones", "Cake" }
_G.KuroMasteryMode = masteryModes[1]

Components.CreateDropdown(
    masterySec,
    Theme,
    "Mastery Spot",
    "Select target spot for weapon mastery",
    masteryModes,
    masteryModes[1],
    function(selectedMode)
        _G.KuroMasteryMode = selectedMode
    end
)

Components.CreateToggle(
    masterySec,
    Theme,
    "Auto Mastery",
    "Farms weapon mastery automatically",
    false,
    function(state)
        _G.KuroAutoMastery = state
    end
)

local fSetLeft, fSetRight = Components.CreateColumns(TabObjects["Farm Settings"])

local hakiSec = Components.CreateSection(fSetLeft, Theme, "Haki & Buffs")

Components.CreateToggle(
    hakiSec,
    Theme,
    "Auto Buso",
    "Auto activate Buso Haki",
    false,
    function(state)
        _G.KuroAutoBuso = state
    end
)

Components.CreateToggle(
    hakiSec,
    Theme,
    "Auto Ken",
    "Auto activate Ken Haki",
    false,
    function(state)
        _G.KuroAutoKen = state
    end
)

local mobSec = Components.CreateSection(fSetRight, Theme, "Mob Control")

Components.CreateToggle(
    mobSec,
    Theme,
    "Bring Mob",
    "Pull nearby mobs towards you",
    false,
    function(state)
        _G.KuroBringMob = state
    end
)

local bossLeft, bossRight = Components.CreateColumns(TabObjects["Boss Farm"])

local raidSec = Components.CreateSection(bossLeft, Theme, "Raid")

Components.CreateToggle(
    raidSec,
    Theme,
    "Auto Raid",
    "Auto buy chip and start raid",
    false,
    function(state)
        _G.KuroAutoRaid = state
    end
)

local bossKillSec = Components.CreateSection(bossRight, Theme, "Combat")

Components.CreateToggle(
    bossKillSec,
    Theme,
    "Instant Kill (Risk)",
    "Instantly kill bosses",
    false,
    function(state)
        _G.KuroInstantKill = state
    end
)

local dungeonLeft, _ = Components.CreateColumns(TabObjects["Dungeon"])
local dungeonSec = Components.CreateSection(dungeonLeft, Theme, "Dungeon")

Components.CreateToggle(
    dungeonSec,
    Theme,
    "Auto Dungeon",
    "Auto join and clear dungeon",
    false,
    function(state)
        _G.KuroAutoDungeon = state
    end
)

local prioLeft, prioRight = Components.CreateColumns(TabObjects["Prioritas Farm"])

local prioToggleSec = Components.CreateSection(prioLeft, Theme, "Priority Control")

Components.CreateToggle(
    prioToggleSec,
    Theme,
    "Enable Priority",
    "Pause farm if selected event triggers",
    false,
    function(state)
        _G.KuroFarmPriority = state
    end
)

local prioTargetSec = Components.CreateSection(prioRight, Theme, "Target Event")

local priorityEvents = { "None", "Raid", "Tyrant", "Cake Prince" }
_G.KuroPriorityType = priorityEvents[1]

Components.CreateDropdown(
    prioTargetSec,
    Theme,
    "Priority Event",
    "Choose which event interrupts farming",
    priorityEvents,
    priorityEvents[1],
    function(selectedEvent)
        _G.KuroPriorityType = selectedEvent
    end
)

local settingsLeft, settingsRight = Components.CreateColumns(TabObjects["Settings"])

_G.KuroWebhook = ""

local webhookSec = Components.CreateSection(settingsLeft, Theme, "Notifications")

local webhookPad = Instance.new("Frame")
webhookPad.Name = "WebhookHolder"
webhookPad.Size = UDim2.new(1, 0, 0, 0)
webhookPad.AutomaticSize = Enum.AutomaticSize.Y
webhookPad.BackgroundTransparency = 1
webhookPad.Parent = webhookSec

Components.CreateTextbox(
    webhookPad,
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

local themeSec = Components.CreateSection(settingsRight, Theme, "Appearance")

local themeWrap = Instance.new("Frame")
themeWrap.Name = "ThemeWrap"
themeWrap.Size = UDim2.new(1, 0, 0, 0)
themeWrap.AutomaticSize = Enum.AutomaticSize.Y
themeWrap.BackgroundTransparency = 1
themeWrap.Parent = themeSec

local themePad = Instance.new("UIPadding")
themePad.PaddingTop = UDim.new(0, 8)
themePad.PaddingBottom = UDim.new(0, 8)
themePad.PaddingLeft = UDim.new(0, 8)
themePad.PaddingRight = UDim.new(0, 8)
themePad.Parent = themeWrap

local themeGrid = Instance.new("Frame")
themeGrid.Name = "ThemeGrid"
themeGrid.Size = UDim2.new(1, 0, 0, 0)
themeGrid.AutomaticSize = Enum.AutomaticSize.Y
themeGrid.BackgroundTransparency = 1
themeGrid.BorderSizePixel = 0
themeGrid.Parent = themeWrap

local themeGridLayout = Instance.new("UIGridLayout")
themeGridLayout.Name = "ThemeGridLayout"
themeGridLayout.CellSize = UDim2.new(0.5, -4, 0, 66)
themeGridLayout.CellPadding = UDim2.new(0, 7, 0, 7)
themeGridLayout.FillDirectionMaxCells = 2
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

local okScript, errScript = pcall(function()
    return loadstring(game:HttpGet(ScriptsURL))()
end)

if not okScript then
    warn("[KuroHub] Script load warning:", errScript)
end
