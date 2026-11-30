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
_G.KuroQuest = QuestData

_G.KuroPH = _G.KuroPH or {
    FindPrehistoric = false,
    StartPrehistoric = false,
    InstantKillGolem = false,
    AvoidCrater = true,
    AutoCollectBones = false,
    AutoCollectEgg = false,
    IgnoreBones = false,
    IgnoreEggs = false,
    CraftMagnet = false,
    ResetAfter = false
}

_G.KuroEvents = _G.KuroEvents or {
    FindKitsune = false,
    CollectEmber = false,
    TradeEmber = false,
    KitsuneStatue = false,
    FindMirage = false,
    MirageHighest = false,
    CollectBlueGear = false,
    TradeSpy = false,
    FindGate = false,
    OpenGate = false,
    KillLeviathan = false,
    SpreadDamage = false,
    DamagePerSegment = 30000,
    ShootHeart = false,
    DeliverHeart = false,
    HeartDest = "Tiki",
    SelectedBoat = "Beast Hunter",
    IgniteTorches = false
}

local function stopFlyIfOff(state)
    if not state and _G.KuroScripts then
        _G.KuroScripts.StopTween()
    end
end

local KuroWindow = Window.Create(Theme, Components)

local Tabs = {
    { Name = "Status", Icon = "rbxassetid://10723407389" },
    { Name = "Farm", Icon = "rbxassetid://10734975486" },
    { Name = "Farm Settings", Icon = "rbxassetid://10734965702" },
    { Name = "Boss Farm", Icon = "rbxassetid://10734962068" },
    { Name = "Prioritas Farm", Icon = "rbxassetid://10734966248" },
    { Name = "Misc Farm", Icon = "rbxassetid://10723424505" },
    { Name = "Quest", Icon = "rbxassetid://10723376114" },
    { Name = "Items", Icon = "rbxassetid://10709782497" },
    { Name = "Raid", Icon = "rbxassetid://10723374276" },
    { Name = "Dungeon", Icon = "rbxassetid://10734951847" },
    { Name = "Sea Event", Icon = "rbxassetid://10709761530" },
    { Name = "Island Event", Icon = "rbxassetid://10723404337" },
    { Name = "Race", Icon = "rbxassetid://10709818534" },
    { Name = "Fruit", Icon = "rbxassetid://10709767827" },
    { Name = "Teleport", Icon = "rbxassetid://10734886004" },
    { Name = "Shop", Icon = "rbxassetid://10734956210" },
    { Name = "Pvp", Icon = "rbxassetid://10709812784" },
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

local MOON_PHASES = {
    ["9709149431"] = "Phase 🌕 : 8/8",
    ["9709149052"] = "Phase 🌔 : 7/8",
    ["9709143733"] = "Phase 🌓 : 6/8",
    ["9709135895"] = "Phase 🌒 : 5/8",
    ["9709150086"] = "Phase 🌑 : 4/8",
    ["9709139597"] = "Phase 🌘 : 3/8",
    ["9709149680"] = "Phase 🌗 : 2/8",
    ["9709150401"] = "Phase 🌖 : 1/8"
}

local function getMoonStatus()
    local sky = Lighting:FindFirstChildOfClass("Sky")
    if not sky then
        return "Phase 🌑 : 0/8 0 Sec"
    end

    local moonId = string.match(tostring(sky.MoonTextureId or ""), "%d+")
    local phaseText = MOON_PHASES[moonId] or "Phase 🌑 : 0/8"
    local clock = Lighting.ClockTime
    local hoursLeft = 0

    if clock >= 18 then
        hoursLeft = (24 - clock) + 5
    elseif clock < 5 then
        hoursLeft = 5 - clock
    else
        hoursLeft = 18 - clock
    end

    local secsLeft = math.max(0, math.floor(hoursLeft * 60))
    return phaseText .. " " .. tostring(secsLeft) .. " Sec"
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

local localStatsGrid = createGridSection(TabObjects["Status"], "Local Stats", 3)

local statElite = Components.CreateStatCard(localStatsGrid, Theme, "Elite Progress")
local statKen = Components.CreateStatCard(localStatsGrid, Theme, "Ken Level")
local statCakePrince = Components.CreateStatCard(localStatsGrid, Theme, "Cake Prince")
local statMirage = Components.CreateStatCard(localStatsGrid, Theme, "Mystic Island")
local statMoon = Components.CreateStatCard(localStatsGrid, Theme, "Moon Status")
local statPrehistoric = Components.CreateStatCard(localStatsGrid, Theme, "Prehistoric Island")
local statSpy = Components.CreateStatCard(localStatsGrid, Theme, "Spy Status")
local statAwakened = Components.CreateStatCard(localStatsGrid, Theme, "Awakened Bosses")
local statRaceTier = Components.CreateStatCard(localStatsGrid, Theme, "Race Tier")
local statPullLever = Components.CreateStatCard(localStatsGrid, Theme, "Pull Lever")

local cachedCakeStatus = "Killed: 0 / 500"
local cachedEliteCount = "Elite Progress: 0"
local cachedKenExp = "0 / 5000"
local cachedSpyStatus = "Checking..."
local cachedPullLever = "Pull Lever: ❌"
local cachedRaceTier = "Tier: 1"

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
                    cachedCakeStatus = "Killed: " .. tostring(killed) .. " / 500"
                elseif string.find(string.lower(cakeRes), "open", 1, true) then
                    cachedCakeStatus = "Portal Ready"
                end
            end

            local eliteRes = commF:InvokeServer("EliteHunter", "Progress")
            if type(eliteRes) == "string" then
                local count = string.match(eliteRes, "%d+")
                if count then
                    cachedEliteCount = "Elite Progress: " .. tostring(count)
                end
            end

            local kenRes = commF:InvokeServer("KenTalk", "Check")
            if type(kenRes) == "number" or type(kenRes) == "string" then
                cachedKenExp = tostring(kenRes) .. " / 5000"
            end

            local spyRes = commF:InvokeServer("InfoLeviathan", "1")
            if type(spyRes) == "string" then
                local lowerSpy = string.lower(spyRes)
                if string.find(lowerSpy, "ready", 1, true) or string.find(lowerSpy, "bribe", 1, true) or string.find(lowerSpy, "clue", 1, true) then
                    cachedSpyStatus = "Ready To Bribe Spy"
                elseif string.find(lowerSpy, "cool", 1, true) or string.find(lowerSpy, "wait", 1, true) then
                    cachedSpyStatus = "Spy On Cooldown"
                else
                    cachedSpyStatus = spyRes
                end
            end

            local leverRes = commF:InvokeServer("CheckTempleDoor")
            if leverRes == true or (type(leverRes) == "string" and string.find(string.lower(leverRes), "open", 1, true)) then
                cachedPullLever = "Pull Lever: ✅"
            else
                cachedPullLever = "Pull Lever: ❌"
            end

            local tierRes = commF:InvokeServer("Wenlocktoad", "1")
            if type(tierRes) == "number" then
                cachedRaceTier = "Tier: " .. tostring(tierRes)
            elseif LP.Character:FindFirstChild("RaceTransformed") then
                cachedRaceTier = "Tier: 4+"
            end
        end)

        task.wait(6)
    end
