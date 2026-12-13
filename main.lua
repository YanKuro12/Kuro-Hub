local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")

local LP = Players.LocalPlayer

local function createDynamicLoader()
    local gui = Instance.new("ScreenGui")
    gui.Name = "KuroDynamicLoader"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function()
        gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if not gui.Parent and LP then
        gui.Parent = LP:WaitForChild("PlayerGui")
    end

    local pill = Instance.new("Frame")
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, 8)
    pill.Size = UDim2.fromOffset(250, 38)
    pill.BackgroundColor3 = Color3.fromRGB(9, 10, 14)
    pill.BorderSizePixel = 0
    pill.ClipsDescendants = true
    pill.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 19)
    corner.Parent = pill

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(56, 189, 248)
    stroke.Thickness = 1.2
    stroke.Parent = pill

    local infoText = Instance.new("TextLabel")
    infoText.Size = UDim2.new(1, -64, 1, -4)
    infoText.Position = UDim2.fromOffset(14, 0)
    infoText.BackgroundTransparency = 1
    infoText.Text = "Menjalankan script..."
    infoText.TextColor3 = Color3.fromRGB(240, 242, 248)
    infoText.Font = Enum.Font.GothamSemibold
    infoText.TextSize = 11
    infoText.TextXAlignment = Enum.TextXAlignment.Left
    infoText.TextTruncate = Enum.TextTruncate.AtEnd
    infoText.Parent = pill

    local pctText = Instance.new("TextLabel")
    pctText.Size = UDim2.fromOffset(44, 34)
    pctText.Position = UDim2.new(1, -52, 0, 0)
    pctText.BackgroundTransparency = 1
    pctText.Text = "0%"
    pctText.TextColor3 = Color3.fromRGB(56, 189, 248)
    pctText.Font = Enum.Font.GothamBold
    pctText.TextSize = 11
    pctText.TextXAlignment = Enum.TextXAlignment.Right
    pctText.Parent = pill

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -32, 0, 3)
    barBg.Position = UDim2.new(0, 16, 1, -6)
    barBg.BackgroundColor3 = Color3.fromRGB(25, 28, 38)
    barBg.BorderSizePixel = 0
    barBg.Parent = pill

    local barBgCorner = Instance.new("UICorner")
    barBgCorner.CornerRadius = UDim.new(1, 0)
    barBgCorner.Parent = barBg

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.fromScale(0, 1)
    barFill.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg

    local barFillCorner = Instance.new("UICorner")
    barFillCorner.CornerRadius = UDim.new(1, 0)
    barFillCorner.Parent = barFill

    local function destroyLoader()
        if gui and gui.Parent then
            gui:Destroy()
        end
    end

    local function setProgress(pct, msg)
        local safePct = math.floor(math.clamp(tonumber(pct) or 0, 0, 100))
        pctText.Text = tostring(safePct) .. "%"
        if msg then
            infoText.Text = msg
        end
        TweenService:Create(barFill, TweenInfo.new(0.22, Enum.EasingStyle.Quint), {
            Size = UDim2.fromScale(safePct / 100, 1)
        }):Play()
    end

    local function failLoader(msg)
        local errColor = Color3.fromRGB(244, 63, 94)
        stroke.Color = errColor
        pctText.TextColor3 = errColor
        barFill.BackgroundColor3 = errColor
        infoText.Text = msg or "Gagal memuat script"
        task.delay(2.5, destroyLoader)
    end

    return setProgress, destroyLoader, failLoader
end

local setProgress, destroyLoader, failLoader = createDynamicLoader()


local function safeFetch(url, label)
    local okFetch, source = pcall(game.HttpGet, game, url)

    if not okFetch or type(source) ~= "string" or source == "" then
        failLoader("Gagal unduh: " .. label)
        warn("[KuroHub] HttpGet error (" .. label .. "): " .. tostring(source))
        return nil
    end

    local okCompile, chunk, compileErr = pcall(loadstring, source)

    if not okCompile then
        compileErr = chunk
        chunk = nil
    end

    if type(chunk) ~= "function" then
        failLoader("Syntax error: " .. label)
        warn("[KuroHub] Compile error (" .. label .. "): " .. tostring(compileErr))
        return nil
    end

    local okRun, result = pcall(chunk)

    if not okRun then
        failLoader("Runtime error: " .. label)
        warn("[KuroHub] Execution error (" .. label .. "): " .. tostring(result))
        return nil
    end

    if type(result) ~= "table" then
        failLoader("Invalid module: " .. label)
        warn("[KuroHub] Module tidak mengembalikan table (" .. label .. "): " .. typeof(result))
        return nil
    end

    return result
end

local function safeCall(fn, fallback, ...)
    if type(fn) ~= "function" then
        return fallback
    end
    local ok, res = pcall(fn, ...)
    if ok and res ~= nil then
        return res
    end
    return fallback
end

setProgress(15, "Mengunduh Library...")

local LibraryURL = "https://raw.githubusercontent.com/YanKuro12/Library/main/main.lua"
local ScriptsURL = "https://raw.githubusercontent.com/YanKuro12/Kuro-Hub/main/script.lua"

local KuroLib = safeFetch(LibraryURL, "Library")
if not KuroLib then
    return
end

setProgress(45, "Memuat data & konfigurasi...")

local Theme = KuroLib.Theme
local Components = KuroLib.Components
local Window = KuroLib.Window
local SaveSystem = KuroLib.SaveSystem
local Handler = KuroLib.Handler
local QuestData = KuroLib.Quest
local MaterialData = KuroLib.Material
local NpcData = KuroLib.Npc
local BossData = KuroLib.Boss
local RecipesData = KuroLib.Recipes
local StatusLib = KuroLib.Status
local Events = KuroLib.Events
local Webhook = KuroLib.Webhook

local SeaMap = {
    [2753915549] = 1,
    [4442272183] = 2,
    [7449423635] = 3,
    [85211729168715] = 3
}
local CurrentSea = SeaMap[game.PlaceId] or 1

local matList = safeCall(KuroLib.Material and KuroLib.Material.GetList, { "Leather" })
local npcList = safeCall(KuroLib.Npc and KuroLib.Npc.GetList, { "Blox Fruit Dealer" }, CurrentSea)
local craftList = safeCall(KuroLib.Recipes and KuroLib.Recipes.GetList, { "Monster Magnet" }, "Craft")
local upgradeList = safeCall(KuroLib.Recipes and KuroLib.Recipes.GetList, { "Cursed Dual Katana" }, "Upgrade")

local bossList = { "All" }
local fetchedBosses = safeCall(KuroLib.Boss and KuroLib.Boss.GetList, {}, CurrentSea)
for _, bName in ipairs(fetchedBosses) do
    table.insert(bossList, bName)
end

_G.KuroQuest = QuestData
_G.KuroMaterial = MaterialData
_G.KuroNpc = NpcData
_G.KuroBossData = BossData
_G.KuroRecipes = RecipesData
_G.KuroWebhook = ""
_G.KuroWebhookConfig = {
    RandomFruit = true,
    FruitStorage = true,
    KickDisconnect = true,
    EventSpawn = false,
    LevelUp = false
}

_G.KuroSettings = {
    Combat = {
        SelectWeapon = "Melee",
        UseFruitM1 = true,
        UseSkills = false,
        Hold = { Z = 0, X = 0, C = 0, V = 0 }
    },
    Position = {
        DistX = 0,
        DistY = 18,
        DistZ = 0
    },
    Buffs = {
        AutoBuso = true,
        AutoKen = false,
        AutoRaceV3 = false,
        AutoRaceV4 = false
    },
    Movement = {
        BringMob = true,
        TweenSpeed = 300
    }
}

_G.KuroFarm = {
    AutoLevel = false,
    AcceptQuest = false,
    AutoNearest = false,
    SelectedMaterial = matList[1],
    AutoMaterial = false,
    MasteryMode = "Level",
    AutoMastery = false,
    MasteryHealth = 25,
    StatTarget = "Melee",
    AutoStats = false,
    AutoChest = false,
    StopRareItem = true,
    AutoBones = false,
    AutoEctoplasm = false,
    AutoFishing = false,
    SelectedNormalBoss = "All",
    AutoNormalBoss = false,
    AutoAllNormalBoss = false,
    HopNoNormalBoss = false
}

_G.KuroBoss = {
    AutoAllAwakened = false,
    InstantKill = false,
    AutoTyrant = false,
    SummonTyrant = false,
    AutoIndra = false,
    SummonIndra = false,
    AutoDoughKing = false,
    AutoCakePrince = false,
    SummonCakeBoss = false,
    AutoDarkbeard = false,
    SummonDarkbeard = false
}

_G.KuroPriority = {
    Enabled = false,
    Safety = {
        PauseLowHP = false,
        SafeHP = 30
    },
    Tiers = {
        High = "None",
        Medium = "None",
        Low = "None"
    }
}

_G.KuroMisc = {
    AutoSurprise = false,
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
    AutoSanguine = false,
    AutoYama = false,
    AutoTushita = false,
    AutoCDK = false,
    AutoSoulGuitar = false,
    AutoRainbowHaki = false,
    AutoDojoBelt = false,
    AutoInstinctV2 = false,
    AutoTTK = false,
    AutoDarkBladeV3 = false,
    AutoSharkAnchor = false,
    AutoDragonWeapons = false
}

_G.KuroItems = {
    AutoSwordDealer = false,
    AutoHakiDealer = false,
    AutoDarkCoat = false,
    AutoPaleScarf = false,
    AutoValkyrie = false,
    SelectedCraft = craftList[1],
    AutoCraft = false,
    SelectedUpgrade = upgradeList[1],
    AutoUpgrade = false
}

_G.KuroRaid = {
    Chip = {
        Selected = "Flame",
        AutoBuy = false,
        AutoUnstoreFruit = false,
        AutoLawRaid = false
    },
    Flow = {
        AutoStart = false,
        AutoLoop = false,
        AutoNextIsland = false,
        AutoAwaken = false
    },
    Combat = {
        AutoClear = false,
        KillAura = false,
        BringMobs = true,
        SafeDodge = false,
        SafeHP = 30
    }
}

_G.KuroDungeon = {
    Mode = "Normal",
    PartyMode = "Private Team",
    SelectedMember = "",
    PartyMembers = {},
    AutoCreateParty = false,
    WaitFullParty = true,
    AutoJoin = false,
    AutoStart = false,
    AutoReplay = false,
    AutoClear = false,
    KillAura = false,
    PrioritizeBoss = true,
    BuffPriority = "Damage / Attack",
    AutoPickBuff = false,
    AutoRerollBuff = false,
    AutoReward = false,
    SafeDodge = false,
    SafeHP = 30
}

_G.KuroSea = {
    Automation = {
        AutoSeaEvent = false,
        DangerTarget = "Danger 1-3",
        AutoSeaDrops = true,
        AutoShipwreck = false,
        AutoTreasureIsland = false
    },
    Monsters = {
        Terrorshark = true,
        SeaBeast = true,
        ShipRaid = true,
        Shark = true
    },
    Boat = {
        Selected = "Beast Hunter",
        Speed = 250,
        AutoSit = true,
        AvoidRocks = true,
        AvoidHazards = true,
        AutoRepair = false,
        FreezeCombat = true,
        UseCannon = true
    },
    Party = {
        SelectedMember = nil,
        Members = {},
        WaitFullParty = true
    }
}

_G.KuroEvents = {
    Finder = {
        Selected = "Mirage Island",
        AutoTween = false
    },
    Leviathan = {
        Kill = false,
        SpreadDamage = true,
        DamagePerSegment = 25000,
        FindGate = false,
        OpenGate = false,
        TradeSpy = false
    },
    Heart = {
        Shoot = false,
        Deliver = false,
        Dest = "Tiki",
        SelectedBoat = "Beast Hunter",
        IgniteTorches = false
    },
    Kitsune = {
        CollectEmber = false,
        TradeEmber = false,
        Find = false,
        Statue = false
    },
    Mirage = {
        Find = false,
        Highest = false,
        CollectBlueGear = false
    },
    Prehistoric = {
        Find = false,
        Start = false,
        InstantKillGolem = false,
        AvoidCrater = true,
        CraftMagnet = false,
        CollectBones = false,
        CollectEgg = false,
        IgnoreBones = true,
        IgnoreEggs = true,
        ResetAfter = true
    }
}

