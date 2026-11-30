local LibraryURL = "https://raw.githubusercontent.com/YanKuro12/Library/main/main.lua"
local ScriptsURL = "https://raw.githubusercontent.com/YanKuro12/Kuro-Hub/main/script.lua"

local KuroLib = loadstring(game:HttpGet(LibraryURL))()

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")

local LP = Players.LocalPlayer

local Theme = KuroLib.Theme
local Components = KuroLib.Components
local Window = KuroLib.Window
local Webhook = KuroLib.Webhook
local Events = KuroLib.Events
local StatusLib = KuroLib.Status
local QuestData = KuroLib.Quest

_G.KuroQuest = QuestData
_G.KuroWebhook = ""
_G.KuroWebhookConfig = {
    RandomFruit = true,
    FruitStorage = true,
    KickDisconnect = true,
    EventSpawn = false,
    LevelUp = false
}

_G.KuroFarm = {
    AutoLevel = false,
    AcceptQuest = false,
    AutoNearest = false,
    MasteryMode = "Level",
    AutoMastery = false,
    MasteryHealth = 25
}

_G.KuroBoss = {
    SelectedBoss = "All",
    AutoSelected = false,
    AutoAll = false,
    HopNoBoss = false,
    InstantKill = false,
    AutoAwakened = false
}

_G.KuroPriority = {
    Enabled = false,
    PauseLowHP = false,
    SafeHP = 30,
    EventType = "None"
}

_G.KuroMisc = {
    AutoChest = false,
    StopRareItem = true,
    AutoBones = false,
    AutoSurprise = false,
    AutoEctoplasm = false,
    AutoFactory = false,
    AutoPirateRaid = false,
    AutoElite = false,
    AutoKenFarm = false
}

_G.KuroQuests = {
    AutoSaber = false,
    AutoPole = false,
    AutoBartilo = false,
    AutoColosseum = false,
    AutoSecondSea = false,
    AutoThirdSea = false,
    AutoGodhuman = false,
    AutoYama = false,
    AutoTushita = false,
    AutoCDK = false,
    AutoSoulGuitar = false
}

_G.KuroItems = {
    AutoSwordDealer = false,
    AutoHakiDealer = false,
    AutoDarkCoat = false,
    AutoPaleScarf = false,
    AutoValkyrie = false,
    CraftMonsterMagnet = false,
    CraftVolcanicMagnet = false,
    AutoUpgrade = false
}

_G.KuroRaid = {
    SelectedChip = "Flame",
    AutoBuyChip = false,
    AutoStart = false,
    AutoNextIsland = false,
    KillAura = false,
    AutoAwaken = false
}

_G.KuroDungeon = {
    Mode = "Normal",
    AutoJoin = false,
    AutoClear = false,
    AutoReward = false
}

_G.KuroSea = {
    SelectedBoat = "Guardian",
    AutoSail = false,
    AvoidRocks = true,
    BoatSpeed = 250,
    AutoTerrorshark = false,
    AutoSeaBeast = false,
    AutoShipRaid = false,
    AutoSharkHunter = false,
    AutoShipwreck = false,
    AutoTreasureIsland = false
}