end)

task.spawn(function()
    while task.wait(1) do
        pcall(function()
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

            safeSet(statElite, cachedEliteCount)
            safeSet(statKen, cachedKenExp)

            local enemies = workspace:FindFirstChild("Enemies")
            local doughKing = (enemies and enemies:FindFirstChild("Dough King"))
                or ReplicatedStorage:FindFirstChild("Dough King")
            local cakePrince = (enemies and enemies:FindFirstChild("Cake Prince"))
                or ReplicatedStorage:FindFirstChild("Cake Prince")

            if doughKing then
                safeSet(statCakePrince, "Dough King Spawned")
            elseif cakePrince then
                safeSet(statCakePrince, "Cake Prince Spawned")
            else
                safeSet(statCakePrince, cachedCakeStatus)
            end

            safeSet(statMirage, "Mirage Island: " .. (findLocation("Mirage Island", "MysticIsland") and "✅" or "❌"))
            safeSet(statMoon, getMoonStatus())
            safeSet(statPrehistoric, "Prehistoric Island: " .. (findLocation("Prehistoric Island", "PrehistoricIsland") and "✅" or "❌"))
            safeSet(statSpy, cachedSpyStatus)
            safeSet(statAwakened, "Auto Awakened Bosses is " .. (_G.KuroAutoAwakened and "on" or "off"))
            safeSet(statRaceTier, cachedRaceTier)
            safeSet(statPullLever, cachedPullLever)
        end)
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
        stopFlyIfOff(state)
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
        stopFlyIfOff(state)
    end
)