_G.KuroRace = {
    Reroll = {
        Target = "Human",
        Auto = false
    },
    Progression = {
        AutoV2 = false,
        AutoV3 = false,
        AutoPullLever = false
    },
    Party = {
        SelectedMember = nil,
        Members = {},
        AutoSyncV3 = false
    },
    Awakening = {
        AutoTrial = false,
        AutoTrialKill = false,
        AutoTrain = false,
        AutoBuyGear = false,
        AutoActivateV3 = true,
        AutoActivateV4 = true
    }
}

_G.KuroFruit = {
    AutoRandom = false,
    AutoStore = false,
    AutoEat = false,
    AutoDrop = false,
    AutoCollect = false,
    AutoBring = false,
    FruitESP = false,
    HopSpawnedFruit = false,
    SniperTarget = "Kitsune-Kitsune",
    AutoBuySniper = false,
    CheckMirageStock = true,
    HopStock = false,
    AutoUnstoreRaid = false
}

_G.KuroPvp = {
    TargetPlayer = "",
    Spectate = false,
    TweenTarget = false,
    Aimbot = false,
    AutoBounty = false,
    EscapeHP = 35
}

SaveSystem.CaptureDefaults()
SaveSystem.Load(Theme)
SaveSystem.StartAutoSave(Theme)
Handler.Init(Theme, Components, SaveSystem)

local function hasActiveFlight()
    local f, b, m, q, i, r, d, s, e, rc, fr, pv =
        _G.KuroFarm, _G.KuroBoss, _G.KuroMisc, _G.KuroQuests, _G.KuroItems,
        _G.KuroRaid, _G.KuroDungeon, _G.KuroSea, _G.KuroEvents,
        _G.KuroRace, _G.KuroFruit, _G.KuroPvp

    return f.AutoLevel or f.AutoNearest or f.AutoMastery or f.AutoMaterial
        or f.AutoChest or f.AutoBones or f.AutoEctoplasm or f.AutoFishing
        or f.AutoNormalBoss or f.AutoAllNormalBoss
        or b.AutoAllAwakened or b.AutoTyrant or b.AutoIndra or b.AutoDoughKing or b.AutoCakePrince or b.AutoDarkbeard
        or m.AutoFactory or m.AutoPirateRaid or m.AutoElite or m.AutoKenFarm
        or q.AutoSaber or q.AutoPole or q.AutoBartilo or q.AutoColosseum or q.AutoSecondSea or q.AutoThirdSea
        or q.AutoGodhuman or q.AutoSanguine or q.AutoYama or q.AutoTushita or q.AutoCDK or q.AutoSoulGuitar or q.AutoRainbowHaki or q.AutoDojoBelt
        or q.AutoInstinctV2 or q.AutoTTK or q.AutoDarkBladeV3 or q.AutoSharkAnchor or q.AutoDragonWeapons
        or i.AutoDarkCoat or i.AutoPaleScarf or i.AutoValkyrie or i.AutoCraft or i.AutoUpgrade
        or r.AutoStart or r.AutoLawRaid or r.AutoNextIsland or r.AutoClear or r.KillAura
        or d.AutoJoin or d.AutoClear or d.KillAura
        or s.AutoSeaEvent or s.AutoShipwreck or s.AutoTreasureIsland
        or _G.KuroAutoIslandEvent or e.FindKitsune or e.CollectEmber or e.TradeEmber or e.KitsuneStatue
        or e.FindMirage or e.MirageHighest or e.CollectBlueGear or e.FindGate or e.KillLeviathan or e.ShootHeart or e.IgniteTorches
        or e.Prehistoric.Find or e.Prehistoric.Start or e.Prehistoric.CollectBones or e.Prehistoric.CollectEgg
        or rc.AutoV2 or rc.AutoV3 or rc.AutoPullLever or rc.AutoTrial or rc.AutoTrialKill or rc.AutoTrainV4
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

local function getServerPlayers()
    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            table.insert(list, plr.Name)
        end
    end
    return #list > 0 and list or { "None" }
end

setProgress(75, "Membangun antarmuka utama...")

local KuroWindow = Window.Create(Theme, Components)
if KuroWindow.BindHandler then
    KuroWindow:BindHandler(Handler)
end

if KuroWindow and KuroWindow.Main then
    local mainStroke = KuroWindow.Main:FindFirstChildOfClass("UIStroke")
    if mainStroke then
        Theme.AttachHoverGlow(KuroWindow.Main, mainStroke)
    end
    Theme.Shimmer(KuroWindow.Main, 1.2, 4)
end

