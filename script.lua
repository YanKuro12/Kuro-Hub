local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")

local LP = Players.LocalPlayer

if _G.KuroScripts and _G.KuroScripts.Destroy then
    pcall(_G.KuroScripts.Destroy)
end

_G.KuroFarm = _G.KuroFarm or {}
_G.KuroBoss = _G.KuroBoss or {}
_G.KuroPriority = _G.KuroPriority or { Safety = {}, Tiers = {} }
_G.KuroMisc = _G.KuroMisc or {}
_G.KuroQuests = _G.KuroQuests or {}
_G.KuroItems = _G.KuroItems or {}
_G.KuroRaid = _G.KuroRaid or { Chip = {}, Flow = {}, Combat = {} }
_G.KuroDungeon = _G.KuroDungeon or {}
_G.KuroSea = _G.KuroSea or { Automation = {}, Monsters = {}, Boat = {}, Party = {} }
_G.KuroEvents = _G.KuroEvents or { Finder = {}, Leviathan = {}, Heart = {}, Kitsune = {}, Mirage = {}, Prehistoric = {} }
_G.KuroRace = _G.KuroRace or { Reroll = {}, Progression = {}, Party = {}, Awakening = {} }
_G.KuroFruit = _G.KuroFruit or {}
_G.KuroPvp = _G.KuroPvp or {}
_G.KuroSettings = _G.KuroSettings or {
    Combat = { SelectWeapon = "Melee", UseFruitM1 = true, UseSkills = false, Hold = { Z = 0, X = 0, C = 0, V = 0 } },
    Position = { DistX = 0, DistY = 18, DistZ = 0 },
    Buffs = { AutoBuso = true, AutoKen = false, AutoRaceV3 = false, AutoRaceV4 = false },
    Movement = { BringMob = true, TweenSpeed = 300 }
}
_G.KuroQuest = _G.KuroQuest or {}
_G.KuroMaterial = _G.KuroMaterial or {}
_G.KuroNpc = _G.KuroNpc or {}
_G.KuroBossData = _G.KuroBossData or {}
_G.KuroRecipes = _G.KuroRecipes or {}

local Engine = {
    Running = true,
    ActiveTween = nil,
    IsFlying = false,
    IsAttacking = false,
    Connections = {}
}

local PLACE_SEAS = {
    [2753915549] = 1,
    [4442272183] = 2,
    [7449423635] = 3,
    [79091703265657] = 2,
    [85211729168715] = 1,
}

local SEA_ISLAND_HINTS = {
    [3] = { "Tiki Outpost", "TikiOutpost", "Hydra Island", "Hydra", "Floating Turtle", "FloatingTurtle", "Castle on the Sea", "CastleOnTheSea", "Sea of Treats", "SeaOfTreats", "Haunted Castle", "HauntedCastle", "Port Town", "PortTown" },
    [2] = { "Kingdom of Rose", "KingdomOfRose", "Cursed Ship", "CursedShip", "Ice Castle", "IceCastle", "Hot and Cold", "HotAndCold", "Forgotten Island", "ForgottenIsland", "Graveyard", "Green Zone", "GreenZone", "Cafe" },
    [1] = { "Jungle", "Pirate Village", "PirateVillage", "Desert", "Frozen Village", "FrozenVillage", "Marine Fortress", "MarineFortress", "Skylands", "Upper Skylands", "UpperSkylands", "Prison", "Colosseum", "Magma Village", "MagmaVillage", "Underwater City", "UnderwaterCity", "Fountain City", "FountainCity" },
}

local function detectSea()
    local mapped = PLACE_SEAS[game.PlaceId]
    if mapped then return mapped end

    local map = Workspace:FindFirstChild("Map")
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")

    for sea, names in pairs(SEA_ISLAND_HINTS) do
        for _, name in ipairs(names) do
            if (locations and locations:FindFirstChild(name)) or (map and map:FindFirstChild(name)) then
                return sea
            end
        end
    end

    local data = LP:FindFirstChild("Data")
    local level = data and data:FindFirstChild("Level")
    if level then
        local lv = level.Value
        if lv >= 1500 then return 3 end
        if lv >= 700 then return 2 end
        return 1
    end

    warn("[Kuro] Sea tidak terdeteksi (PlaceId: " .. tostring(game.PlaceId) .. ")")
    return nil
end

local CurrentSea = detectSea()