local fSetLeft, fSetRight = Components.CreateColumns(TabObjects["Farm Settings"])

local combatSec = Components.CreateSection(fSetLeft, Theme, "Combat & Weapon")
_G.KuroSelectWeapon = "Melee"
_G.KuroAutoEquip = true
_G.KuroBasicAttack = true
_G.KuroUseSkills = false

Components.CreateDropdown(combatSec, Theme, "Select Weapon", "Weapon category", { "Melee", "Sword", "Blox Fruit", "Gun" }, "Melee", function(v)
    _G.KuroSelectWeapon = v
end)
Components.CreateToggle(combatSec, Theme, "Auto Equip", "Equip selected weapon", true, function(s)
    _G.KuroAutoEquip = s
end)
Components.CreateToggle(combatSec, Theme, "Auto Basic Attack", "Primary M1 attack", true, function(s)
    _G.KuroBasicAttack = s
end)
Components.CreateToggle(combatSec, Theme, "Use Skills (Non-Melee)", "Optional Z/X/C/V skills", false, function(s)
    _G.KuroUseSkills = s
end)

local distSec = Components.CreateSection(fSetLeft, Theme, "Position Offset")
_G.KuroDistX, _G.KuroDistY, _G.KuroDistZ = 0, 18, 0
_G.KuroFarmHeight = 18

Components.CreateSlider(distSec, Theme, "Distance X", "Left/Right offset", -20, 20, 1, 0, function(v)
    _G.KuroDistX = v
end)
Components.CreateSlider(distSec, Theme, "Distance Y", "Height above NPC", 5, 35, 1, 18, function(v)
    _G.KuroDistY = v
    _G.KuroFarmHeight = v
end)
Components.CreateSlider(distSec, Theme, "Distance Z", "Front/Back offset", -20, 20, 1, 0, function(v)
    _G.KuroDistZ = v
end)

local buffSec = Components.CreateSection(fSetRight, Theme, "Haki & Race")
_G.KuroAutoBuso = true
_G.KuroAutoKen = false
_G.KuroAutoRaceV3 = false
_G.KuroAutoRaceV4 = false

Components.CreateToggle(buffSec, Theme, "Auto Buso", "Activate Buso Haki", true, function(s)
    _G.KuroAutoBuso = s
end)
Components.CreateToggle(buffSec, Theme, "Auto Ken", "Activate Ken Haki", false, function(s)
    _G.KuroAutoKen = s
end)
Components.CreateToggle(buffSec, Theme, "Auto Race V3", "Trigger Race V3", false, function(s)
    _G.KuroAutoRaceV3 = s
end)
Components.CreateToggle(buffSec, Theme, "Auto Race V4", "Trigger Race V4", false, function(s)
    _G.KuroAutoRaceV4 = s
end)

local moveSec = Components.CreateSection(fSetRight, Theme, "Movement & Mob")
_G.KuroBringMob, _G.KuroTweenSpeed = true, 300

Components.CreateToggle(moveSec, Theme, "Bring Mob", "Group nearby mobs", true, function(s)
    _G.KuroBringMob = s
end)
Components.CreateSlider(moveSec, Theme, "Tween Speed", "Studs per second", 150, 350, 5, 300, function(v)
    _G.KuroTweenSpeed = v
end)

local holdSec = Components.CreateSection(fSetRight, Theme, "Skill Hold (Optional)")
_G.KuroHold = { Z = 0, X = 0, C = 0, V = 0 }