_G.KuroPH = {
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

_G.KuroEvents = {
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

_G.KuroRace = {
    AutoV2 = false,
    AutoV3 = false,
    AutoPullLever = false,
    AutoTrial = false,
    AutoTrainV4 = false,
    AutoBuyGear = false
}

_G.KuroFruit = {
    AutoRandom = false,
    AutoStore = false,
    AutoCollect = false,
    AutoBring = false,
    SniperTarget = "Kitsune-Kitsune",
    AutoBuySniper = false,
    HopFruit = false
}

_G.KuroPvp = {
    TargetPlayer = "",
    Spectate = false,
    TweenTarget = false,
    Aimbot = false,
    AutoBounty = false,
    EscapeHP = 35
}

local function hasActiveFlight()
    local f, b, m, q, i, r, d, s, e, p, rc, fr, pv =
        _G.KuroFarm, _G.KuroBoss, _G.KuroMisc, _G.KuroQuests, _G.KuroItems,
        _G.KuroRaid, _G.KuroDungeon, _G.KuroSea, _G.KuroEvents, _G.KuroPH,
        _G.KuroRace, _G.KuroFruit, _G.KuroPvp

    return f.AutoLevel or f.AutoNearest or f.AutoMastery
        or b.AutoSelected or b.AutoAll or b.AutoAwakened
        or m.AutoChest or m.AutoBones or m.AutoEctoplasm or m.AutoFactory or m.AutoPirateRaid or m.AutoElite or m.AutoKenFarm
        or q.AutoSaber or q.AutoPole or q.AutoBartilo or q.AutoColosseum or q.AutoSecondSea or q.AutoThirdSea or q.AutoGodhuman or q.AutoYama or q.AutoTushita or q.AutoCDK or q.AutoSoulGuitar
        or i.AutoDarkCoat or i.AutoPaleScarf or i.AutoValkyrie
        or r.AutoStart or r.AutoNextIsland or r.KillAura
        or d.AutoJoin or d.AutoClear
        or s.AutoSail or s.AutoTerrorshark or s.AutoSeaBeast or s.AutoShipRaid or s.AutoSharkHunter or s.AutoShipwreck or s.AutoTreasureIsland
        or _G.KuroAutoIslandEvent or e.FindKitsune or e.CollectEmber or e.TradeEmber or e.KitsuneStatue or e.FindMirage or e.MirageHighest or e.CollectBlueGear or e.FindGate or e.KillLeviathan or e.ShootHeart or e.IgniteTorches
        or p.FindPrehistoric or p.StartPrehistoric or p.AutoCollectBones or p.AutoCollectEgg
        or rc.AutoV2 or rc.AutoV3 or rc.AutoPullLever or rc.AutoTrial or rc.AutoTrainV4
        or fr.AutoCollect or pv.TweenTarget or pv.AutoBounty
end

local function stopFlyIfOff(state)
    if not state and not hasActiveFlight() and _G.KuroScripts and _G.KuroScripts.StopTween then
        _G.KuroScripts.StopTween()
    end
end

local function invokeComm(...)
    local args = { ... }
    local ok, res = pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local commF = remotes and remotes:FindFirstChild("CommF_")
        if commF then
            return commF:InvokeServer(unpack(args))
        end
    end)
    return ok and res or nil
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

local statusCards = {
    Level = statLevel,
    Beli = statBeli,
    Fragments = statFragments,
    Race = statRace,
    Elite = statElite,
    Ken = statKen,
    CakePrince = statCakePrince,
    Mirage = statMirage,
    Moon = statMoon,
    Prehistoric = statPrehistoric,
    Spy = statSpy,
    Awakened = statAwakened,
    RaceTier = statRaceTier,
    PullLever = statPullLever
}

if StatusLib and StatusLib.Start then
    StatusLib.Start(statusCards)
else
    task.spawn(function()
        while task.wait(2) do
            pcall(function()
                local data = LP:FindFirstChild("Data")
                if data then
                    if statLevel and statLevel.set and data:FindFirstChild("Level") then statLevel.set(tostring(data.Level.Value)) end
                    if statBeli and statBeli.set and data:FindFirstChild("Beli") then statBeli.set("$" .. tostring(data.Beli.Value)) end
                    if statFragments and statFragments.set and data:FindFirstChild("Fragments") then statFragments.set(tostring(data.Fragments.Value)) end
                    if statRace and statRace.set and data:FindFirstChild("Race") then statRace.set(tostring(data.Race.Value)) end
                end
            end)
        end
    end)
end

local farmLeft, farmRight = Components.CreateColumns(TabObjects["Farm"])

local mainFarmSec = Components.CreateSection(farmLeft, Theme, "Main Farm")
Components.CreateToggle(mainFarmSec, Theme, "Auto Farm Level", "Farm mobs matching your current level", false, function(s)
    _G.KuroAutoFarm = s
    _G.KuroFarm.AutoLevel = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(mainFarmSec, Theme, "Accept Quest at NPC", "Automatically claim quest before farming", false, function(s)
    _G.KuroAcceptQuest = s
    _G.KuroFarm.AcceptQuest = s
end)
Components.CreateToggle(mainFarmSec, Theme, "Auto Farm Nearest", "Attack closest enemies around you", false, function(s)
    _G.KuroFarm.AutoNearest = s
    stopFlyIfOff(s)
end)

local masterySec = Components.CreateSection(farmRight, Theme, "Mastery Farm")
Components.CreateDropdown(masterySec, Theme, "Mastery Spot", "Select enemy group for mastery", { "Level", "Bones", "Cake" }, "Level", function(v)
    _G.KuroMasteryMode = v
    _G.KuroFarm.MasteryMode = v
end)
Components.CreateToggle(masterySec, Theme, "Auto Mastery", "Switch to selected weapon at low mob HP", false, function(s)
    _G.KuroAutoMastery = s
    _G.KuroFarm.AutoMastery = s
    stopFlyIfOff(s)
end)
Components.CreateSlider(masterySec, Theme, "Skill Kill HP %", "Mob HP % threshold for mastery skill", 5, 80, 5, 25, function(v)
    _G.KuroFarm.MasteryHealth = v
end)

local fSetLeft, fSetRight = Components.CreateColumns(TabObjects["Farm Settings"])

local combatSec = Components.CreateSection(fSetLeft, Theme, "Combat & Weapon")
_G.KuroSelectWeapon = "Melee"
_G.KuroAutoEquip = true
_G.KuroBasicAttack = true
_G.KuroUseSkills = false

Components.CreateDropdown(combatSec, Theme, "Select Weapon", "Active combat category", { "Melee", "Sword", "Blox Fruit", "Gun" }, "Melee", function(v)
    _G.KuroSelectWeapon = v
end)
Components.CreateToggle(combatSec, Theme, "Auto Equip", "Automatically equip chosen weapon", true, function(s)
    _G.KuroAutoEquip = s
end)
Components.CreateToggle(combatSec, Theme, "Auto Basic Attack", "Fast M1 melee/sword attack", true, function(s)
    _G.KuroBasicAttack = s
end)
Components.CreateToggle(combatSec, Theme, "Use Skills", "Cast Z/X/C/V skills during farm", false, function(s)
    _G.KuroUseSkills = s
end)

local distSec = Components.CreateSection(fSetLeft, Theme, "Position Offset")
_G.KuroDistX, _G.KuroDistY, _G.KuroDistZ = 0, 18, 0
_G.KuroFarmHeight = 18

Components.CreateSlider(distSec, Theme, "Distance X", "Left/Right offset", -20, 20, 1, 0, function(v)
    _G.KuroDistX = v
end)
Components.CreateSlider(distSec, Theme, "Distance Y", "Hover height above NPC/Boss", 5, 35, 1, 18, function(v)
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

Components.CreateToggle(buffSec, Theme, "Auto Buso", "Keep Armament Haki active", true, function(s)
    _G.KuroAutoBuso = s
end)
Components.CreateToggle(buffSec, Theme, "Auto Ken", "Keep Observation Haki active", false, function(s)
    _G.KuroAutoKen = s
end)
Components.CreateToggle(buffSec, Theme, "Auto Race V3", "Trigger Race V3 skill automatically", false, function(s)
    _G.KuroAutoRaceV3 = s
end)
Components.CreateToggle(buffSec, Theme, "Auto Race V4", "Trigger Awakening transformation", false, function(s)
    _G.KuroAutoRaceV4 = s
end)

local moveSec = Components.CreateSection(fSetRight, Theme, "Movement & Mob")
_G.KuroBringMob = true
_G.KuroTweenSpeed = 300

Components.CreateToggle(moveSec, Theme, "Bring Mob", "Magnetize nearby mobs together", true, function(s)
    _G.KuroBringMob = s
end)
Components.CreateSlider(moveSec, Theme, "Tween Speed", "Flight movement speed", 150, 350, 5, 300, function(v)
    _G.KuroTweenSpeed = v
end)

local holdSec = Components.CreateSection(fSetRight, Theme, "Skill Hold Duration")
_G.KuroHold = { Z = 0, X = 0, C = 0, V = 0 }
for _, key in ipairs({ "Z", "X", "C", "V" }) do
    Components.CreateSlider(holdSec, Theme, "Hold " .. key, "Hold time in seconds", 0, 3, 0.1, 0, function(v)
        _G.KuroHold[key] = v
    end)
end

local bossLeft, bossRight = Components.CreateColumns(TabObjects["Boss Farm"])

local bossList = { "All", "Saber Expert", "Diamond", "Jeremy", "Fajita", "Don Swan", "Smoke Admiral", "Cursed Captain", "Darkbeard", "Order", "Awakened Ice Admiral", "Tide Keeper", "Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Cake Queen", "Longma", "Soul Reaper", "Dough King", "Cake Prince", "rip_indra True Form", "Tyrant of the Skies" }
local bossSelectSec = Components.CreateSection(bossLeft, Theme, "Target Boss")
local bossDrop = Components.CreateDropdown(bossSelectSec, Theme, "Select Boss", "Choose specific boss target", bossList, "All", function(v)
    _G.KuroBoss.SelectedBoss = v
end)
Components.CreateButton(bossSelectSec, Theme, "Refresh Spawned Bosses", "Scan active bosses in current server", "Refresh", function()
    local found = { "All" }
    local enemies = Workspace:FindFirstChild("Enemies")
    if enemies then
        for _, mob in ipairs(enemies:GetChildren()) do
            local hum = mob:FindFirstChildOfClass("Humanoid")
            if hum and hum.MaxHealth >= 25000 and not table.find(found, mob.Name) then
                table.insert(found, mob.Name)
            end
        end
    end
    if bossDrop and bossDrop.Refresh then
        bossDrop:Refresh(#found > 1 and found or bossList)
    end
end)
Components.CreateToggle(bossSelectSec, Theme, "Auto Farm Selected Boss", "Hover above & defeat chosen boss", false, function(s)
    _G.KuroBoss.AutoSelected = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(bossSelectSec, Theme, "Auto Farm All Bosses", "Defeat every spawned boss in server", false, function(s)
    _G.KuroBoss.AutoAll = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(bossSelectSec, Theme, "Hop Server If No Boss", "Server hop when target boss is absent", false, function(s)
    _G.KuroBoss.HopNoBoss = s
end)

local bossCombatSec = Components.CreateSection(bossRight, Theme, "Boss Combat")
Components.CreateToggle(bossCombatSec, Theme, "Instant Kill (Risk)", "Eliminate low-HP bosses immediately", false, function(s)
    _G.KuroInstantKill = s
    _G.KuroBoss.InstantKill = s
end)
Components.CreateToggle(bossCombatSec, Theme, "Auto Awakened Bosses", "Prioritize rip_indra, Dough King & Tyrant", false, function(s)
    _G.KuroAutoAwakened = s
    _G.KuroBoss.AutoAwakened = s
    stopFlyIfOff(s)
end)

local prioLeft, prioRight = Components.CreateColumns(TabObjects["Prioritas Farm"])

local prioToggleSec = Components.CreateSection(prioLeft, Theme, "Priority Control")
Components.CreateToggle(prioToggleSec, Theme, "Enable Priority", "Pause regular farm when event triggers", false, function(s)
    _G.KuroFarmPriority = s
    _G.KuroPriority.Enabled = s
end)
Components.CreateToggle(prioToggleSec, Theme, "Pause Farm on Low HP", "Fly high & regenerate when HP drops", false, function(s)
    _G.KuroPriority.PauseLowHP = s
end)
Components.CreateSlider(prioToggleSec, Theme, "Safe HP Threshold %", "Minimum HP % before retreating", 10, 80, 5, 30, function(v)
    _G.KuroPriority.SafeHP = v
end)

local prioTargetSec = Components.CreateSection(prioRight, Theme, "Target Event")
Components.CreateDropdown(prioTargetSec, Theme, "Priority Event", "Select event that overrides farming", { "None", "Raid", "Tyrant", "Cake Prince", "Elite Hunter" }, "None", function(v)
    _G.KuroPriorityType = v
    _G.KuroPriority.EventType = v
end)

local miscLeft, miscRight = Components.CreateColumns(TabObjects["Misc Farm"])

local resSec = Components.CreateSection(miscLeft, Theme, "Resources & Materials")
Components.CreateToggle(resSec, Theme, "Auto Chest Tween", "Fly across map collecting chests", false, function(s)
    _G.KuroMisc.AutoChest = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(resSec, Theme, "Stop Chest on Rare Item", "Pause on God's Chalice or Fist of Darkness", true, function(s)
    _G.KuroMisc.StopRareItem = s
end)
Components.CreateToggle(resSec, Theme, "Auto Farm Bones", "Farm Haunted Castle mobs for Bones", false, function(s)
    _G.KuroMisc.AutoBones = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(resSec, Theme, "Auto Random Surprise", "Roll Death King surprise with Bones", false, function(s)
    _G.KuroMisc.AutoSurprise = s
end)
Components.CreateToggle(resSec, Theme, "Auto Farm Ectoplasm", "Farm Cursed Ship mobs for Ectoplasm", false, function(s)
    _G.KuroMisc.AutoEctoplasm = s
    stopFlyIfOff(s)
end)

local miniEvSec = Components.CreateSection(miscRight, Theme, "Mini-Events & Haki")
Components.CreateToggle(miniEvSec, Theme, "Auto Factory", "Destroy Factory core in Sea 2", false, function(s)
    _G.KuroMisc.AutoFactory = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(miniEvSec, Theme, "Auto Pirate Raid", "Defend Castle on the Sea in Sea 3", false, function(s)
    _G.KuroMisc.AutoPirateRaid = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(miniEvSec, Theme, "Auto Elite Hunter", "Accept & hunt Elite Pirates automatically", false, function(s)
    _G.KuroMisc.AutoElite = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(miniEvSec, Theme, "Auto Observation (Ken) Farm", "Dodge attacks to level up Ken Haki", false, function(s)
    _G.KuroMisc.AutoKenFarm = s
    stopFlyIfOff(s)
end)

local questLeft, questRight = Components.CreateColumns(TabObjects["Quest"])

local seaQuestSec = Components.CreateSection(questLeft, Theme, "Sea & Story Progression")
Components.CreateToggle(seaQuestSec, Theme, "Auto Saber Quest", "Complete Jungle puzzle & defeat Saber Expert", false, function(s)
    _G.KuroQuests.AutoSaber = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(seaQuestSec, Theme, "Auto Pole V1", "Farm Thunder God for Pole V1", false, function(s)
    _G.KuroQuests.AutoPole = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(seaQuestSec, Theme, "Auto Bartilo Quest", "Complete Sea 2 Bartilo & Swan Pirates", false, function(s)
    _G.KuroQuests.AutoBartilo = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(seaQuestSec, Theme, "Auto Colosseum Puzzle", "Solve Sea 2 Colosseum code automatically", false, function(s)
    _G.KuroQuests.AutoColosseum = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(seaQuestSec, Theme, "Auto Second Sea", "Complete Ice Admiral quest at Lv. 700", false, function(s)
    _G.KuroQuests.AutoSecondSea = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(seaQuestSec, Theme, "Auto Third Sea", "Complete rip_indra quest at Lv. 1500", false, function(s)
    _G.KuroQuests.AutoThirdSea = s
    stopFlyIfOff(s)
end)

local gearQuestSec = Components.CreateSection(questRight, Theme, "Weapons & Fighting Styles")
Components.CreateToggle(gearQuestSec, Theme, "Auto Godhuman Materials", "Farm missing materials for Godhuman", false, function(s)
    _G.KuroQuests.AutoGodhuman = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(gearQuestSec, Theme, "Auto Yama", "Pull Yama after 30 Elite Hunter kills", false, function(s)
    _G.KuroQuests.AutoYama = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(gearQuestSec, Theme, "Auto Tushita", "Complete Holy Torch puzzle for Tushita", false, function(s)
    _G.KuroQuests.AutoTushita = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(gearQuestSec, Theme, "Auto Cursed Dual Katana", "Complete Yama & Tushita CDK trials", false, function(s)
    _G.KuroQuests.AutoCDK = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(gearQuestSec, Theme, "Auto Soul Guitar", "Complete Haunted Castle Soul Guitar puzzle", false, function(s)
    _G.KuroQuests.AutoSoulGuitar = s
    stopFlyIfOff(s)
end)

local itemsLeft, itemsRight = Components.CreateColumns(TabObjects["Items"])

local rareItemSec = Components.CreateSection(itemsLeft, Theme, "Dealers & Accessories")
Components.CreateToggle(rareItemSec, Theme, "Auto Legendary Sword Dealer", "Buy rare swords when dealer spawns", false, function(s)
    _G.KuroItems.AutoSwordDealer = s
end)
Components.CreateToggle(rareItemSec, Theme, "Auto Haki Color Dealer", "Buy Legendary Aura colors when available", false, function(s)
    _G.KuroItems.AutoHakiDealer = s
end)
Components.CreateToggle(rareItemSec, Theme, "Auto Dark Coat", "Farm Darkbeard for Dark Coat", false, function(s)
    _G.KuroItems.AutoDarkCoat = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(rareItemSec, Theme, "Auto Pale Scarf", "Farm Cake Prince for Pale Scarf", false, function(s)
    _G.KuroItems.AutoPaleScarf = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(rareItemSec, Theme, "Auto Valkyrie Helm", "Farm rip_indra for Valkyrie Helm", false, function(s)
    _G.KuroItems.AutoValkyrie = s
    stopFlyIfOff(s)
end)

local craftSec = Components.CreateSection(itemsRight, Theme, "Crafting & Upgrades")
Components.CreateToggle(craftSec, Theme, "Auto Craft Monster Magnet", "Craft Monster Magnet at Shark Hunter", false, function(s)
    _G.KuroItems.CraftMonsterMagnet = s
end)
Components.CreateToggle(craftSec, Theme, "Auto Craft Volcanic Magnet", "Craft Volcanic Magnet at Dragon Wizard", false, function(s)
    _G.KuroItems.CraftVolcanicMagnet = s
end)
Components.CreateToggle(craftSec, Theme, "Auto Upgrade Weapon", "Upgrade equipped weapon at Blacksmith", false, function(s)
    _G.KuroItems.AutoUpgrade = s
end)

local raidLeft, raidRight = Components.CreateColumns(TabObjects["Raid"])

local raidChips = { "Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough" }
local raidMainSec = Components.CreateSection(raidLeft, Theme, "Raid Automation")
Components.CreateDropdown(raidMainSec, Theme, "Select Raid Chip", "Choose raid microchip element", raidChips, "Flame", function(v)
    _G.KuroRaid.SelectedChip = v
end)
Components.CreateToggle(raidMainSec, Theme, "Auto Buy Chip", "Purchase selected microchip automatically", false, function(s)
    _G.KuroRaid.AutoBuyChip = s
end)
Components.CreateToggle(raidMainSec, Theme, "Auto Start Raid", "Enter lab & start raid automatically", false, function(s)
    _G.KuroAutoRaid = s
    _G.KuroRaid.AutoStart = s
    stopFlyIfOff(s)
end)

local raidCombatSec = Components.CreateSection(raidRight, Theme, "Raid Combat")
Components.CreateToggle(raidCombatSec, Theme, "Auto Next Island", "Fly to next raid island automatically", false, function(s)
    _G.KuroRaid.AutoNextIsland = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(raidCombatSec, Theme, "Raid Kill Aura", "Damage all enemies inside raid island", false, function(s)
    _G.KuroRaid.KillAura = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(raidCombatSec, Theme, "Auto Awaken Fruit", "Purchase awakening upgrade after raid", false, function(s)
    _G.KuroRaid.AutoAwaken = s
end)

local dungeonLeft, dungeonRight = Components.CreateColumns(TabObjects["Dungeon"])

local dungeonMainSec = Components.CreateSection(dungeonLeft, Theme, "Dungeon Controls")
Components.CreateDropdown(dungeonMainSec, Theme, "Dungeon Difficulty", "Select dungeon mode", { "Normal", "Hard", "Nightmare" }, "Normal", function(v)
    _G.KuroDungeon.Mode = v
end)
Components.CreateToggle(dungeonMainSec, Theme, "Auto Join Dungeon", "Queue & enter dungeon automatically", false, function(s)
    _G.KuroAutoDungeon = s
    _G.KuroDungeon.AutoJoin = s
    stopFlyIfOff(s)
end)

local dungeonClearSec = Components.CreateSection(dungeonRight, Theme, "Dungeon Combat")
Components.CreateToggle(dungeonClearSec, Theme, "Auto Clear Dungeon", "Fly above & defeat all dungeon waves", false, function(s)
    _G.KuroDungeon.AutoClear = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(dungeonClearSec, Theme, "Auto Collect Rewards", "Claim chests & drops upon completion", false, function(s)
    _G.KuroDungeon.AutoReward = s
end)

local seaLeft, seaRight = Components.CreateColumns(TabObjects["Sea Event"])

local boatSec = Components.CreateSection(seaLeft, Theme, "Boat & Navigation")
Components.CreateDropdown(boatSec, Theme, "Select Boat", "Boat model to spawn and drive", { "Guardian", "Pirate Grand Brigade", "Marine Grand Brigade", "Beast Hunter", "Miracle", "The Sentinel" }, "Guardian", function(v)
    _G.KuroSea.SelectedBoat = v
end)
Components.CreateToggle(boatSec, Theme, "Auto Sail Sea Danger", "Drive boat automatically into Danger Zone", false, function(s)
    _G.KuroSea.AutoSail = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(boatSec, Theme, "Auto Avoid Sea Rocks", "Steer boat around obstacles", true, function(s)
    _G.KuroSea.AvoidRocks = s
end)
Components.CreateSlider(boatSec, Theme, "Boat Speed", "Custom boat sailing speed", 150, 450, 10, 250, function(v)
    _G.KuroSea.BoatSpeed = v
end)

local seaMobSec = Components.CreateSection(seaRight, Theme, "Sea Events & Bosses")
Components.CreateToggle(seaMobSec, Theme, "Auto Terrorshark", "Hover & defeat spawned Terrorsharks", false, function(s)
    _G.KuroSea.AutoTerrorshark = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(seaMobSec, Theme, "Auto Sea Beast", "Hover & attack spawned Sea Beasts", false, function(s)
    _G.KuroSea.AutoSeaBeast = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(seaMobSec, Theme, "Auto Ghost / Pirate Ships", "Destroy enemy sea ships", false, function(s)
    _G.KuroSea.AutoShipRaid = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(seaMobSec, Theme, "Auto Shark & Piranha", "Clear Sea Sharks & Electric Piranhas", false, function(s)
    _G.KuroSea.AutoSharkHunter = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(seaMobSec, Theme, "Auto Haunted Shipwreck", "Loot chests at Haunted Shipwreck", false, function(s)
    _G.KuroSea.AutoShipwreck = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(seaMobSec, Theme, "Auto Treasure Island", "Collect chests on Treasure Island", false, function(s)
    _G.KuroSea.AutoTreasureIsland = s
    stopFlyIfOff(s)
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
    if _G.KuroScripts and _G.KuroScripts.StopTween then _G.KuroScripts.StopTween() end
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
    if _G.KuroScripts and _G.KuroScripts.GetBoatNames and boatDrop and boatDrop.Refresh then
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
    if _G.KuroScripts and _G.KuroScripts.TeleportToIslandEvent then _G.KuroScripts.TeleportToIslandEvent("Kitsune Island") end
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
    if _G.KuroScripts and _G.KuroScripts.TeleportToIslandEvent then _G.KuroScripts.TeleportToIslandEvent("Mirage Island") end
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

local raceLeft, raceRight = Components.CreateColumns(TabObjects["Race"])

local raceV23Sec = Components.CreateSection(raceLeft, Theme, "Race V2 & V3")
Components.CreateToggle(raceV23Sec, Theme, "Auto Race V2", "Collect 3 flowers & upgrade to V2", false, function(s)
    _G.KuroRace.AutoV2 = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(raceV23Sec, Theme, "Auto Race V3", "Complete Arowe's V3 race quest", false, function(s)
    _G.KuroRace.AutoV3 = s
    stopFlyIfOff(s)
end)

local raceV4Sec = Components.CreateSection(raceRight, Theme, "Race V4 & Temple of Time")
Components.CreateButton(raceV4Sec, Theme, "Teleport Temple of Time", "Tween to Great Tree Temple door", "Go", function()
    if _G.KuroScripts and _G.KuroScripts.TweenTo then
        _G.KuroScripts.TweenTo(CFrame.new(28286, 14896, 102), _G.KuroTweenSpeed)
    end
end)
Components.CreateToggle(raceV4Sec, Theme, "Auto Pull Lever", "Tween & pull Temple of Time lever", false, function(s)
    _G.KuroRace.AutoPullLever = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(raceV4Sec, Theme, "Auto Complete Trial", "Finish your active Race V4 trial", false, function(s)
    _G.KuroRace.AutoTrial = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(raceV4Sec, Theme, "Auto Train Awakening", "Activate V4 & farm awakening bar", false, function(s)
    _G.KuroRace.AutoTrainV4 = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(raceV4Sec, Theme, "Auto Buy Ancient Gear", "Upgrade V4 gear at Ancient One", false, function(s)
    _G.KuroRace.AutoBuyGear = s
end)

local fruitLeft, fruitRight = Components.CreateColumns(TabObjects["Fruit"])

local fruitAutoSec = Components.CreateSection(fruitLeft, Theme, "Fruit Automation")
Components.CreateToggle(fruitAutoSec, Theme, "Auto Random Fruit", "Roll Blox Fruit Gacha every 2 hours", false, function(s)
    _G.KuroFruit.AutoRandom = s
end)
Components.CreateToggle(fruitAutoSec, Theme, "Auto Store Fruit", "Store any fruit in Backpack to inventory", false, function(s)
    _G.KuroFruit.AutoStore = s
end)
Components.CreateToggle(fruitAutoSec, Theme, "Auto Collect Dropped Fruits", "Fly to spawned fruits in world", false, function(s)
    _G.KuroFruit.AutoCollect = s
    stopFlyIfOff(s)
end)
Components.CreateToggle(fruitAutoSec, Theme, "Auto Bring Fruit", "Pull spawned fruits to your character", false, function(s)
    _G.KuroFruit.AutoBring = s
end)

local sniperFruits = { "Kitsune-Kitsune", "Dragon-Dragon", "Yeti-Yeti", "Gas-Gas", "Leopard-Leopard", "Spirit-Spirit", "Control-Control", "Venom-Venom", "Shadow-Shadow", "Dough-Dough", "T-Rex-T-Rex", "Mammoth-Mammoth", "Buddha-Buddha", "Portal-Portal" }
local fruitSniperSec = Components.CreateSection(fruitRight, Theme, "Fruit Sniper")
Components.CreateDropdown(fruitSniperSec, Theme, "Target Fruit", "Select fruit to snipe from stock", sniperFruits, sniperFruits[1], function(v)
    _G.KuroFruit.SniperTarget = v
end)
Components.CreateToggle(fruitSniperSec, Theme, "Auto Buy Sniper Fruit", "Buy target fruit if in Dealer stock", false, function(s)
    _G.KuroFruit.AutoBuySniper = s
end)
Components.CreateToggle(fruitSniperSec, Theme, "Auto Hop For Fruit", "Hop servers until fruit spawns or stocks", false, function(s)
    _G.KuroFruit.HopFruit = s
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
    if _G.KuroScripts and _G.KuroScripts.TeleportToIsland then _G.KuroScripts.TeleportToIsland(selectedIsland) end
end)
Components.CreateButton(islandSec, Theme, "Stop Tween", "Cancel active movement", "Stop", function()
    if _G.KuroScripts and _G.KuroScripts.StopTween then _G.KuroScripts.StopTween() end
end)

local npcSec = Components.CreateSection(tpLeft, Theme, "NPC Navigation")
local targetNPC = ""
Components.CreateTextbox(npcSec, Theme, "NPC Name", "Type NPC name (e.g. Blox Fruit Dealer)", "Blox Fruit Dealer", "", function(txt)
    targetNPC = txt
end)
Components.CreateButton(npcSec, Theme, "Teleport to NPC", "Find & tween to NPC", "Go", function()
    if _G.KuroScripts and _G.KuroScripts.TeleportToNPC then _G.KuroScripts.TeleportToNPC(targetNPC) end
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
    if _G.KuroScripts and _G.KuroScripts.JoinByJobId then _G.KuroScripts.JoinByJobId(inputJobId) end
end)
Components.CreateButton(serverSec, Theme, "Rejoin Server", "Reconnect to current server", "Rejoin", function()
    if _G.KuroScripts and _G.KuroScripts.RejoinServer then _G.KuroScripts.RejoinServer() end
end)
Components.CreateButton(serverSec, Theme, "Server Hop", "Switch to another public server", "Hop", function()
    if _G.KuroScripts and _G.KuroScripts.ServerHop then _G.KuroScripts.ServerHop() end
end)

local shopLeft, shopRight = Components.CreateColumns(TabObjects["Shop"])

local function buildShopSection(parent, sectionTitle, items)
    local sec = Components.CreateSection(parent, Theme, sectionTitle)
    for _, item in ipairs(items) do
        Components.CreateButton(sec, Theme, item[1], item[2], item[3], function()
            invokeComm(unpack(item[4]))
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

local pvpLeft, pvpRight = Components.CreateColumns(TabObjects["Pvp"])

local function getPlayerList()
    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            table.insert(list, plr.Name)
        end
    end
    return #list > 0 and list or { "None" }
end

local pvpTargetSec = Components.CreateSection(pvpLeft, Theme, "Target Selection")
local initialPlayers = getPlayerList()
_G.KuroPvp.TargetPlayer = initialPlayers[1]

local playerDrop = Components.CreateDropdown(pvpTargetSec, Theme, "Select Player", "Choose target player in server", initialPlayers, initialPlayers[1], function(v)
    _G.KuroPvp.TargetPlayer = v
end)
Components.CreateButton(pvpTargetSec, Theme, "Refresh Player List", "Update online players dropdown", "Refresh", function()
    if playerDrop and playerDrop.Refresh then
        playerDrop:Refresh(getPlayerList())
    end
end)
Components.CreateToggle(pvpTargetSec, Theme, "Spectate Player", "Watch target player's camera", false, function(s)
    _G.KuroPvp.Spectate = s
    if not s and LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") then
        Workspace.CurrentCamera.CameraSubject = LP.Character:FindFirstChildOfClass("Humanoid")
    end
end)
Components.CreateToggle(pvpTargetSec, Theme, "Tween to Target", "Fly continuously above selected player", false, function(s)
    _G.KuroPvp.TweenTarget = s
    stopFlyIfOff(s)
end)

local pvpCombatSec = Components.CreateSection(pvpRight, Theme, "PvP & Bounty Assist")
Components.CreateToggle(pvpCombatSec, Theme, "Skill Aimbot", "Aim skills directly at target player", false, function(s)
    _G.KuroPvp.Aimbot = s
end)
Components.CreateToggle(pvpCombatSec, Theme, "Auto Bounty Hunt", "Hunt & hop servers for player bounty", false, function(s)
    _G.KuroPvp.AutoBounty = s
    stopFlyIfOff(s)
end)
Components.CreateSlider(pvpCombatSec, Theme, "Safe Escape HP %", "Fly sky-high when HP drops below %", 10, 80, 5, 35, function(v)
    _G.KuroPvp.EscapeHP = v
end)

local settingsLeft, settingsRight = Components.CreateColumns(TabObjects["Settings"])

local webhookSec = Components.CreateSection(settingsLeft, Theme, "Notifications")

local webhookPad = Instance.new("Frame")
webhookPad.Name = "WebhookHolder"
webhookPad.Size = UDim2.new(1, 0, 0, 0)
webhookPad.AutomaticSize = Enum.AutomaticSize.Y
webhookPad.BackgroundTransparency = 1
webhookPad.Parent = webhookSec

Components.CreateTextbox(webhookPad, Theme, "Discord Webhook URL", "Paste your Discord webhook URL", "https://discord.com/api/webhooks/...", "", function(text)
    text = tostring(text)
    if string.find(text, "discord.com/api/webhooks/", 1, true) then
        _G.KuroWebhook = text
    else
        _G.KuroWebhook = ""
    end
end)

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

local utilSec = Components.CreateSection(settingsLeft, Theme, "Utility & Performance")
_G.KuroAntiAFK = true
Components.CreateToggle(utilSec, Theme, "Anti-AFK", "Prevent 20-minute idle disconnect", true, function(s)
    _G.KuroAntiAFK = s
end)
Components.CreateButton(utilSec, Theme, "FPS Boost", "Lower textures & particles for smoother FPS", "Apply", function()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Material = Enum.Material.SmoothPlastic
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
            obj.Enabled = false
        end
    end
end)
Components.CreateButton(utilSec, Theme, "Remove Fog", "Clear atmospheric fog for full visibility", "Clear", function()
    Lighting.FogEnd = 100000
end)

LP.Idled:Connect(function()
    if _G.KuroAntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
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
    Components.CreateThemeCard(themeGrid, Theme, themeName, Theme.Current.name, function(selectedName)
        Theme.Apply(selectedName)
    end)
end

if Events and Events.Start then
    Events.Start(Webhook)
end

local okScript, errScript = pcall(function()
    return loadstring(game:HttpGet(ScriptsURL))()
end)

if not okScript then
    warn("[KuroHub] Script load warning:", errScript)
end