local IslandCFrames = {
    [1] = {
        ["Starter Island (Pirate)"] = CFrame.new(1071, 16, 1426),
        ["Starter Island (Marine)"] = CFrame.new(-2573, 7, 2046),
        ["Jungle"] = CFrame.new(-1612, 37, 149),
        ["Pirate Village"] = CFrame.new(-1181, 5, 3803),
        ["Desert"] = CFrame.new(944, 21, 4373),
        ["Middle Town"] = CFrame.new(-655, 8, 1436),
        ["Frozen Village"] = CFrame.new(1198, 27, -1211),
        ["Marine Fortress"] = CFrame.new(-4505, 21, 4260),
        ["Skylands"] = CFrame.new(-4869, 718, -2623),
        ["Upper Skylands"] = CFrame.new(-7894, 5547, -380),
        ["Prison"] = CFrame.new(4875, 6, 734),
        ["Colosseum"] = CFrame.new(-1427, 7, -2792),
        ["Magma Village"] = CFrame.new(-5247, 13, 8504),
        ["Underwater City"] = CFrame.new(61163, 12, 1819),
        ["Fountain City"] = CFrame.new(5127, 60, 4105)
    },
    [2] = {
        ["Kingdom of Rose"] = CFrame.new(-387, 73, 148),
        ["Cafe"] = CFrame.new(-380, 77, 255),
        ["Green Zone"] = CFrame.new(-2448, 73, -3210),
        ["Graveyard"] = CFrame.new(-5411, 49, -721),
        ["Snow Mountain"] = CFrame.new(609, 401, -5372),
        ["Hot and Cold"] = CFrame.new(-5924, 16, -5030),
        ["Cursed Ship"] = CFrame.new(923, 125, 32885),
        ["Ice Castle"] = CFrame.new(5400, 28, -6236),
        ["Forgotten Island"] = CFrame.new(-3032, 318, -10075)
    },
    [3] = {
        ["Port Town"] = CFrame.new(-290, 7, 5343),
        ["Hydra Island"] = CFrame.new(5228, 604, 345),
        ["Great Tree"] = CFrame.new(2681, 1682, -7190),
        ["Floating Turtle"] = CFrame.new(-13274, 332, -7769),
        ["Castle on the Sea"] = CFrame.new(-5074, 315, -3153),
        ["Haunted Castle"] = CFrame.new(-9515, 142, 5535),
        ["Sea of Treats"] = CFrame.new(-2122, 54, -10159),
        ["Tiki Outpost"] = CFrame.new(-16224, 9, 439)
    }
}

local BoneMobs = { "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy" }
local EctoMobs = { "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer" }
local EliteMobs = { "Deandre", "Diablo", "Urban" }
local TikiMobs = { "Isle Outlaw", "Island Boy", "Sun-kissed Warrior", "Isle Champion", "Serpent Hunter" }
local CakeMobs = { "Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker" }
local SummonBossNames = { "Tyrant of the Skies", "rip_indra True Form", "Darkbeard", "Dough King", "Cake Prince" }

local CombatFrameworkR = nil
local CameraShakerR = nil

pcall(function()
    local ps = LP:WaitForChild("PlayerScripts", 5)
    if ps and ps:FindFirstChild("CombatFramework") then
        CombatFrameworkR = require(ps.CombatFramework)
    end
    local util = ReplicatedStorage:FindFirstChild("Util")
    if util and util:FindFirstChild("CameraShaker") then
        CameraShakerR = require(util.CameraShaker)
    end
end)

local function addConnection(sig, fn)
    local conn = sig:Connect(fn)
    table.insert(Engine.Connections, conn)
    return conn
end

local function getRoot()
    local char = LP.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
    local char = LP.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function invokeComm(...)
    local args = { ... }
    local ok, res = pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local commF = remotes and remotes:FindFirstChild("CommF_")
        if commF then
            return commF:InvokeServer(unpack(args))
        end
        return nil
    end)
    return ok and res or nil
end

local function fireCommE(...)
    local args = { ... }
    pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local commE = remotes and remotes:FindFirstChild("CommE")
        if commE then
            commE:FireServer(unpack(args))
        end
    end)
end

local function safeClickDetector(cd)
    if cd and fireclickdetector then
        pcall(fireclickdetector, cd)
    end
end

local function safeFireSignal(sig)
    if sig and firesignal then
        pcall(firesignal, sig)
    end
end

local function isLowHP(enabled, threshold)
    if not enabled then
        return false
    end
    local hum = getHumanoid()
    if not hum or hum.MaxHealth <= 0 then
        return false
    end
    return ((hum.Health / hum.MaxHealth) * 100) <= (threshold or 30)
end

local function updateFlightPlatform(active)
    local existing = Workspace:FindFirstChild("KuroFlightFloor")
    if active then
        local hrp = getRoot()
        if not hrp then return end
        if not existing then
            local part = Instance.new("Part")
            part.Name = "KuroFlightFloor"
            part.Anchored = true
            part.CanCollide = true
            part.Transparency = 1
            part.Size = Vector3.new(30, 0.5, 30)
            part.Parent = Workspace
            existing = part
        end
        existing.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y - 3.92, hrp.Position.Z)
    elseif existing then
        existing:Destroy()
    end
end