for _, key in ipairs({ "Z", "X", "C", "V" }) do
    Components.CreateSlider(holdSec, Theme, "Hold " .. key, "Hold duration (sec)", 0, 3, 0.1, 0, function(v)
        _G.KuroHold[key] = v
    end)
end

local shopLeft, shopRight = Components.CreateColumns(TabObjects["Shop"])

local function buyItem(...)
    local args = { ... }
    pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local commF = remotes and remotes:FindFirstChild("CommF_")
        if commF then
            commF:InvokeServer(unpack(args))
        end
    end)
end

local function buildShopSection(parent, sectionTitle, items)
    local sec = Components.CreateSection(parent, Theme, sectionTitle)
    for _, item in ipairs(items) do
        Components.CreateButton(sec, Theme, item[1], item[2], item[3], function()
            buyItem(unpack(item[4]))
        end)
    end
end

buildShopSection(shopLeft, "Abilities", {
    { "Air Jump", "Double jump ability", "$10K", { "BuyHaki", "Geppo" } },
    { "Aura (Buso)", "Armament Haki", "$25K", { "BuyHaki", "Buso" } },
    { "Flash Step", "Short teleport", "$100K", { "BuyHaki", "Soru" } },
    { "Instinct (Ken)", "Observation Haki", "$750K", { "KenTalk", "Buy" } }
})

buildShopSection(shopLeft, "Races & Fragments", {
    { "Ghoul Race", "Switch to Ghoul", "100 Ecto", { "Ectoplasm", "Change", 4 } },
    { "Cyborg Race", "Switch to Cyborg", "2.5K F", { "CyborgTrainer", "Buy" } },
    { "Draco Race", "Switch to Draco", "Dragon", { "DracoTrainer", "Buy" } },
    { "Stat Refund", "Reset stat points", "2.5K F", { "BlackbeardReward", "Refund", "2" } },
    { "Race Reroll", "Reroll current race", "3K F", { "BlackbeardReward", "Reroll", "2" } }
})

buildShopSection(shopRight, "Fighting Styles", {
    { "Dark Step", "Sanji style", "$150K", { "BuyBlackLeg" } },
    { "Electric", "Mink style", "$500K", { "BuyElectro" } },
    { "Water Kung Fu", "Fishman style", "$750K", { "BuyFishmanKarate" } },
    { "Dragon Breath", "Sabo claw", "1.5K F", { "BlackbeardReward", "DragonClaw", "2" } },
    { "Superhuman", "Combined martial arts", "$3M", { "BuySuperhuman" } },
    { "Death Step", "Upgraded Dark Step", "$2.5M", { "BuyDeathStep" } },
    { "Sharkman Karate", "Upgraded Kung Fu", "$2.5M", { "BuySharkmanKarate" } },
    { "Electric Claw", "Upgraded Electric", "$3M", { "BuyElectricClaw" } },
    { "Dragon Talon", "Upgraded Dragon", "$3M", { "BuyDragonTalon" } },
    { "Godhuman", "Ultimate martial arts", "$5M", { "BuyGodhuman" } },
    { "Sanguine Art", "Vampiric style", "$5M", { "BuySanguineArt" } }
})

buildShopSection(shopRight, "Swords & Guns", {
    { "Dual-Headed Blade", "Double blade sword", "$400K", { "BuyItem", "Dual-Headed Blade" } },
    { "Soul Cane", "Ice sword", "$750K", { "BuyItem", "Soul Cane" } },
    { "Bisento", "Whitebeard polearm", "$1M", { "BuyItem", "Bisento" } },
    { "Bizarre Revolver", "Ectoplasm gun", "25 Ecto", { "Ectoplasm", "Buy", 1 } },
    { "Kabucha", "Sling weapon", "1.5K F", { "BlackbeardReward", "Slingshot", "2" } },
    { "Skull Guitar", "Soul guitar gun", "5K F", { "soulGuitarBuy", true } }
})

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
        stopFlyIfOff(state)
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
        stopFlyIfOff(state)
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
_G.KuroWebhookConfig = {
    RandomFruit = true,
    FruitStorage = true,
    KickDisconnect = true,
    EventSpawn = false,
    LevelUp = false
}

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
        if string.find(text, "discord.com/api/webhooks/", 1, true) then
            _G.KuroWebhook = text
        else
            _G.KuroWebhook = ""
        end
    end
)