local Tabs = {
    { Name = "Home", Icon = "rbxassetid://10723407389" },
    { Name = "Status", Icon = "rbxassetid://10723346959" },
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
    gridLayout.CellSize = UDim2.new(0.5, -4, 0, 64)
    gridLayout.CellPadding = UDim2.new(0, 7, 0, 7)
    gridLayout.FillDirectionMaxCells = 2
    gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
    gridLayout.Parent = grid

    return grid
end

local profileCard = Instance.new("Frame")
profileCard.Name = "ProfileCard"
profileCard.Size = UDim2.new(1, -5, 0, 66)
profileCard.BackgroundColor3 = Theme.Current.surface
profileCard.BorderSizePixel = 0
profileCard.LayoutOrder = 1
profileCard.Parent = TabObjects["Home"]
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
avatarImg.Size = UDim2.fromOffset(46, 46)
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
displayLabel.Size = UDim2.new(1, -175, 0, 20)
displayLabel.Position = UDim2.fromOffset(66, 12)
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
userLabel.Size = UDim2.new(1, -175, 0, 16)
userLabel.Position = UDim2.fromOffset(66, 34)
userLabel.BackgroundTransparency = 1
userLabel.Text = "@" .. LP.Name .. "  •  Sea " .. tostring(CurrentSea)
userLabel.TextColor3 = Theme.Current.textMuted
userLabel.Font = Enum.Font.Gotham
userLabel.TextSize = 11
userLabel.TextXAlignment = Enum.TextXAlignment.Left
userLabel.TextTruncate = Enum.TextTruncate.AtEnd
userLabel.Parent = profileCard
Theme.Register(userLabel, "TextColor3", "textMuted")

local seaBadge = Instance.new("TextLabel")
seaBadge.Size = UDim2.fromOffset(88, 24)
seaBadge.Position = UDim2.new(1, -98, 0.5, -12)
seaBadge.BackgroundColor3 = Theme.Current.surfaceAlt
seaBadge.Text = "KuroHub v2"
seaBadge.TextColor3 = Theme.Current.accent
seaBadge.Font = Enum.Font.GothamBold
seaBadge.TextSize = 11
seaBadge.Parent = profileCard
Theme.Register(seaBadge, "BackgroundColor3", "surfaceAlt")
Theme.Register(seaBadge, "TextColor3", "accent")

local badgeCorner = Instance.new("UICorner")
badgeCorner.CornerRadius = UDim.new(0, 7)
badgeCorner.Parent = seaBadge

local homeLeft, homeRight = Components.CreateColumns(TabObjects["Home"])
if homeLeft.Parent and homeLeft.Parent ~= TabObjects["Home"] then
    homeLeft.Parent.LayoutOrder = 2
else
    homeLeft.LayoutOrder = 2
    homeRight.LayoutOrder = 3
end

local accGrid = createGridSection(homeLeft, "Account & Race", 1)
local statLevel = Components.CreateStatCard(accGrid, Theme, "Level")
local statBeli = Components.CreateStatCard(accGrid, Theme, "Beli")
local statFragments = Components.CreateStatCard(accGrid, Theme, "Fragments")
local statRace = Components.CreateStatCard(accGrid, Theme, "Race")
local statRaceTier = Components.CreateStatCard(accGrid, Theme, "Race Tier")
local statBounty = Components.CreateStatCard(accGrid, Theme, "Bounty / Honor")

local quickSec = Handler.Section(homeLeft, "Quick Actions")
quickSec.Raw.LayoutOrder = 2
quickSec:Button("Rejoin Server", "Reconnect to current server", "Rejoin", function()
    if _G.KuroScripts and _G.KuroScripts.RejoinServer then
        _G.KuroScripts.RejoinServer()
    end
end)
quickSec:Button("Server Hop", "Switch to another public server", "Hop", function()
    if _G.KuroScripts and _G.KuroScripts.ServerHop then
        _G.KuroScripts.ServerHop()
    end
end)
quickSec:Button("FPS Boost", "Reduce textures & particles", "Boost", function()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Material = Enum.Material.SmoothPlastic
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
            obj.Enabled = false
        end
    end
end)

local activeSec = Components.CreateSection(homeRight, Theme, "Script Active")
local activeWrap = Instance.new("Frame")
activeWrap.Name = "ActiveWrap"
activeWrap.Size = UDim2.new(1, 0, 0, 0)
activeWrap.AutomaticSize = Enum.AutomaticSize.Y
activeWrap.BackgroundTransparency = 1
activeWrap.Parent = activeSec

local activePad = Instance.new("UIPadding")
activePad.PaddingTop = UDim.new(0, 6)
activePad.PaddingBottom = UDim.new(0, 6)
activePad.PaddingLeft = UDim.new(0, 8)
activePad.PaddingRight = UDim.new(0, 8)
activePad.Parent = activeWrap

local activeListLayout = Instance.new("UIListLayout")
activeListLayout.Padding = UDim.new(0, 6)
activeListLayout.SortOrder = Enum.SortOrder.LayoutOrder
activeListLayout.Parent = activeWrap

local function renderActiveScripts(list)
    for _, child in ipairs(activeWrap:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    if #list == 0 then
        local emptyRow = Instance.new("Frame")
        emptyRow.Size = UDim2.new(1, 0, 0, 32)
        emptyRow.BackgroundColor3 = Theme.Current.surfaceAlt
        emptyRow.BorderSizePixel = 0
        emptyRow.Parent = activeWrap
        Theme.Register(emptyRow, "BackgroundColor3", "surfaceAlt")

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 7)
        c.Parent = emptyRow

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.Text = "Tidak ada script aktif"
        lbl.TextColor3 = Theme.Current.textMuted
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 11
        lbl.Parent = emptyRow
        Theme.Register(lbl, "TextColor3", "textMuted")
        return
    end

    for idx, featureName in ipairs(list) do
        local row = Instance.new("Frame")
        row.Name = "ActiveItem_" .. tostring(idx)
        row.Size = UDim2.new(1, 0, 0, 30)
        row.BackgroundColor3 = Theme.Current.surfaceAlt
        row.BorderSizePixel = 0
        row.LayoutOrder = idx
        row.Parent = activeWrap
        Theme.Register(row, "BackgroundColor3", "surfaceAlt")

        local rowCorner = Instance.new("UICorner")
        rowCorner.CornerRadius = UDim.new(0, 7)
        rowCorner.Parent = row

        local dot = Instance.new("Frame")
        dot.Name = "Dot"
        dot.Size = UDim2.fromOffset(7, 7)
        dot.Position = UDim2.new(0, 10, 0.5, -3)
        dot.BackgroundColor3 = Theme.Current.accent
        dot.BorderSizePixel = 0
        dot.Parent = row
        Theme.Register(dot, "BackgroundColor3", "accent")

        local dotCorner = Instance.new("UICorner")
        dotCorner.CornerRadius = UDim.new(1, 0)
        dotCorner.Parent = dot

        local lbl = Instance.new("TextLabel")
        lbl.Name = "Label"
        lbl.Size = UDim2.new(1, -28, 1, 0)
        lbl.Position = UDim2.fromOffset(24, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = featureName
        lbl.TextColor3 = Theme.Current.text
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.Parent = row
        Theme.Register(lbl, "TextColor3", "text")
    end
end

Handler.OnActiveChanged(renderActiveScripts)
renderActiveScripts(Handler.ActiveList)

local localStatsGrid = createGridSection(TabObjects["Status"], "World & Server Status", 1)
local statusCards = {
    Level = statLevel,
    Beli = statBeli,
    Fragments = statFragments,
    Race = statRace,
    RaceTier = statRaceTier,
    Bounty = statBounty,
    Elite = Components.CreateStatCard(localStatsGrid, Theme, "Elite Progress"),
    Ken = Components.CreateStatCard(localStatsGrid, Theme, "Ken Level"),
    CakePrince = Components.CreateStatCard(localStatsGrid, Theme, "Cake Prince"),
    Mirage = Components.CreateStatCard(localStatsGrid, Theme, "Mystic Island"),
    Kitsune = Components.CreateStatCard(localStatsGrid, Theme, "Kitsune Island"),
    Prehistoric = Components.CreateStatCard(localStatsGrid, Theme, "Prehistoric Island"),
    FrozenDimension = Components.CreateStatCard(localStatsGrid, Theme, "Frozen Dimension"),
    FruitSpawned = Components.CreateStatCard(localStatsGrid, Theme, "Fruit Spawned"),
    Moon = Components.CreateStatCard(localStatsGrid, Theme, "Moon Status"),
    Spy = Components.CreateStatCard(localStatsGrid, Theme, "Spy Status"),
    Awakened = Components.CreateStatCard(localStatsGrid, Theme, "Awakened Bosses"),
    PullLever = Components.CreateStatCard(localStatsGrid, Theme, "Pull Lever"),
    Sea = Components.CreateStatCard(localStatsGrid, Theme, "Current Sea"),
    PlayerCount = Components.CreateStatCard(localStatsGrid, Theme, "Players"),
    ServerAge = Components.CreateStatCard(localStatsGrid, Theme, "Server Age")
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

local mainFarmSec = Handler.Section(farmLeft, "Main Level Farm")
mainFarmSec:Toggle("Auto Farm Level", "Farm mobs matching your current level", _G.KuroFarm, "AutoLevel", function(s)
    _G.KuroAutoFarm = s
    stopFlyIfOff(s)
end)
mainFarmSec:Toggle("Accept Quest at NPC", "Automatically claim quest before farming", _G.KuroFarm, "AcceptQuest", function(s)
    _G.KuroAcceptQuest = s
end, true)
mainFarmSec:Toggle("Auto Farm Nearest", "Attack closest enemies around you", _G.KuroFarm, "AutoNearest", stopFlyIfOff)

local matSec = Handler.Section(farmLeft, "Material & Resource Farm")
matSec:Dropdown("Select Material", "Choose material to farm", matList, _G.KuroFarm, "SelectedMaterial")
matSec:Toggle("Auto Farm Material", "Farm mobs dropping selected material", _G.KuroFarm, "AutoMaterial", stopFlyIfOff)
matSec:Toggle("Auto Farm Bones", "Farm Haunted Castle mobs for Bones", _G.KuroFarm, "AutoBones", stopFlyIfOff)
matSec:Toggle("Auto Farm Ectoplasm", "Farm Cursed Ship mobs for Ectoplasm", _G.KuroFarm, "AutoEctoplasm", stopFlyIfOff)

chestFishSec = Handler.Section(farmLeft, "Chest & Fishing")
chestFishSec:Toggle("Auto Chest Tween", "Fly across map collecting chests", _G.KuroFarm, "AutoChest", stopFlyIfOff)
chestFishSec:Toggle("Stop Chest on Rare Item", "Pause on God's Chalice or Fist of Darkness", _G.KuroFarm, "StopRareItem", nil, true)
chestFishSec:Toggle("Auto Fishing", "Cast rod and reel fish automatically", _G.KuroFarm, "AutoFishing", stopFlyIfOff)

masterySec = Handler.Section(farmRight, "Mastery Farm")
masterySec:Dropdown("Mastery Spot", "Select enemy group for mastery", { "Level", "Bones", "Cake" }, _G.KuroFarm, "MasteryMode", function(v)
    _G.KuroMasteryMode = v
end)
masterySec:Toggle("Auto Mastery", "Switch to selected weapon at low mob HP", _G.KuroFarm, "AutoMastery", function(s)
    _G.KuroAutoMastery = s
    stopFlyIfOff(s)
end)
masterySec:Slider("Skill Kill HP %", "Mob HP % threshold for mastery skill", _G.KuroFarm, "MasteryHealth", 5, 80, 5)

normalBossSec = Handler.Section(farmRight, "Normal Boss Farm")
local normalBossDrop = normalBossSec:Dropdown("Select Normal Boss", "Choose regular boss target", bossList, _G.KuroFarm, "SelectedNormalBoss")
normalBossSec:Button("Refresh Spawned Bosses", "Scan active bosses in current server", "Refresh", function()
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
    if normalBossDrop and normalBossDrop.Refresh then
        normalBossDrop:Refresh(#found > 1 and found or bossList)
    end
end)
normalBossSec:Toggle("Auto Farm Selected Boss", "Hover above & defeat chosen boss", _G.KuroFarm, "AutoNormalBoss", stopFlyIfOff)
normalBossSec:Toggle("Auto Farm All Normal Bosses", "Defeat every regular boss in server", _G.KuroFarm, "AutoAllNormalBoss", stopFlyIfOff)
normalBossSec:Toggle("Hop Server If No Boss", "Server hop when target boss is absent", _G.KuroFarm, "HopNoNormalBoss")

local fSetLeft, fSetRight = Components.CreateColumns(TabObjects["Farm Settings"])

combatSec = Handler.Section(fSetLeft, "Weapon & Attack")
combatSec:Dropdown("Select Weapon", "Auto equip & M1 attack with chosen weapon", { "Melee", "Sword", "Blox Fruit", "Gun" }, _G.KuroSettings.Combat, "SelectWeapon")
combatSec:Toggle("Use M1 Fruits", "Enable M1 basic attacks when Blox Fruit is selected", _G.KuroSettings.Combat, "UseFruitM1", nil, true)
combatSec:Toggle("Use Skills", "Cast Z/X/C/V skills during farm", _G.KuroSettings.Combat, "UseSkills", nil, true)

distSec = Handler.Section(fSetLeft, "Hover Position Offset")
distSec:Slider("Offset X (Left / Right)", "Horizontal side offset", _G.KuroSettings.Position, "DistX", -20, 20, 1)
distSec:Slider("Offset Y (Height)", "Hover height above NPC/Boss", _G.KuroSettings.Position, "DistY", 5, 35, 1, function(v)
    _G.KuroFarmHeight = v
end)
distSec:Slider("Offset Z (Front / Back)", "Forward/backward offset", _G.KuroSettings.Position, "DistZ", -20, 20, 1)

statSec = Handler.Section(fSetLeft, "Auto Stat Allocation")
statSec:Dropdown("Target Stat", "Stat category to upgrade", { "Melee", "Defense", "Sword", "Gun", "Blox Fruit" }, _G.KuroFarm, "StatTarget")
statSec:Toggle("Auto Allocate Stats", "Spend available stat points automatically", _G.KuroFarm, "AutoStats")

buffSec = Handler.Section(fSetRight, "Haki & Awakening Buffs")
buffSec:Toggle("Auto Buso Haki", "Keep Armament Haki active", _G.KuroSettings.Buffs, "AutoBuso", nil, true)
buffSec:Toggle("Auto Ken Haki", "Keep Observation Haki active", _G.KuroSettings.Buffs, "AutoKen", nil, true)
buffSec:Toggle("Auto Race V3", "Trigger Race V3 skill automatically", _G.KuroSettings.Buffs, "AutoRaceV3", nil, true)
buffSec:Toggle("Auto Race V4", "Trigger Awakening transformation", _G.KuroSettings.Buffs, "AutoRaceV4", nil, true)

moveSec = Handler.Section(fSetRight, "Movement & Mob Magnet")
moveSec:Toggle("Bring Mob", "Magnetize nearby mobs together", _G.KuroSettings.Movement, "BringMob", nil, true)
moveSec:Slider("Tween Speed", "Flight movement speed", _G.KuroSettings.Movement, "TweenSpeed", 150, 350, 5)

holdSec = Handler.Section(fSetRight, "Skill Hold Duration (Sec)")
for _, key in ipairs({ "Z", "X", "C", "V" }) do
    holdSec:Slider("Hold " .. key, "Hold time in seconds", _G.KuroSettings.Combat.Hold, key, 0, 3, 0.1)
end

local bossLeft, bossRight = Components.CreateColumns(TabObjects["Boss Farm"])

awkGlobalSec = Handler.Section(bossLeft, "Awakened Bosses Control")
awkGlobalSec:Toggle("Auto All Awakened Bosses", "Prioritize rip_indra, Dough King, Tyrant & Darkbeard", _G.KuroBoss, "AutoAllAwakened", function(s)
    _G.KuroAutoAwakened = s
    stopFlyIfOff(s)
end)
awkGlobalSec:Toggle("Instant Kill Low HP (Risk)", "Eliminate low-HP bosses immediately", _G.KuroBoss, "InstantKill", function(s)
    _G.KuroInstantKill = s
end)

_G.KuroBoss.PotWeapons = { "Melee", "Sword", "Blox Fruit", "Gun" }

tyrantSec = Handler.Section(bossLeft, "Tyrant of the Skies")
tyrantSec:Toggle("Auto Farm Tyrant", "Defeat Tyrant of the Skies in Tiki", _G.KuroBoss, "AutoTyrant", stopFlyIfOff)
tyrantSec:Toggle("Auto Summon Tyrant", "Break eagle statues & trigger Tyrant ritual", _G.KuroBoss, "SummonTyrant")
tyrantSec:Dropdown("Pot Breaker Weapons", "Rotate selected weapons & cast skills on pots", { "Melee", "Sword", "Blox Fruit", "Gun" }, _G.KuroBoss, "PotWeapons", nil, true)

reaperSec = Handler.Section(bossRight, "Soul Reaper (Sea 3)")
reaperSec:Toggle("Auto Farm Soul Reaper", "Defeat Soul Reaper at Haunted Castle", _G.KuroBoss, "AutoSoulReaper", stopFlyIfOff)
reaperSec:Toggle("Auto Summon Soul Reaper", "Roll Death King for Hallow Essence & summon", _G.KuroBoss, "SummonSoulReaper")

indraSec = Handler.Section(bossLeft, "rip_indra True Form")
indraSec:Toggle("Auto Farm rip_indra", "Defeat rip_indra True Form at Castle", _G.KuroBoss, "AutoIndra", stopFlyIfOff)
indraSec:Toggle("Auto Summon rip_indra", "Activate Haki buttons & place God's Chalice", _G.KuroBoss, "SummonIndra")

doughSec = Handler.Section(bossRight, "Dough King & Cake Prince")
doughSec:Toggle("Auto Farm Dough King", "Defeat awakened Dough King in Mirror Dimension", _G.KuroBoss, "AutoDoughKing", stopFlyIfOff)
doughSec:Toggle("Auto Farm Cake Prince", "Defeat Cake Prince in Dimensional Rift", _G.KuroBoss, "AutoCakePrince", stopFlyIfOff)
doughSec:Toggle("Auto Summon Cake Boss", "Farm 500 mobs & open Cake portal automatically", _G.KuroBoss, "SummonCakeBoss")

local darkbeardSec = Handler.Section(bossRight, "Darkbeard (Sea 2)")
darkbeardSec:Toggle("Auto Farm Darkbeard", "Defeat Darkbeard at Dark Arena", _G.KuroBoss, "AutoDarkbeard", stopFlyIfOff)
darkbeardSec:Toggle("Auto Summon Darkbeard", "Insert Fist of Darkness at Dark Arena", _G.KuroBoss, "SummonDarkbeard")

local AllEvents = {
    "None",
    "Raid", "Tyrant", "Cake Prince", "Dough King", "Rip Indra", "Elite Hunter",
    "Factory", "Pirate Raid", "Mirage Island", "Kitsune Island", "Prehistoric Island",
    "Sea Beast", "Terror Shark", "Leviathan", "Ghost Ship"
}

local prioLeft, prioRight = Components.CreateColumns(TabObjects["Prioritas Farm"])

prioToggleSec = Handler.Section(prioLeft, "Priority Control")
prioToggleSec:Toggle("Enable Priority", "Pause regular farm when event triggers", _G.KuroPriority, "Enabled")
prioToggleSec:Toggle("Pause Farm on Low HP", "Fly high & regenerate when HP drops", _G.KuroPriority.Safety, "PauseLowHP")
prioToggleSec:Slider("Safe HP Threshold %", "Minimum HP % before retreating", _G.KuroPriority.Safety, "SafeHP", 10, 80, 5)

dropdownRefs = {}

local function preventDuplicate(selectedSlot, value)
    if value == "None" then return end
    for slot, current in pairs(_G.KuroPriority.Tiers) do
        if slot ~= selectedSlot and current == value then
            _G.KuroPriority.Tiers[slot] = "None"
            if dropdownRefs[slot] and dropdownRefs[slot].Set then
                dropdownRefs[slot]:Set("None")
            end
        end
    end
end

prioTargetSec = Handler.Section(prioRight, "Priority Tiers")

dropdownRefs.High = prioTargetSec:Dropdown("High Priority", "Slot 1 (Tertinggi)", AllEvents, _G.KuroPriority.Tiers, "High", function(v)
    preventDuplicate("High", v)
end)

dropdownRefs.Medium = prioTargetSec:Dropdown("Medium Priority", "Slot 2 (Sedang)", AllEvents, _G.KuroPriority.Tiers, "Medium", function(v)
    preventDuplicate("Medium", v)
end)

dropdownRefs.Low = prioTargetSec:Dropdown("Low Priority", "Slot 3 (Rendah)", AllEvents, _G.KuroPriority.Tiers, "Low", function(v)
    preventDuplicate("Low", v)
end)

local miscLeft, miscRight = Components.CreateColumns(TabObjects["Misc Farm"])

resSec = Handler.Section(miscLeft, "Death King & Utilities")
resSec:Toggle("Auto Random Surprise", "Roll Death King surprise with Bones", _G.KuroMisc, "AutoSurprise")
resSec:Toggle("Auto Observation (Ken) Farm", "Dodge attacks to level up Ken Haki", _G.KuroMisc, "AutoKenFarm", stopFlyIfOff)

miniEvSec = Handler.Section(miscRight, "World Mini-Events")
miniEvSec:Toggle("Auto Factory", "Destroy Factory core in Sea 2", _G.KuroMisc, "AutoFactory", stopFlyIfOff)
miniEvSec:Toggle("Auto Pirate Raid", "Defend Castle on the Sea in Sea 3", _G.KuroMisc, "AutoPirateRaid", stopFlyIfOff)
miniEvSec:Toggle("Auto Elite Hunter", "Accept & hunt Elite Pirates automatically", _G.KuroMisc, "AutoElite", stopFlyIfOff)

local questLeft, questRight = Components.CreateColumns(TabObjects["Quest"])

seaQuestSec = Handler.Section(questLeft, "Sea & Story Progression")
seaQuestSec:Toggle("Auto Saber Quest", "Complete Jungle puzzle & defeat Saber Expert", _G.KuroQuests, "AutoSaber", stopFlyIfOff)
seaQuestSec:Toggle("Auto Pole V1", "Farm Thunder God for Pole V1", _G.KuroQuests, "AutoPole", stopFlyIfOff)
seaQuestSec:Toggle("Auto Bartilo Quest", "Complete Sea 2 Bartilo & Swan Pirates", _G.KuroQuests, "AutoBartilo", stopFlyIfOff)
seaQuestSec:Toggle("Auto Colosseum Puzzle", "Solve Sea 2 Colosseum code automatically", _G.KuroQuests, "AutoColosseum", stopFlyIfOff)
seaQuestSec:Toggle("Auto Second Sea", "Complete Ice Admiral quest at Lv. 700", _G.KuroQuests, "AutoSecondSea", stopFlyIfOff)
seaQuestSec:Toggle("Auto Third Sea", "Complete rip_indra quest at Lv. 1500", _G.KuroQuests, "AutoThirdSea", stopFlyIfOff)

secretQuestSec = Handler.Section(questLeft, "Secret Quest (Kaitun)")
secretQuestSec:Toggle("Auto Instinct V2", "Deliver fruits to Hungry Man & unlock Ken V2", _G.KuroQuests, "AutoInstinctV2", stopFlyIfOff)
secretQuestSec:Toggle("Auto True Triple Katana", "Buy 3 legendary swords, 300 mastery & merge TTK", _G.KuroQuests, "AutoTTK", stopFlyIfOff)
secretQuestSec:Toggle("Auto Dark Blade V3", "Complete Fist of Darkness Slayer skin quest", _G.KuroQuests, "AutoDarkBladeV3", stopFlyIfOff)
secretQuestSec:Toggle("Auto Shark Anchor", "Craft Monster Magnet & defeat Anchored Terrorshark", _G.KuroQuests, "AutoSharkAnchor", stopFlyIfOff)
secretQuestSec:Toggle("Auto Dragonheart & Dragonstorm", "Farm Dojo Belt, Eggs & Embers to craft both", _G.KuroQuests, "AutoDragonWeapons", stopFlyIfOff)

gearQuestSec = Handler.Section(questRight, "Weapons & Fighting Styles")
gearQuestSec:Toggle("Auto Godhuman Materials", "Farm missing materials & unlock Godhuman", _G.KuroQuests, "AutoGodhuman", stopFlyIfOff)
gearQuestSec:Toggle("Auto Sanguine Art", "Gather Leviathan Heart & Dark Fragments", _G.KuroQuests, "AutoSanguine", stopFlyIfOff)
gearQuestSec:Toggle("Auto Yama", "Pull Yama after 30 Elite Hunter kills", _G.KuroQuests, "AutoYama", stopFlyIfOff)
gearQuestSec:Toggle("Auto Tushita", "Complete Holy Torch puzzle for Tushita", _G.KuroQuests, "AutoTushita", stopFlyIfOff)
gearQuestSec:Toggle("Auto Cursed Dual Katana", "Complete Yama & Tushita CDK trials", _G.KuroQuests, "AutoCDK", stopFlyIfOff)
gearQuestSec:Toggle("Auto Soul Guitar", "Complete Haunted Castle Soul Guitar puzzle", _G.KuroQuests, "AutoSoulGuitar", stopFlyIfOff)
gearQuestSec:Toggle("Auto Rainbow Haki", "Defeat Stone, Island Empress, Kilo, Elephant & Pirate", _G.KuroQuests, "AutoRainbowHaki", stopFlyIfOff)
gearQuestSec:Toggle("Auto Dojo Belt", "Complete Dragon Dojo belt quests in Hydra", _G.KuroQuests, "AutoDojoBelt", stopFlyIfOff)

local itemsLeft, itemsRight = Components.CreateColumns(TabObjects["Items"])

rareItemSec = Handler.Section(itemsLeft, "Dealers & Boss Drops")
rareItemSec:Toggle("Auto Legendary Sword Dealer", "Buy rare swords when dealer spawns", _G.KuroItems, "AutoSwordDealer")
rareItemSec:Toggle("Auto Haki Color Dealer", "Buy Legendary Aura colors when available", _G.KuroItems, "AutoHakiDealer")
rareItemSec:Toggle("Auto Dark Coat", "Farm Darkbeard for Dark Coat", _G.KuroItems, "AutoDarkCoat", stopFlyIfOff)
rareItemSec:Toggle("Auto Pale Scarf", "Farm Cake Prince for Pale Scarf", _G.KuroItems, "AutoPaleScarf", stopFlyIfOff)
rareItemSec:Toggle("Auto Valkyrie Helm", "Farm rip_indra for Valkyrie Helm", _G.KuroItems, "AutoValkyrie", stopFlyIfOff)

craftSec = Handler.Section(itemsRight, "Kaitun Crafting & Blacksmith")
craftSec:Dropdown("Select Craft Recipe", "Choose item from Recipes.lua", craftList, _G.KuroItems, "SelectedCraft")
craftSec:Toggle("Auto Kaitun Craft Selected", "Farm missing materials & craft item automatically", _G.KuroItems, "AutoCraft", stopFlyIfOff)
craftSec:Button("Craft Selected Now", "Craft selected item if materials are ready", "Craft", function()
    if _G.KuroScripts and _G.KuroScripts.CraftRecipe then
        _G.KuroScripts.CraftRecipe(_G.KuroItems.SelectedCraft)
    end
end)
craftSec:Dropdown("Select Upgrade Weapon", "Choose sword/gun from Recipes.lua", upgradeList, _G.KuroItems, "SelectedUpgrade")
craftSec:Toggle("Auto Kaitun Upgrade Weapon", "Farm missing materials & upgrade at Blacksmith", _G.KuroItems, "AutoUpgrade", stopFlyIfOff)
craftSec:Button("Upgrade Selected Now", "Upgrade selected weapon at Blacksmith", "Upgrade", function()
    if _G.KuroScripts and _G.KuroScripts.UpgradeRecipe then
        _G.KuroScripts.UpgradeRecipe(_G.KuroItems.SelectedUpgrade)
    end
end)

local raidLeft, raidRight = Components.CreateColumns(TabObjects["Raid"])

raidChips = {
    "Flame", "Ice", "Quake", "Light", "Dark", "Spider",
    "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough"
}

raidMainSec = Handler.Section(raidLeft, "Raid Setup & Chip")
raidMainSec:Dropdown("Select Raid Chip", "Choose raid microchip element.", raidChips, _G.KuroRaid.Chip, "Selected")
raidMainSec:Button("Buy Microchip Now", "Purchase selected raid microchip immediately.", "Buy", function()
    invokeComm("RaidsNpc", "Select", _G.KuroRaid.Chip.Selected)
end)
raidMainSec:Toggle("Auto Buy Chip", "Automatically purchase selected microchip.", _G.KuroRaid.Chip, "AutoBuy")
raidMainSec:Toggle("Use Cheap Fruits for Chip", "Unstore < $1M fruits to exchange for microchips.", _G.KuroRaid.Chip, "AutoUnstoreFruit", nil, true)
raidMainSec:Button("Teleport to Raid Lab", "Tween directly to the Raid laboratory entrance.", "Go", function()
    if _G.KuroScripts and _G.KuroScripts.TeleportToRaidLab then
        _G.KuroScripts.TeleportToRaidLab()
    end
end)
raidMainSec:Toggle("Auto Start Raid", "Enter capsule & start raid automatically.", _G.KuroRaid.Flow, "AutoStart", stopFlyIfOff)
raidMainSec:Toggle("Auto Loop Raid", "Continuously buy chip and repeat raids.", _G.KuroRaid.Flow, "AutoLoop")

lawRaidSec = Handler.Section(raidLeft, "Special Raids")
lawRaidSec:Button("Buy Law Microchip (1,000 F)", "Purchase Order microchip for 1,000 Fragments.", "Buy", function()
    invokeComm("BlackbeardReward", "Microchip", "2")
end)
lawRaidSec:Toggle("Auto Law Raid", "Buy microchip, start & defeat Order in Sea 2.", _G.KuroRaid.Chip, "AutoLawRaid", stopFlyIfOff)

raidCombatSec = Handler.Section(raidRight, "Raid Combat & Progression")
raidCombatSec:Toggle("Auto Next Island", "Fly automatically across Raid Islands 1 to 5.", _G.KuroRaid.Flow, "AutoNextIsland", stopFlyIfOff)
raidCombatSec:Toggle("Auto Clear Raid Mobs", "Hover above & attack enemies in active island.", _G.KuroRaid.Combat, "AutoClear", stopFlyIfOff)
raidCombatSec:Toggle("Raid Kill Aura", "Damage all enemies inside current raid island.", _G.KuroRaid.Combat, "KillAura", stopFlyIfOff)
raidCombatSec:Toggle("Bring Raid Mobs", "Magnetize raid enemies together for faster clear.", _G.KuroRaid.Combat, "BringMobs", nil, true)

raidAwakenSec = Handler.Section(raidRight, "Awakening & Safety")
raidAwakenSec:Toggle("Auto Awaken Fruit", "Purchase awakening move after defeating raid boss.", _G.KuroRaid.Flow, "AutoAwaken")
raidAwakenSec:Toggle("Auto Dodge Low HP", "Fly high above island when HP drops low.", _G.KuroRaid.Combat, "SafeDodge", nil, true)
raidAwakenSec:Slider("Safe HP Threshold %", "Minimum HP % before retreating.", _G.KuroRaid.Combat, "SafeHP", 10, 80, 5)

local dungeonLeft, dungeonRight = Components.CreateColumns(TabObjects["Dungeon"])

initialDungeonPlayers = getServerPlayers()
_G.KuroDungeon.SelectedMember = initialDungeonPlayers[1]

partySec = Handler.Section(dungeonLeft, "Private Party & Team")
partySec:Dropdown("Party Mode", "Choose private team, solo, or public queue.", { "Private Team", "Solo Only", "Public" }, _G.KuroDungeon, "PartyMode")
local partyDrop = partySec:Dropdown("Select Teammate", "Pick player from current server for your party.", initialDungeonPlayers, _G.KuroDungeon, "SelectedMember", nil, true)
partySec:Button("Refresh Players", "Update online player list for party.", "Refresh", function()
    if partyDrop and partyDrop.Refresh then
        partyDrop:Refresh(getServerPlayers())
    end
end)
partySec:Button("Add / Remove Member", "Toggle selected player in your private team list.", "Toggle", function()
    local target = _G.KuroDungeon.SelectedMember
    if not target or target == "" or target == "None" then
        return
    end
    local idx = table.find(_G.KuroDungeon.PartyMembers, target)
    if idx then
        table.remove(_G.KuroDungeon.PartyMembers, idx)
    else
        table.insert(_G.KuroDungeon.PartyMembers, target)
    end
end)
partySec:Button("Clear Team List", "Remove all players from your private team list.", "Clear", function()
    table.clear(_G.KuroDungeon.PartyMembers)
end)
partySec:Toggle("Auto Create & Invite Team", "Create private lobby and invite listed teammates.", _G.KuroDungeon, "AutoCreateParty")
partySec:Toggle("Wait Until Team Joins", "Hold dungeon start until all teammates enter lobby.", _G.KuroDungeon, "WaitFullParty", nil, true)

dungeonMainSec = Handler.Section(dungeonLeft, "Dungeon Controls")
dungeonMainSec:Button("Teleport to Dungeon Lobby", "Tween directly to the Dungeon entrance.", "Go", function()
    if _G.KuroScripts and _G.KuroScripts.TeleportToDungeon then
        _G.KuroScripts.TeleportToDungeon()
    end
end)
dungeonMainSec:Dropdown("Dungeon Difficulty", "Select target dungeon difficulty mode.", { "Normal", "Hard", "Nightmare" }, _G.KuroDungeon, "Mode")
dungeonMainSec:Toggle("Auto Join Dungeon", "Create or join private dungeon lobby automatically.", _G.KuroDungeon, "AutoJoin", function(s)
    _G.KuroAutoDungeon = s
    stopFlyIfOff(s)
end)
dungeonMainSec:Toggle("Auto Start / Ready", "Confirm ready check inside dungeon lobby.", _G.KuroDungeon, "AutoStart")
dungeonMainSec:Toggle("Auto Replay Dungeon", "Automatically start next run after completion.", _G.KuroDungeon, "AutoReplay")

buffPickSec = Handler.Section(dungeonRight, "Auto Buff Selector")
buffPickSec:Dropdown("Buff Priority", "Preferred upgrade card category after each stage.", {
    "Damage / Attack",
    "Blox Fruit",
    "Sword / Melee",
    "Defense / HP",
    "Cooldown Reduction",
    "Crit / Speed"
}, _G.KuroDungeon, "BuffPriority")
buffPickSec:Toggle("Auto Pick Buff", "Automatically choose matching buff card each stage.", _G.KuroDungeon, "AutoPickBuff")
buffPickSec:Toggle("Reroll If Buff Not Found", "Reroll stage cards when preferred buff is missing.", _G.KuroDungeon, "AutoRerollBuff", nil, true)

dungeonCombatSec = Handler.Section(dungeonRight, "Dungeon Combat")
dungeonCombatSec:Toggle("Auto Clear Dungeon", "Fly above & defeat all dungeon waves.", _G.KuroDungeon, "AutoClear", stopFlyIfOff)
dungeonCombatSec:Toggle("Dungeon Kill Aura", "Damage all enemies within dungeon arena.", _G.KuroDungeon, "KillAura", stopFlyIfOff)
dungeonCombatSec:Toggle("Prioritize Dungeon Boss", "Target boss enemies first when spawned.", _G.KuroDungeon, "PrioritizeBoss", nil, true)

dungeonRewardSec = Handler.Section(dungeonRight, "Rewards & Safety")
dungeonRewardSec:Toggle("Auto Collect Rewards", "Claim chests & drops upon completion.", _G.KuroDungeon, "AutoReward")
dungeonRewardSec:Toggle("Auto Dodge Low HP", "Fly high & recover when HP drops low.", _G.KuroDungeon, "SafeDodge", nil, true)
dungeonRewardSec:Slider("Safe HP Threshold %", "Minimum HP % before retreating.", _G.KuroDungeon, "SafeHP", 10, 80, 5)

local seaLeft, seaRight = Components.CreateColumns(TabObjects["Sea Event"])

local boatList = {
    "Beast Hunter",
    "Guardian",
    "Pirate Grand Brigade",
    "Marine Grand Brigade",
    "Miracle",
    "The Sentinel",
    "Lantern",
    "Swan Boat"
}

local seaControlSec = Handler.Section(seaLeft, "Sea Event Automation")
seaControlSec:Toggle("Auto Sea Event", "Sail & hunt all selected sea monsters automatically", _G.KuroSea.Automation, "AutoSeaEvent", stopFlyIfOff)
seaControlSec:Dropdown("Target Sea Danger", "Preferred sea danger zone depth", {
    "Danger 1-3",
    "Danger 4-5",
    "Danger 6 (Extreme)",
    "Infinite Sail"
}, _G.KuroSea.Automation, "DangerTarget")
seaControlSec:Toggle("Auto Collect Sea Drops", "Gather floating drops & chests after sea fights", _G.KuroSea.Automation, "AutoSeaDrops", stopFlyIfOff, true)
seaControlSec:Toggle("Auto Haunted Shipwreck", "Loot chests at Haunted Shipwreck", _G.KuroSea.Automation, "AutoShipwreck", stopFlyIfOff)
seaControlSec:Toggle("Auto Treasure Island", "Collect chests on Treasure Island", _G.KuroSea.Automation, "AutoTreasureIsland", stopFlyIfOff)

local seaMobSec = Handler.Section(seaLeft, "Select Sea Monsters (Multi)")
seaMobSec:Toggle("Terrorshark", "Target spawned Terrorsharks", _G.KuroSea.Monsters, "Terrorshark", nil, true)
seaMobSec:Toggle("Sea Beast", "Target spawned Sea Beasts", _G.KuroSea.Monsters, "SeaBeast", nil, true)
seaMobSec:Toggle("Pirate / Ghost Ship", "Target enemy sea ship raids", _G.KuroSea.Monsters, "ShipRaid", nil, true)
seaMobSec:Toggle("Shark & Piranha", "Target Sea Sharks & Electric Piranhas", _G.KuroSea.Monsters, "Shark", nil, true)
seaMobSec:Toggle("Leviathan", "Target Leviathan segments", _G.KuroSea.Monsters, "Leviathan", nil, true)

local seaSetSec = Handler.Section(seaRight, "Sea Settings & Boat")
seaSetSec:Dropdown("Select Boat", "Boat model to spawn and drive", boatList, _G.KuroSea.Boat, "Selected")
seaSetSec:Button("Buy & Spawn Boat", "Purchase and spawn selected boat remotely", "Spawn", function()
    invokeComm("BuyBoat", _G.KuroSea.Boat.Selected)
end)
seaSetSec:Button("Teleport to My Boat", "Tween directly to your active boat seat", "Go", function()
    if _G.KuroScripts and _G.KuroScripts.TeleportToBoat then
        _G.KuroScripts.TeleportToBoat()
    end
end)
seaSetSec:Slider("Boat Speed", "Custom boat sailing speed", _G.KuroSea.Boat, "Speed", 150, 450, 10)
seaSetSec:Toggle("Auto Sit in Driver Seat", "Sit back on boat after clearing sea events", _G.KuroSea.Boat, "AutoSit", nil, true)
seaSetSec:Toggle("Avoid Sea Rocks", "Steer boat around rocks and sea obstacles", _G.KuroSea.Boat, "AvoidRocks", nil, true)
seaSetSec:Toggle("Avoid Rough Sea & Lightning", "Dodge storm zones and lightning strikes", _G.KuroSea.Boat, "AvoidHazards", nil, true)
seaSetSec:Toggle("Auto Repair Boat", "Use Wood Planks when boat HP drops", _G.KuroSea.Boat, "AutoRepair")
seaSetSec:Toggle("Freeze Boat in Combat", "Anchor boat in place while fighting sea events", _G.KuroSea.Boat, "FreezeCombat", nil, true)
seaSetSec:Toggle("Use Boat Cannons", "Fire boat cannons when targeting enemy ships", _G.KuroSea.Boat, "UseCannon", nil, true)

local initialSeaPlayers = getServerPlayers()
_G.KuroSea.Party.SelectedMember = initialSeaPlayers[1]

local seaPartySec = Handler.Section(seaRight, "Sea Event Party")
local seaPartyDrop = seaPartySec:Dropdown("Select Crew Member", "Pick player to join your boat", initialSeaPlayers, _G.KuroSea.Party, "SelectedMember", nil, true)
seaPartySec:Button("Refresh Crew List", "Update online player list", "Refresh", function()
    if seaPartyDrop and seaPartyDrop.Refresh then
        seaPartyDrop:Refresh(getServerPlayers())
    end
end)
seaPartySec:Button("Add / Remove Crew", "Toggle player in your Sea Party list", "Toggle", function()
    local target = _G.KuroSea.Party.SelectedMember
    if not target or target == "" or target == "None" then
        return
    end
    local idx = table.find(_G.KuroSea.Party.Members, target)
    if idx then
        table.remove(_G.KuroSea.Party.Members, idx)
    else
        table.insert(_G.KuroSea.Party.Members, target)
    end
end)
seaPartySec:Button("Clear Crew List", "Remove all players from Sea Party", "Clear", function()
    table.clear(_G.KuroSea.Party.Members)
end)
seaPartySec:Toggle("Wait Party on Boat", "Hold sailing until all crew sit on your boat", _G.KuroSea.Party, "WaitFullParty", nil, true)

local ieLeft, ieRight = Components.CreateColumns(TabObjects["Island Event"])

local eventList = { "Mirage Island", "Kitsune Island", "Prehistoric Island", "Frozen Dimension" }
local ieAutoSec = Handler.Section(ieLeft, "Auto Event Finder")
ieAutoSec:Dropdown("Target Event", "Select sea event island", eventList, _G.KuroEvents.Finder, "Selected")
ieAutoSec:Toggle("Auto Tween to Event", "Fly automatically when island spawns", _G.KuroEvents.Finder, "AutoTween", stopFlyIfOff)
ieAutoSec:Button("Stop Tween", "Cancel active movement", "Stop", function()
    if _G.KuroScripts and _G.KuroScripts.StopTween then
        _G.KuroScripts.StopTween()
    end
end)

local leviSec = Handler.Section(ieLeft, "Leviathan")
leviSec:Toggle("Auto Kill Leviathan", "Hover above & attack Leviathan", _G.KuroEvents.Leviathan, "Kill", stopFlyIfOff)
leviSec:Toggle("Spread Damage Across Segments", "Rotate segments after threshold", _G.KuroEvents.Leviathan, "SpreadDamage", nil, true)
leviSec:Slider("Damage Per Segment", "Damage limit before switching segment", _G.KuroEvents.Leviathan, "DamagePerSegment", 5000, 100000, 2500)
leviSec:Toggle("Auto Find Leviathan Gate", "Tween to Frozen Dimension gate", _G.KuroEvents.Leviathan, "FindGate", stopFlyIfOff)
leviSec:Toggle("Auto Open Gate", "Trigger gate interaction", _G.KuroEvents.Leviathan, "OpenGate")
leviSec:Toggle("Auto Trade Spy", "Bribe Spy NPC automatically", _G.KuroEvents.Leviathan, "TradeSpy")

local heartSec = Handler.Section(ieLeft, "Leviathan Heart")
heartSec:Toggle("Auto Shoot Leviathan Heart", "Harpoon the dropped heart", _G.KuroEvents.Heart, "Shoot", stopFlyIfOff)
heartSec:Toggle("Auto Deliver Leviathan Heart", "Guide boat with heart to target", _G.KuroEvents.Heart, "Deliver")
heartSec:Dropdown("Heart Delivery Destination", "Select delivery island", { "Tiki", "Hydra" }, _G.KuroEvents.Heart, "Dest")
local heartBoatDrop = heartSec:Dropdown("Select Boat", "Choose active boat", { "Beast Hunter" }, _G.KuroEvents.Heart, "SelectedBoat", nil, true)
heartSec:Button("Refresh Boat List", "Rescan spawned boats in map", "Refresh", function()
    if _G.KuroScripts and _G.KuroScripts.GetBoatNames and heartBoatDrop and heartBoatDrop.Refresh then
        heartBoatDrop:Refresh(_G.KuroScripts.GetBoatNames())
    end
end)
heartSec:Toggle("Auto Ignite Hydra Torches", "Light torches around Hydra Island", _G.KuroEvents.Heart, "IgniteTorches", stopFlyIfOff)

local kitSec = Handler.Section(ieRight, "Kitsune Event")
kitSec:Toggle("Auto Collect Azure Ember", "Gather floating Azure Embers", _G.KuroEvents.Kitsune, "CollectEmber", stopFlyIfOff)
kitSec:Toggle("Auto Trade Azure Ember", "Offer embers at Kitsune Shrine", _G.KuroEvents.Kitsune, "TradeEmber", stopFlyIfOff)
kitSec:Button("Teleport Kitsune Island", "Tween directly to Kitsune Island", "Go", function()
    if _G.KuroScripts and _G.KuroScripts.TeleportToIslandEvent then
        _G.KuroScripts.TeleportToIslandEvent("Kitsune Island")
    end
end)
kitSec:Toggle("Auto Find Kitsune Island", "Fly automatically when spawned", _G.KuroEvents.Kitsune, "Find", stopFlyIfOff)
kitSec:Toggle("Auto Kitsune Statue", "Interact with Kitsune Statue", _G.KuroEvents.Kitsune, "Statue", stopFlyIfOff)

local mirageSec = Handler.Section(ieRight, "Mirage Island")
mirageSec:Button("Teleport Mirage Island", "Tween directly to Mirage Island", "Go", function()
    if _G.KuroScripts and _G.KuroScripts.TeleportToIslandEvent then
        _G.KuroScripts.TeleportToIslandEvent("Mirage Island")
    end
end)
mirageSec:Toggle("Auto Find Mirage Island", "Fly automatically when spawned", _G.KuroEvents.Mirage, "Find", stopFlyIfOff)
mirageSec:Toggle("Tween to Highest Point", "Go to peak for moon resonance", _G.KuroEvents.Mirage, "Highest", stopFlyIfOff)
mirageSec:Toggle("Auto Collect Blue Gear", "Find & grab hidden Blue Gear", _G.KuroEvents.Mirage, "CollectBlueGear", stopFlyIfOff)

local phSec = Handler.Section(ieRight, "Prehistoric Event")
phSec:Toggle("Find Prehistoric", "Tween to Prehistoric Island", _G.KuroEvents.Prehistoric, "Find", stopFlyIfOff)
phSec:Toggle("Start Prehistoric", "Trigger relic & lower volcano pressure", _G.KuroEvents.Prehistoric, "Start", stopFlyIfOff)
phSec:Toggle("Instant Kill Golem", "Eliminate Lava Golems automatically", _G.KuroEvents.Prehistoric, "InstantKillGolem")
phSec:Toggle("Avoid Volcano Crater", "Keep safe distance from top lava", _G.KuroEvents.Prehistoric, "AvoidCrater", nil, true)
phSec:Toggle("Auto Craft Volcano Magnet", "Craft Volcanic Magnet if missing", _G.KuroEvents.Prehistoric, "CraftMagnet")
phSec:Toggle("Auto Collect Bones", "Collect Dinosaur Bones", _G.KuroEvents.Prehistoric, "CollectBones", stopFlyIfOff)
phSec:Toggle("Auto Collect Egg", "Grab Dragon Egg", _G.KuroEvents.Prehistoric, "CollectEgg", stopFlyIfOff)
phSec:Toggle("Ignore Bones", "Skip Dinosaur Bones", _G.KuroEvents.Prehistoric, "IgnoreBones", nil, true)
phSec:Toggle("Ignore Eggs", "Skip Dragon Egg", _G.KuroEvents.Prehistoric, "IgnoreEggs", nil, true)
phSec:Toggle("Reset After Prehistoric", "Reset character after looting", _G.KuroEvents.Prehistoric, "ResetAfter", nil, true)
local raceLeft, raceRight = Components.CreateColumns(TabObjects["Race"])

local raceSwitchSec = Handler.Section(raceLeft, "Switch & Reroll Race")
raceSwitchSec:Button("Ghoul Race", "Switch current race to Ghoul.", "Equip", function()
    invokeComm("Ectoplasm", "Change", 4)
end)
raceSwitchSec:Button("Cyborg Race", "Switch current race to Cyborg.", "Equip", function()
    invokeComm("CyborgTrainer", "Buy")
end)
raceSwitchSec:Button("Draco Race", "Switch current race to Draco.", "Equip", function()
    invokeComm("DracoTrainer", "Buy")
end)
raceSwitchSec:Button("Reroll Race (3,000 F)", "Spend 3,000 Fragments for a random race.", "Reroll", function()
    invokeComm("BlackbeardReward", "Reroll", "2")
end)
raceSwitchSec:Dropdown("Target Reroll Race", "Desired race for auto reroll.", { "Human", "Shark", "Angel", "Rabbit" }, _G.KuroRace.Reroll, "Target")
raceSwitchSec:Toggle("Auto Reroll Target Race", "Keep rerolling until target race is obtained.", _G.KuroRace.Reroll, "Auto")

local raceV23Sec = Handler.Section(raceLeft, "Race V2 & V3 Progression")
raceV23Sec:Toggle("Auto Race V2", "Collect 3 flowers & upgrade to V2.", _G.KuroRace.Progression, "AutoV2", stopFlyIfOff)
raceV23Sec:Toggle("Auto Race V3", "Complete Arowe's V3 race quest.", _G.KuroRace.Progression, "AutoV3", stopFlyIfOff)

local initialRacePlayers = getServerPlayers()
_G.KuroRace.Party.SelectedMember = initialRacePlayers[1]

local racePartySec = Handler.Section(raceLeft, "Trial Party & V3 Sync")
local racePartyDrop = racePartySec:Dropdown("Select Trial Partner", "Pick teammate for Temple of Time trials", initialRacePlayers, _G.KuroRace.Party, "SelectedMember", nil, true)
racePartySec:Button("Refresh Partners", "Update online player list", "Refresh", function()
    if racePartyDrop and racePartyDrop.Refresh then
        racePartyDrop:Refresh(getServerPlayers())
    end
end)
racePartySec:Button("Add / Remove Partner", "Toggle player in Trial Party list", "Toggle", function()
    local target = _G.KuroRace.Party.SelectedMember
    if not target or target == "" or target == "None" then
        return
    end
    local idx = table.find(_G.KuroRace.Party.Members, target)
    if idx then
        table.remove(_G.KuroRace.Party.Members, idx)
    else
        table.insert(_G.KuroRace.Party.Members, target)
    end
end)
racePartySec:Button("Clear Trial Party", "Remove all partners from Trial Party", "Clear", function()
    table.clear(_G.KuroRace.Party.Members)
end)
racePartySec:Toggle("Auto Sync V3 With Team", "Trigger Race V3 automatically when partner activates V3", _G.KuroRace.Party, "AutoSyncV3")

local templeSec = Handler.Section(raceRight, "Temple of Time & Lever")
templeSec:Button("Teleport Temple of Time", "Tween to Great Tree Temple entrance.", "Go", function()
    if _G.KuroScripts and _G.KuroScripts.TweenTo then
        _G.KuroScripts.TweenTo(CFrame.new(28286, 14896, 102), _G.KuroSettings.Movement.TweenSpeed)
    end
end)
templeSec:Button("Teleport Ancient One", "Tween directly to V4 gear upgrade NPC.", "Go", function()
    if _G.KuroScripts and _G.KuroScripts.TweenTo then
        _G.KuroScripts.TweenTo(CFrame.new(28981, 14888, -120), _G.KuroSettings.Movement.TweenSpeed)
    end
end)
templeSec:Button("Teleport Trial Door", "Tween to your active race trial door.", "Go", function()
    if _G.KuroScripts and _G.KuroScripts.TeleportToTrialDoor then
        _G.KuroScripts.TeleportToTrialDoor()
    end
end)
templeSec:Toggle("Auto Pull Lever", "Find Mirage, resonate moon & pull Temple lever.", _G.KuroRace.Progression, "AutoPullLever", stopFlyIfOff)

local raceV4Sec = Handler.Section(raceRight, "Race V4 & Awakening")
raceV4Sec:Toggle("Auto Complete Trial", "Automatically finish your active Race V4 trial.", _G.KuroRace.Awakening, "AutoTrial", stopFlyIfOff)
raceV4Sec:Toggle("Auto Kill Trial Players", "Eliminate opponents after trial finishes.", _G.KuroRace.Awakening, "AutoTrialKill", stopFlyIfOff)
raceV4Sec:Toggle("Auto Train Awakening", "Activate V4 & farm awakening bar.", _G.KuroRace.Awakening, "AutoTrain", stopFlyIfOff)
raceV4Sec:Toggle("Auto Buy Ancient Gear", "Purchase V4 gear upgrades at Ancient One.", _G.KuroRace.Awakening, "AutoBuyGear")
raceV4Sec:Toggle("Auto Activate Race V3", "Trigger Race V3 ability automatically.", _G.KuroRace.Awakening, "AutoActivateV3", nil, true)
raceV4Sec:Toggle("Auto Activate Race V4", "Trigger Awakening transformation automatically.", _G.KuroRace.Awakening, "AutoActivateV4", nil, true)

local fruitLeft, fruitRight = Components.CreateColumns(TabObjects["Fruit"])

local fruitAutoSec = Handler.Section(fruitLeft, "Gacha & Storage")
fruitAutoSec:Button("Roll Random Fruit", "Buy a random fruit from Blox Fruit Gacha.", "Roll", function()
    invokeComm("Cousin", "Buy")
end)
fruitAutoSec:Toggle("Auto Random Fruit", "Roll Blox Fruit Gacha automatically every 2 hours.", _G.KuroFruit, "AutoRandom")
fruitAutoSec:Button("Store All Backpack Fruits", "Store every fruit currently in your backpack.", "Store", function()
    local containers = { LP:FindFirstChild("Backpack"), LP.Character }
    for _, box in ipairs(containers) do
        if box then
            for _, item in ipairs(box:GetChildren()) do
                if item:IsA("Tool") and string.find(item.Name, "Fruit", 1, true) then
                    local original = item:GetAttribute("OriginalName") or item.Name
                    invokeComm("StoreFruit", original, item)
                end
            end
        end
    end
end)
fruitAutoSec:Toggle("Auto Store Fruit", "Automatically store any fruit in backpack.", _G.KuroFruit, "AutoStore")
fruitAutoSec:Toggle("Auto Eat Target Fruit", "Automatically eat selected sniper fruit when obtained.", _G.KuroFruit, "AutoEat")
fruitAutoSec:Toggle("Auto Drop Unstored Fruits", "Drop duplicate fruits if inventory storage is full.", _G.KuroFruit, "AutoDrop")

local fruitWorldSec = Handler.Section(fruitLeft, "World Fruit & ESP")
fruitWorldSec:Button("Teleport to Spawned Fruit", "Tween directly to the nearest dropped fruit.", "Go", function()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp or not _G.KuroScripts or not _G.KuroScripts.TweenTo then
        return
    end
    for _, obj in ipairs(Workspace:GetChildren()) do
        if string.find(obj.Name, "Fruit", 1, true) then
            local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
            if handle then
                _G.KuroScripts.TweenTo(handle.CFrame)
                break
            end
        end
    end
end)
fruitWorldSec:Toggle("Auto Collect Dropped Fruits", "Fly automatically to spawned fruits in world.", _G.KuroFruit, "AutoCollect", stopFlyIfOff)
fruitWorldSec:Toggle("Auto Bring Fruit", "Pull spawned fruits directly to your character.", _G.KuroFruit, "AutoBring")
fruitWorldSec:Toggle("Fruit ESP", "Highlight spawned fruits across the map.", _G.KuroFruit, "FruitESP", nil, true)
fruitWorldSec:Toggle("Auto Hop For Spawned Fruit", "Hop servers when no spawned fruit is detected.", _G.KuroFruit, "HopSpawnedFruit")

local sniperFruits = {
    "Dragon-Dragon", "Kitsune-Kitsune", "Yeti-Yeti", "Gas-Gas",
    "Leopard-Leopard", "Spirit-Spirit", "Control-Control", "Venom-Venom",
    "Shadow-Shadow", "Dough-Dough", "T-Rex-T-Rex", "Mammoth-Mammoth",
    "Gravity-Gravity", "Blizzard-Blizzard", "Pain-Pain", "Rumble-Rumble",
    "Portal-Portal", "Phoenix-Phoenix", "Sound-Sound", "Spider-Spider",
    "Love-Love", "Buddha-Buddha", "Quake-Quake", "Magma-Magma",
    "Ghost-Ghost", "Barrier-Barrier", "Rubber-Rubber", "Light-Light",
    "Diamond-Diamond", "Dark-Dark", "Sand-Sand", "Ice-Ice",
    "Falcon-Falcon", "Flame-Flame", "Spike-Spike", "Smoke-Smoke",
    "Bomb-Bomb", "Spring-Spring", "Blade-Blade", "Spin-Spin", "Rocket-Rocket"
}

local fruitSniperSec = Handler.Section(fruitRight, "Dealer & Fruit Sniper")
fruitSniperSec:Button("Open Blox Fruit Dealer", "Open the Blox Fruit Dealer stock menu remotely.", "Open", function()
    invokeComm("GetFruits")
    local mainGui = LP.PlayerGui:FindFirstChild("Main")
    local fruitShop = mainGui and mainGui:FindFirstChild("FruitShop")
    if fruitShop then
        fruitShop.Visible = true
    end
end)
fruitSniperSec:Dropdown("Target Fruit", "Select fruit to snipe or auto-eat.", sniperFruits, _G.KuroFruit, "SniperTarget")
fruitSniperSec:Button("Buy Target Fruit Now", "Purchase selected target fruit if currently in stock.", "Buy", function()
    invokeComm("PurchaseRawFruit", _G.KuroFruit.SniperTarget, false)
end)
fruitSniperSec:Toggle("Auto Buy Sniper Fruit", "Automatically buy target fruit when in stock.", _G.KuroFruit, "AutoBuySniper")
fruitSniperSec:Toggle("Include Mirage Dealer Stock", "Check Mirage Island advanced stock for sniper.", _G.KuroFruit, "CheckMirageStock", nil, true)
fruitSniperSec:Toggle("Auto Hop For Sniper Stock", "Hop servers until target fruit appears in stock.", _G.KuroFruit, "HopStock")

local fruitRaidSec = Handler.Section(fruitRight, "Raid & Trade Utility")
fruitRaidSec:Toggle("Auto Unstore Cheap Fruit (< $1M)", "Unstore low-value fruits automatically for Raid Chips.", _G.KuroFruit, "AutoUnstoreRaid")

local tpLeft, tpRight = Components.CreateColumns(TabObjects["Teleport"])

local seaIslands = {
    [1] = { "Starter Island (Pirate)", "Starter Island (Marine)", "Jungle", "Pirate Village", "Desert", "Middle Town", "Frozen Village", "Marineford", "Skylands", "Prison", "Colosseum", "Magma Village", "Underwater City", "Fountain City" },
    [2] = { "Kingdom of Rose", "Cafe", "Green Zone", "Graveyard", "Snow Mountain", "Hot and Cold", "Cursed Ship", "Ice Castle", "Forgotten Island" },
    [3] = { "Port Town", "Hydra Island", "Great Tree", "Floating Turtle", "Castle on the Sea", "Haunted Castle", "Sea of Treats", "Tiki Outpost" }
}
local currentIslands = seaIslands[CurrentSea] or seaIslands[1]
local tpState = { Island = currentIslands[1], NPC = npcList[1] }

local islandSec = Handler.Section(tpLeft, "Island Navigation")
islandSec:Dropdown("Select Island", "Choose destination island", currentIslands, tpState, "Island", nil, true)
islandSec:Button("Teleport to Island", "Tween to selected island", "Go", function()
    if _G.KuroScripts and _G.KuroScripts.TeleportToIsland then
        _G.KuroScripts.TeleportToIsland(tpState.Island)
    end
end)
islandSec:Button("Stop Tween", "Cancel active movement", "Stop", function()
    if _G.KuroScripts and _G.KuroScripts.StopTween then
        _G.KuroScripts.StopTween()
    end
end)

local npcSec = Handler.Section(tpLeft, "NPC Navigation")
npcSec:Dropdown("Select NPC", "Choose NPC in current sea", npcList, tpState, "NPC", nil, true)
npcSec:Button("Teleport to NPC", "Find & tween to selected NPC", "Go", function()
    if _G.KuroScripts and _G.KuroScripts.TeleportToNPC then
        _G.KuroScripts.TeleportToNPC(tpState.NPC)
    end
end)

local travelSec = Handler.Section(tpRight, "Sea Travel")
travelSec:Button("Travel First Sea", "Teleport to Old World (Sea 1)", "Travel", function()
    invokeComm("TravelMain")
end)
travelSec:Button("Travel Second Sea", "Teleport to Dressrosa (Sea 2)", "Travel", function()
    invokeComm("TravelDressrosa")
end)
travelSec:Button("Travel Third Sea", "Teleport to Zou (Sea 3)", "Travel", function()
    invokeComm("TravelZou")
end)

local serverSec = Handler.Section(tpRight, "Server Controls")
local inputJobId = ""
serverSec:Button("Copy JobId", "Copy current server ID", "Copy", function()
    if setclipboard then
        setclipboard(tostring(game.JobId))
    end
end)
serverSec:Textbox("Target JobId", "Paste server JobId here", "xxxxxxxx-xxxx-xxxx...", "", function(txt)
    inputJobId = txt
end)
serverSec:Button("Join JobId", "Teleport to specific server", "Join", function()
    if _G.KuroScripts and _G.KuroScripts.JoinByJobId then
        _G.KuroScripts.JoinByJobId(inputJobId)
    end
end)
serverSec:Button("Rejoin Server", "Reconnect to current server", "Rejoin", function()
    if _G.KuroScripts and _G.KuroScripts.RejoinServer then
        _G.KuroScripts.RejoinServer()
    end
end)
serverSec:Button("Server Hop", "Switch to another public server", "Hop", function()
    if _G.KuroScripts and _G.KuroScripts.ServerHop then
        _G.KuroScripts.ServerHop()
    end
end)

local shopLeft, shopRight = Components.CreateColumns(TabObjects["Shop"])

local function buildShopButtons(parent, sectionTitle, items)
    local sec = Handler.Section(parent, sectionTitle)
    for _, item in ipairs(items) do
        sec:Button(item[1], item[2], item[3], function()
            invokeComm(unpack(item[4]))
        end)
    end
    return sec
end

local redeemCodes = {
    "kittgaming", "Sub2Fer999", "Enyu_is_Pro", "Magicbus", "JCWK",
    "Starcodeheo", "Bluxxy", "fudd10_v2", "SUB2GAMERROBOT_EXP1",
    "Sub2NoobMaster123", "Sub2UncleKizaru", "Sub2Daigrock", "Axiore",
    "TantaiGaming", "StrawHatMaine", "Sub2OfficialNoobie", "Fudd10",
    "Bignews", "TheGreatAce", "SECRET_ADMIN", "SUB2CAPTAINMAUI",
    "DEVSCOOKING", "NOOB_REFUND", "TY_FOR_WATCHING", "GAMER_ROBOT_1M"
}

local codeSec = Handler.Section(shopLeft, "Code")
codeSec:Button("Redeem All Codes", "Redeems every available code for free rewards.", "Redeem", function()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local redeemRemote = remotes and remotes:FindFirstChild("Redeem")
    if redeemRemote and redeemRemote:IsA("RemoteFunction") then
        task.spawn(function()
            for _, code in ipairs(redeemCodes) do
                pcall(function()
                    redeemRemote:InvokeServer(code)
                end)
                task.wait(0.15)
            end
        end)
    end
end)

buildShopButtons(shopLeft, "Abilities", {
    { "Geppo (10,000)", "Buys the Geppo ability for 10,000 Beli.", "Buy", { "BuyHaki", "Geppo" } },
    { "Buso (25,000)", "Buys Buso (Armament) Haki for 25,000 Beli.", "Buy", { "BuyHaki", "Buso" } },
    { "Soru (100,000)", "Buys the Soru ability for 100,000 Beli.", "Buy", { "BuyHaki", "Soru" } },
    { "Observation Haki (750,000)", "Buys Observation Haki for 750,000 Beli.", "Buy", { "KenTalk", "Buy" } }
})

buildShopButtons(shopLeft, "Epic", {
    { "Skull Guitar", "Buys the Skull Guitar from the shop.", "Buy", { "soulGuitarBuy", true } }
})

buildShopButtons(shopLeft, "Fragments", {
    { "Refund Stats (2,500)", "Refunds your stat points for 2,500 Fragments.", "Buy", { "BlackbeardReward", "Refund", "2" } },
    { "Reroll Race (3,000)", "Rerolls your race for 3,000 Fragments.", "Buy", { "BlackbeardReward", "Reroll", "2" } }
})

buildShopButtons(shopLeft, "Guns", {
    { "Kabucha (2,500 Fragments)", "Buys the Kabucha weapon for 2,500 Fragments.", "Buy", { "BlackbeardReward", "Slingshot", "2" } },
    { "Slingshot (5,000 Beli)", "Buys the Slingshot for 5,000 Beli.", "Buy", { "BuyItem", "Slingshot" } },
    { "Musket (8,000 Beli)", "Buys the Musket for 8,000 Beli.", "Buy", { "BuyItem", "Musket" } },
    { "Flintlock (10,500 Beli)", "Buys the Flintlock for 10,500 Beli.", "Buy", { "BuyItem", "Flintlock" } },
    { "Refined Slingshot (30,000 Beli)", "Buys the Refined Slingshot for 30,000 Beli.", "Buy", { "BuyItem", "Refined Slingshot" } },
    { "Refined Flintlock (65,000 Beli)", "Buys the Refined Flintlock for 65,000 Beli.", "Buy", { "BuyItem", "Refined Flintlock" } },
    { "Cannon (100,000 Beli)", "Buys the Cannon for 100,000 Beli.", "Buy", { "BuyItem", "Cannon" } },
    { "Bizarre Revolver (25 Ectoplasm)", "Buys the Bizarre Revolver for 25 Ectoplasm.", "Buy", { "Ectoplasm", "Buy", 1 } }
})

local showcaseOverlay = nil
local showSec = Handler.Section(shopRight, "Show")
showSec:Button("Show Items Picture", "Displays a picture of your inventory, level, race...", "Show", function()
    if showcaseOverlay and showcaseOverlay.Parent then
        showcaseOverlay.Visible = true
        return
    end

    local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
    local existing = parentGui:FindFirstChild("KuroShowcaseGui")
    if existing then
        existing:Destroy()
    end

    local sg = Instance.new("ScreenGui")
    sg.Name = "KuroShowcaseGui"
    sg.ResetOnSpawn = false
    sg.Parent = parentGui

    local card = Instance.new("Frame")
    card.Size = UDim2.fromOffset(260, 120)
    card.Position = UDim2.new(0.5, -130, 0, 14)
    card.BackgroundColor3 = Theme.Current.bg
    card.BorderSizePixel = 0
    card.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Color = Theme.Current.accent
    stroke.Thickness = 1.5
    stroke.Parent = card

    local thumb = Instance.new("ImageLabel")
    thumb.Size = UDim2.fromOffset(64, 64)
    thumb.Position = UDim2.fromOffset(12, 14)
    thumb.BackgroundColor3 = Theme.Current.surface
    thumb.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150"
    thumb.Parent = card

    local thumbCorner = Instance.new("UICorner")
    thumbCorner.CornerRadius = UDim.new(0, 8)
    thumbCorner.Parent = thumb

    local d = StatusLib and StatusLib.GetData and StatusLib.GetData() or {}
    local info = Instance.new("TextLabel")
    info.Size = UDim2.new(1, -92, 1, -20)
    info.Position = UDim2.fromOffset(86, 10)
    info.BackgroundTransparency = 1
    info.TextColor3 = Theme.Current.text
    info.Font = Enum.Font.GothamSemibold
    info.TextSize = 11
    info.TextXAlignment = Enum.TextXAlignment.Left
    info.TextYAlignment = Enum.TextYAlignment.Top
    info.TextWrapped = true
    info.Text = string.format(
        "%s\nLevel: %s | Race: %s\nBeli: %s\nFragments: %s\n%s",
        LP.DisplayName,
        tostring(d.Level or "-"),
        tostring(d.Race or "-"),
        tostring(d.Beli or "-"),
        tostring(d.Fragments or "-"),
        tostring(d.RaceTier or "Tier: 0")
    )
    info.Parent = card

    showcaseOverlay = sg
end)

showSec:Button("Remove Items Picture", "Removes the items picture from the screen.", "Hide", function()
    if showcaseOverlay and showcaseOverlay.Parent then
        showcaseOverlay:Destroy()
        showcaseOverlay = nil
    end
end)

buildShopButtons(shopRight, "Buy - Fighting Styles", {
    { "Black Leg", "Buys the Black Leg fighting style.", "Buy", { "BuyBlackLeg" } },
    { "Electro", "Buys the Electro fighting style.", "Buy", { "BuyElectro" } },
    { "Fishman Karate", "Buys the Fishman Karate fighting style.", "Buy", { "BuyFishmanKarate" } },
    { "Dragon Claw", "Buys the Dragon Claw fighting style.", "Buy", { "BlackbeardReward", "DragonClaw", "2" } },
    { "Superhuman", "Buys the Superhuman fighting style.", "Buy", { "BuySuperhuman" } },
    { "Death Step", "Buys the Death Step fighting style.", "Buy", { "BuyDeathStep" } },
    { "Sharkman Karate", "Buys the Sharkman Karate fighting style.", "Buy", { "BuySharkmanKarate" } },
    { "Electric Claw", "Buys the Electric Claw fighting style.", "Buy", { "BuyElectricClaw" } },
    { "Dragon Talon", "Buys the Dragon Talon fighting style.", "Buy", { "BuyDragonTalon" } },
    { "Godhuman", "Buys the Godhuman fighting style.", "Buy", { "BuyGodhuman" } },
    { "Sanguine Art", "Buys the Sanguine Art fighting style.", "Buy", { "BuySanguineArt" } }
})

buildShopButtons(shopRight, "Swords", {
    { "Katana (1,000 Beli)", "Buys the Katana for 1,000 Beli.", "Buy", { "BuyItem", "Katana" } },
    { "Cutlass (1,000 Beli)", "Buys the Cutlass for 1,000 Beli.", "Buy", { "BuyItem", "Cutlass" } },
    { "Dual Katana (12,000 Beli)", "Buys the Dual Katana for 12,000 Beli.", "Buy", { "BuyItem", "Dual Katana" } },
    { "Iron Mace (25,000)", "Buys the Iron Mace for 25,000 Beli.", "Buy", { "BuyItem", "Iron Mace" } },
    { "Triple Katana (60,000)", "Buys the Triple Katana for 60,000 Beli.", "Buy", { "BuyItem", "Triple Katana" } },
    { "Pipe (100,000)", "Buys the Pipe for 100,000 Beli.", "Buy", { "BuyItem", "Pipe" } },
    { "Dual-Headed Blade (400,000)", "Buys the Dual-Headed Blade for 400,000 Beli.", "Buy", { "BuyItem", "Dual-Headed Blade" } },
    { "Soul Cane (750,000)", "Buys the Soul Cane for 750,000 Beli.", "Buy", { "BuyItem", "Soul Cane" } },
    { "Claim Soul Cane (Magma Drill Reward)", "Claims Soul Cane reward if unlocked.", "Claim", { "BuyItem", "Soul Cane" } },
    { "Bisento (1,000,000)", "Buys the Bisento for 1,000,000 Beli.", "Buy", { "BuyItem", "Bisento" } }
})

local pvpLeft, pvpRight = Components.CreateColumns(TabObjects["Pvp"])

local pvpTargetSec = Handler.Section(pvpLeft, "Target Selection")
local initialPlayers = getServerPlayers()
_G.KuroPvp.TargetPlayer = initialPlayers[1]

local playerDrop = pvpTargetSec:Dropdown("Select Player", "Choose target player in server", initialPlayers, _G.KuroPvp, "TargetPlayer", nil, true)
pvpTargetSec:Button("Refresh Player List", "Update online players dropdown", "Refresh", function()
    if playerDrop and playerDrop.Refresh then
        playerDrop:Refresh(getServerPlayers())
    end
end)
pvpTargetSec:Toggle("Spectate Player", "Watch target player's camera", _G.KuroPvp, "Spectate", function(s)
    if not s and LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") then
        Workspace.CurrentCamera.CameraSubject = LP.Character:FindFirstChildOfClass("Humanoid")
    end
end)
pvpTargetSec:Toggle("Tween to Target", "Fly continuously above selected player", _G.KuroPvp, "TweenTarget", stopFlyIfOff)

local pvpCombatSec = Handler.Section(pvpRight, "PvP & Bounty Assist")
pvpCombatSec:Toggle("Skill Aimbot", "Aim skills directly at target player", _G.KuroPvp, "Aimbot")
pvpCombatSec:Toggle("Auto Bounty Hunt", "Hunt & hop servers for player bounty", _G.KuroPvp, "AutoBounty", stopFlyIfOff)
pvpCombatSec:Slider("Safe Escape HP %", "Fly sky-high when HP drops below %", _G.KuroPvp, "EscapeHP", 10, 80, 5)

local settingsLeft, settingsRight = Components.CreateColumns(TabObjects["Settings"])

local webhookSec = Handler.Section(settingsLeft, "Notifications")
webhookSec:Textbox("Discord Webhook URL", "Paste your Discord webhook URL", "https://discord.com/api/webhooks/...", _G.KuroWebhook, function(text)
    text = tostring(text)
    if string.find(text, "discord.com/api/webhooks/", 1, true) then
        _G.KuroWebhook = text
    else
        _G.KuroWebhook = ""
    end
end)
webhookSec:Button("Test Webhook", "Send test embed to Discord", "Test", function()
    if Webhook and Webhook.SendConnection then
        Webhook.SendConnection(_G.KuroWebhook)
    end
end)
webhookSec:Toggle("Notify Random / Found Fruit", "Alert on gacha or rare loot", _G.KuroWebhookConfig, "RandomFruit", nil, true)
webhookSec:Toggle("Notify Fruit Storage", "Alert when storing fruit", _G.KuroWebhookConfig, "FruitStorage", nil, true)
webhookSec:Toggle("Notify Kick / Disconnect", "Alert on kick or server leave", _G.KuroWebhookConfig, "KickDisconnect", nil, true)
webhookSec:Toggle("Notify Island Events", "Alert when sea/island events spawn", _G.KuroWebhookConfig, "EventSpawn", nil, true)
webhookSec:Toggle("Notify Level Up", "Alert when character levels up", _G.KuroWebhookConfig, "LevelUp", nil, true)

local utilSec = Handler.Section(settingsLeft, "Utility & Performance")
utilSec:Toggle("Anti-AFK", "Prevent 20-minute idle disconnect", _G, "KuroAntiAFK", nil, true)
utilSec:Button("FPS Boost", "Lower textures & particles for smoother FPS", "Apply", function()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Material = Enum.Material.SmoothPlastic
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
            obj.Enabled = false
        end
    end
end)
utilSec:Button("Remove Fog", "Clear atmospheric fog for full visibility", "Clear", function()
    Lighting.FogEnd = 100000
end)

LP.Idled:Connect(function()
    if _G.KuroAntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
end)

local configSec = Handler.Section(settingsRight, "Configuration")
configSec:Toggle("Auto Save", "Save settings automatically every 5s", SaveSystem, "AutoSave", nil, true)
configSec:Button("Save Config", "Save current settings to file", "Save", function()
    SaveSystem.Save(Theme)
end)
configSec:Button("Load Config", "Load saved settings from file", "Load", function()
    SaveSystem.Load(Theme)
end)
configSec:Button("Reset Config", "Restore all settings to default", "Reset", function()
    SaveSystem.Reset(Theme)
end)

local themeSec = Components.CreateSection(settingsRight, Theme, "Appearance")

themeWrap = Instance.new("Frame")
themeWrap.Name = "ThemeWrap"
themeWrap.Size = UDim2.new(1, 0, 0, 0)
themeWrap.AutomaticSize = Enum.AutomaticSize.Y
themeWrap.BackgroundTransparency = 1
themeWrap.Parent = themeSec

themePad = Instance.new("UIPadding")
themePad.PaddingTop = UDim.new(0, 8)
themePad.PaddingBottom = UDim.new(0, 8)
themePad.PaddingLeft = UDim.new(0, 8)
themePad.PaddingRight = UDim.new(0, 8)
themePad.Parent = themeWrap

themeGrid = Instance.new("Frame")
themeGrid.Name = "ThemeGrid"
themeGrid.Size = UDim2.new(1, 0, 0, 0)
themeGrid.AutomaticSize = Enum.AutomaticSize.Y
themeGrid.BackgroundTransparency = 1
themeGrid.BorderSizePixel = 0
themeGrid.Parent = themeWrap

themeGridLayout = Instance.new("UIGridLayout")
themeGridLayout.Name = "ThemeGridLayout"
themeGridLayout.CellSize = UDim2.new(0.5, -4, 0, 66)
themeGridLayout.CellPadding = UDim2.new(0, 7, 0, 7)
themeGridLayout.FillDirectionMaxCells = 2
themeGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
themeGridLayout.Parent = themeGrid

for eventKey, eventData in pairs(Theme.EventList) do
    Theme.List[eventData.theme.name] = eventData.theme
end

local activeEventKey, activeEventData = Theme.GetActiveEvent()

themeNames = {}
for themeName in pairs(Theme.List) do
    table.insert(themeNames, themeName)
end
table.sort(themeNames)

for _, themeName in ipairs(themeNames) do
    Components.CreateThemeCard(themeGrid, Theme, themeName, Theme.Current.name, function(selectedName)
        if activeEventData and selectedName == activeEventData.theme.name then
            Theme.ApplyEvent(activeEventKey)
            if KuroWindow and KuroWindow.Main then
                Theme.AttachEventEffect(KuroWindow.Main, activeEventKey)
            end
        else
            Theme.Apply(selectedName)
            Theme.ClearEventEffects()
        end
    end)
end

if Events and Events.Start then
    Events.Start(Webhook)
end

setProgress(100, "UI Ready")
task.wait(0.2)
destroyLoader()

local okScript, errScript = pcall(function()
    return loadstring(game:HttpGet(ScriptsURL))()
end)

if not okScript then
    warn("[KuroHub] Script load warning:", errScript)
end