Components.CreateButton(webhookSec, Theme, "Test Webhook", "Send test embed to Discord", "Test", function()
    if Webhook and Webhook.SendConnection then
        Webhook.SendConnection(_G.KuroWebhook)
    end
end)

Components.CreateToggle(webhookSec, Theme, "Notify Random / Found Fruit", "Alert on gacha or rare loot", true, function(s)
    _G.KuroWebhookConfig.RandomFruit = s
end)

Components.CreateToggle(webhookSec, Theme, "Notify Fruit Storage", "Alert when storing fruit", true, function(s)
    _G.KuroWebhookConfig.FruitStorage = s
end)

Components.CreateToggle(webhookSec, Theme, "Notify Kick / Disconnect", "Alert on kick or server leave", true, function(s)
    _G.KuroWebhookConfig.KickDisconnect = s
end)

Components.CreateToggle(webhookSec, Theme, "Notify Island Events", "Alert when sea/island events spawn", false, function(s)
    _G.KuroWebhookConfig.EventSpawn = s
end)

Components.CreateToggle(webhookSec, Theme, "Notify Level Up", "Alert when character levels up", false, function(s)
    _G.KuroWebhookConfig.LevelUp = s
end)

local tpLeft, tpRight = Components.CreateColumns(TabObjects["Teleport"])

local seaIslands = {
    [2753915549] = { "Starter Island (Pirate)", "Starter Island (Marine)", "Jungle", "Pirate Village", "Desert", "Middle Town", "Frozen Village", "Marineford", "Skylands", "Prison", "Colosseum", "Magma Village", "Underwater City", "Fountain City" },
    [4442272183] = { "Kingdom of Rose", "Cafe", "Green Zone", "Graveyard", "Snow Mountain", "Hot and Cold", "Cursed Ship", "Ice Castle", "Forgotten Island" },
    [7449423635] = { "Port Town", "Hydra Island", "Great Tree", "Floating Turtle", "Castle on the Sea", "Haunted Castle", "Sea of Treats", "Tiki Outpost" }
}
local currentIslands = seaIslands[game.PlaceId] or seaIslands[2753915549]
local selectedIsland = currentIslands[1]

local islandSec = Components.CreateSection(tpLeft, Theme, "Island Navigation")
Components.CreateDropdown(islandSec, Theme, "Select Island", "Choose destination island", currentIslands, selectedIsland, function(v)
    selectedIsland = v
end)
Components.CreateButton(islandSec, Theme, "Teleport to Island", "Tween to selected island", "Go", function()
    if _G.KuroScripts then _G.KuroScripts.TeleportToIsland(selectedIsland) end
end)
Components.CreateButton(islandSec, Theme, "Stop Tween", "Cancel active movement", "Stop", function()
    if _G.KuroScripts then _G.KuroScripts.StopTween() end
end)

local npcSec = Components.CreateSection(tpLeft, Theme, "NPC Navigation")
local targetNPC = ""
Components.CreateTextbox(npcSec, Theme, "NPC Name", "Type NPC name (e.g. Blox Fruit Dealer)", "Blox Fruit Dealer", "", function(txt)
    targetNPC = txt
end)
Components.CreateButton(npcSec, Theme, "Teleport to NPC", "Find & tween to NPC", "Go", function()
    if _G.KuroScripts then _G.KuroScripts.TeleportToNPC(targetNPC) end
end)

local serverSec = Components.CreateSection(tpRight, Theme, "Server Controls")
local inputJobId = ""
Components.CreateButton(serverSec, Theme, "Copy JobId", "Copy current server ID", "Copy", function()
    if setclipboard then setclipboard(tostring(game.JobId)) end
end)
Components.CreateTextbox(serverSec, Theme, "Target JobId", "Paste server JobId here", "xxxxxxxx-xxxx-xxxx...", "", function(txt)
    inputJobId = txt
end)
Components.CreateButton(serverSec, Theme, "Join JobId", "Teleport to specific server", "Join", function()
    if _G.KuroScripts then _G.KuroScripts.JoinByJobId(inputJobId) end
end)
Components.CreateButton(serverSec, Theme, "Rejoin Server", "Reconnect to current server", "Rejoin", function()
    if _G.KuroScripts then _G.KuroScripts.RejoinServer() end
end)
Components.CreateButton(serverSec, Theme, "Server Hop", "Switch to another public server", "Hop", function()
    if _G.KuroScripts then _G.KuroScripts.ServerHop() end
end)

local ieLeft, ieRight = Components.CreateColumns(TabObjects["Island Event"])

local eventList = { "Mirage Island", "Kitsune Island", "Prehistoric Island", "Frozen Dimension" }
_G.KuroSelectedIslandEvent = eventList[1]
_G.KuroAutoIslandEvent = false

local ieAutoSec = Components.CreateSection(ieLeft, Theme, "Auto Event Finder")
Components.CreateDropdown(ieAutoSec, Theme, "Target Event", "Select sea event island", eventList, eventList[1], function(v)
    _G.KuroSelectedIslandEvent = v
end)
Components.CreateToggle(ieAutoSec, Theme, "Auto Tween to Event", "Fly automatically when island spawns", false, function(s)
    _G.KuroAutoIslandEvent = s
    stopFlyIfOff(s)
end)
Components.CreateButton(ieAutoSec, Theme, "Stop Tween", "Cancel active movement", "Stop", function()
    if _G.KuroScripts then _G.KuroScripts.StopTween() end
end)

local leviSec = Components.CreateSection(ieLeft, Theme, "Leviathan")
Components.CreateToggle(leviSec, Theme, "Auto Kill Leviathan", "Hover above & attack Leviathan", false, function(s)
    _G.KuroEvents.KillLeviathan = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(leviSec, Theme, "Spread Damage Across Segments", "Rotate segments after threshold", false, function(s)
    _G.KuroEvents.SpreadDamage = s
end)
Components.CreateSlider(leviSec, Theme, "Damage Per Segment", "Damage limit before switching segment", 5000, 100000, 2500, 30000, function(v)
    _G.KuroEvents.DamagePerSegment = v
end)
Components.CreateToggle(leviSec, Theme, "Auto Find Leviathan Gate", "Tween to Frozen Dimension gate", false, function(s)
    _G.KuroEvents.FindGate = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(leviSec, Theme, "Auto Open Gate", "Trigger gate interaction", false, function(s)
    _G.KuroEvents.OpenGate = s
end)
Components.CreateToggle(leviSec, Theme, "Auto Trade Spy", "Bribe Spy NPC automatically", false, function(s)
    _G.KuroEvents.TradeSpy = s
end)

local heartSec = Components.CreateSection(ieLeft, Theme, "Leviathan Heart")
Components.CreateToggle(heartSec, Theme, "Auto Shoot Leviathan Heart", "Harpoon the dropped heart", false, function(s)
    _G.KuroEvents.ShootHeart = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(heartSec, Theme, "Auto Deliver Leviathan Heart", "Guide boat with heart to target", false, function(s)
    _G.KuroEvents.DeliverHeart = s
end)
Components.CreateDropdown(heartSec, Theme, "Heart Delivery Destination", "Select delivery island", { "Tiki", "Hydra" }, "Tiki", function(v)
    _G.KuroEvents.HeartDest = v
end)
local boatDrop = Components.CreateDropdown(heartSec, Theme, "Select Boat", "Choose active boat", { "Beast Hunter" }, "Beast Hunter", function(v)
    _G.KuroEvents.SelectedBoat = v
end)
Components.CreateButton(heartSec, Theme, "Refresh Boat List", "Rescan spawned boats in map", "Refresh", function()
    if _G.KuroScripts and boatDrop and boatDrop.Refresh then
        boatDrop:Refresh(_G.KuroScripts.GetBoatNames())
    end
end)
Components.CreateToggle(heartSec, Theme, "Auto Ignite Hydra Torches", "Light torches around Hydra Island", false, function(s)
    _G.KuroEvents.IgniteTorches = s
    stopFlyIfOff(s)
end)

local kitSec = Components.CreateSection(ieRight, Theme, "Kitsune Event")
Components.CreateToggle(kitSec, Theme, "Auto Collect Azure Ember", "Gather floating Azure Embers", false, function(s)
    _G.KuroEvents.CollectEmber = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(kitSec, Theme, "Auto Trade Azure Ember", "Offer embers at Kitsune Shrine", false, function(s)
    _G.KuroEvents.TradeEmber = s
    stopFlyIfOff(s)
end)
Components.CreateButton(kitSec, Theme, "Teleport Kitsune Island", "Tween directly to Kitsune Island", "Go", function()
    if _G.KuroScripts then _G.KuroScripts.TeleportToIslandEvent("Kitsune Island") end
end)
Components.CreateToggle(kitSec, Theme, "Auto Find Kitsune Island", "Fly automatically when spawned", false, function(s)
    _G.KuroEvents.FindKitsune = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(kitSec, Theme, "Auto Kitsune Statue", "Interact with Kitsune Statue", false, function(s)
    _G.KuroEvents.KitsuneStatue = s
    stopFlyIfOff(s)
end)

local mirageSec = Components.CreateSection(ieRight, Theme, "Mirage Island")
Components.CreateButton(mirageSec, Theme, "Teleport Mirage Island", "Tween directly to Mirage Island", "Go", function()
    if _G.KuroScripts then _G.KuroScripts.TeleportToIslandEvent("Mirage Island") end
end)
Components.CreateToggle(mirageSec, Theme, "Auto Find Mirage Island", "Fly automatically when spawned", false, function(s)
    _G.KuroEvents.FindMirage = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(mirageSec, Theme, "Tween to Highest Point", "Go to peak for moon resonance", false, function(s)
    _G.KuroEvents.MirageHighest = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(mirageSec, Theme, "Auto Collect Blue Gear", "Find & grab hidden Blue Gear", false, function(s)
    _G.KuroEvents.CollectBlueGear = s
    stopFlyIfOff(s)
end)

local phSec = Components.CreateSection(ieRight, Theme, "Prehistoric Event")
Components.CreateToggle(phSec, Theme, "Find Prehistoric", "Tween to Prehistoric Island", false, function(s)
    _G.KuroPH.FindPrehistoric = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(phSec, Theme, "Start Prehistoric", "Trigger relic & lower volcano pressure", false, function(s)
    _G.KuroPH.StartPrehistoric = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(phSec, Theme, "Instant Kill Golem", "Eliminate Lava Golems automatically", false, function(s)
    _G.KuroPH.InstantKillGolem = s
end)
Components.CreateToggle(phSec, Theme, "Avoid Volcano Crater", "Keep safe distance from top lava", true, function(s)
    _G.KuroPH.AvoidCrater = s
end)
Components.CreateToggle(phSec, Theme, "Auto Craft Volcano Magnet", "Craft Volcanic Magnet if missing", false, function(s)
    _G.KuroPH.CraftMagnet = s
end)
Components.CreateToggle(phSec, Theme, "Auto Collect Bones", "Collect Dinosaur Bones", false, function(s)
    _G.KuroPH.AutoCollectBones = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(phSec, Theme, "Auto Collect Egg", "Grab Dragon Egg", false, function(s)
    _G.KuroPH.AutoCollectEgg = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(phSec, Theme, "Ignore Bones", "Skip Dinosaur Bones", false, function(s)
    _G.KuroPH.IgnoreBones = s
end)
Components.CreateToggle(phSec, Theme, "Ignore Eggs", "Skip Dragon Egg", false, function(s)
    _G.KuroPH.IgnoreEggs = s
end)
Components.CreateToggle(phSec, Theme, "Reset After Prehistoric", "Reset character after looting", false, function(s)
    _G.KuroPH.ResetAfter = s
end)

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
