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

addConnection(RunService.Stepped, function()
    if not Engine.Running then return end
    local char = LP.Character
    if not char then return end
    if Engine.IsFlying then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
        updateFlightPlatform(true)
    else
        updateFlightPlatform(false)
    end
end)

addConnection(RunService.Heartbeat, function()
    if not Engine.Running or not Engine.IsAttacking then return end
    local ok = false
    if CombatFrameworkR and CombatFrameworkR.activeController then
        ok = pcall(function()
            local ac = CombatFrameworkR.activeController
            ac.attacking = false
            ac.blocking = false
            ac.timeToNextAttack = tick() - 1
            ac.timeToNextBlock = 0
            ac.increment = 3
            ac.hitboxMagnitude = 120
            local char = LP.Character
            if char then
                local stun = char:FindFirstChild("Stun")
                if stun then stun.Value = 0 end
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then hum.Sit = false end
            end
            if CameraShakerR then CameraShakerR:Stop() end
            VirtualUser:CaptureController()
            VirtualUser:Button1Down(Vector2.new(1280, 672))
        end)
    end
    if not ok then
        local char = LP.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if tool then tool:Activate() end
    end
end)

function Engine.StopTween()
    Engine.IsFlying = false
    Engine.IsAttacking = false
    updateFlightPlatform(false)
    if Engine.ActiveTween then
        pcall(function() Engine.ActiveTween:Cancel() end)
        Engine.ActiveTween = nil
    end
    local hrp = getRoot()
    if hrp then hrp.AssemblyLinearVelocity = Vector3.zero end
end

function Engine.TweenTo(targetCFrame, customSpeed)
    local hrp = getRoot()
    local hum = getHumanoid()
    if not hrp or not hum or hum.Health <= 0 or not targetCFrame then return end
    local distance = (hrp.Position - targetCFrame.Position).Magnitude
    if distance <= 12 then
        Engine.IsFlying = true
        hrp.CFrame = targetCFrame
        return
    end
    local speed = customSpeed or (_G.KuroSettings.Movement and _G.KuroSettings.Movement.TweenSpeed) or 300
    local duration = math.max(0.05, distance / speed)
    if Engine.ActiveTween then
        pcall(function() Engine.ActiveTween:Cancel() end)
    end
    Engine.IsFlying = true
    local tween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = targetCFrame })
    Engine.ActiveTween = tween
    tween:Play()
end

function Engine.GetIslands(sea)
    local list = {}
    local targetTable = IslandCFrames[sea or CurrentSea] or {}
    for name in pairs(targetTable) do table.insert(list, name) end
    table.sort(list)
    return list
end

function Engine.TeleportToIsland(islandName)
    if not islandName then return end
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
    local locObj = locations and locations:FindFirstChild(islandName)
    if locObj and locObj:IsA("BasePart") then
        Engine.TweenTo(locObj.CFrame * CFrame.new(0, 35, 0))
        return
    end
    local seaTable = IslandCFrames[CurrentSea]
    local targetCF = seaTable and seaTable[islandName]
    if targetCF then
        Engine.TweenTo(targetCF)
    end
end

function Engine.TeleportToNPC(npcName)
    local wsNpcs = Workspace:FindFirstChild("NPCs")
    local rsNpcs = ReplicatedStorage:FindFirstChild("NPCs")
    local target = (wsNpcs and wsNpcs:FindFirstChild(npcName)) or (rsNpcs and rsNpcs:FindFirstChild(npcName))
    if target then
        Engine.TweenTo(target:GetPivot() * CFrame.new(0, 4, 4))
        return
    end
    if _G.KuroNpc and _G.KuroNpc.Find then
        local npcInfo = _G.KuroNpc.Find(npcName, CurrentSea)
        if npcInfo then
            if npcInfo.CFrame then
                Engine.TweenTo(npcInfo.CFrame)
            elseif npcInfo.Island then
                Engine.TeleportToIsland(npcInfo.Island)
            end
        end
    end
end

function Engine.TeleportToIslandEvent(eventName)
    local mapAliases = {
        ["Mirage Island"] = "MysticIsland",
        ["Kitsune Island"] = "KitsuneIsland",
        ["Prehistoric Island"] = "PrehistoricIsland",
        ["Frozen Dimension"] = "FrozenDimension"
    }
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
    local loc = locations and locations:FindFirstChild(eventName)
    if loc then
        Engine.TweenTo(loc:GetPivot() * CFrame.new(0, 60, 0))
        return true
    end
    local map = Workspace:FindFirstChild("Map")
    local modelName = mapAliases[eventName]
    local model = map and modelName and map:FindFirstChild(modelName)
    if model then
        Engine.TweenTo(model:GetPivot() * CFrame.new(0, 60, 0))
        return true
    end
    return false
end

function Engine.TeleportToRaidLab()
    if CurrentSea == 2 then
        Engine.TweenTo(CFrame.new(-6438, 250, -4501))
    elseif CurrentSea == 3 then
        Engine.TweenTo(CFrame.new(-5017, 315, -2823))
    end
end

function Engine.TeleportToDungeon()
    Engine.TeleportToIsland("Tiki Outpost")
end

function Engine.TeleportToTrialDoor()
    local data = LP:FindFirstChild("Data")
    local raceVal = data and data:FindFirstChild("Race")
    local raceName = raceVal and tostring(raceVal.Value) or "Human"
    local doors = {
        Human = CFrame.new(29221, 14890, -205),
        Shark = CFrame.new(28967, 14890, -86),
        Angel = CFrame.new(28967, 14918, 234),
        Rabbit = CFrame.new(29020, 14890, -378),
        Cyborg = CFrame.new(28492, 14895, -422),
        Ghoul = CFrame.new(28672, 14890, 454)
    }
    Engine.TweenTo(doors[raceName] or CFrame.new(28286, 14896, 102))
end

function Engine.TeleportToBoat()
    local boats = Workspace:FindFirstChild("Boats")
    if not boats then return end
    for _, boat in ipairs(boats:GetChildren()) do
        local owner = boat:FindFirstChild("Owner")
        if owner and tostring(owner.Value) == LP.Name then
            local seat = boat:FindFirstChildWhichIsA("VehicleSeat", true)
            if seat then
                Engine.TweenTo(seat.CFrame * CFrame.new(0, 3, 0))
                return
            end
        end
    end
end

function Engine.GetBoatNames()
    local names = {}
    local boats = Workspace:FindFirstChild("Boats")
    if boats then
        for _, boat in ipairs(boats:GetChildren()) do
            if not table.find(names, boat.Name) then
                table.insert(names, boat.Name)
            end
        end
    end
    return #names > 0 and names or { "Beast Hunter" }
end

function Engine.JoinByJobId(jobId)
    if type(jobId) == "string" and #jobId > 10 then
        pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, jobId, LP)
        end)
    end
end

function Engine.RejoinServer()
    pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
    end)
end

function Engine.ServerHop()
    pcall(function()
        local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
        local raw = game:HttpGet(url)
        local data = HttpService:JSONDecode(raw)
        if data and data.data then
            for _, srv in ipairs(data.data) do
                if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LP)
                    break
                end
            end
        end
    end)
end

local function equipCategory(category)
    local char = LP.Character
    local hum = getHumanoid()
    local backpack = LP:FindFirstChild("Backpack")
    if not char or not hum or not backpack then return end
    local equipped = char:FindFirstChildOfClass("Tool")
    if equipped and (equipped.ToolTip == category or equipped.Name == category) then return end
    for _, tool in ipairs(backpack:GetChildren()) do
        if tool:IsA("Tool") and (tool.ToolTip == category or tool.Name == category) then
            hum:EquipTool(tool)
            break
        end
    end
end

local lastBuffCheck = 0
local function maintainBuffs()
    if os.clock() - lastBuffCheck < 1.5 then return end
    lastBuffCheck = os.clock()
    local char = LP.Character
    if not char then return end
    local buffs = _G.KuroSettings.Buffs
    if buffs.AutoBuso and not char:FindFirstChild("HasBuso") then
        invokeComm("Buso")
    end
    if buffs.AutoKen then
        fireCommE("Ken", true)
    end
    if buffs.AutoRaceV3 then
        fireCommE("ActivateAbility")
    end
    if buffs.AutoRaceV4 then
        local backpack = LP:FindFirstChild("Backpack")
        local awk = (backpack and backpack:FindFirstChild("Awakening")) or char:FindFirstChild("Awakening")
        if awk and awk:IsA("Tool") then
            local hum = getHumanoid()
            if hum and awk.Parent == backpack then
                hum:EquipTool(awk)
            end
            awk:Activate()
        end
    end
end

local function bringMobs(targetName, anchorCFrame, forceBring)
    if (not _G.KuroSettings.Movement.BringMob and not forceBring) or not anchorCFrame then return end
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then return end
    for _, mob in ipairs(enemies:GetChildren()) do
        if not targetName or mob.Name == targetName then
            local hum = mob:FindFirstChildOfClass("Humanoid")
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 then
                if (hrp.Position - anchorCFrame.Position).Magnitude <= 300 then
                    hrp.CFrame = anchorCFrame
                    hrp.CanCollide = false
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hum.PlatformStand = true
                    hum.WalkSpeed = 0
                end
            end
        end
    end
end

local function castSkills()
    local hold = _G.KuroSettings.Combat.Hold or {}
    local keys = {
        { Key = Enum.KeyCode.Z, Hold = hold.Z or 0 },
        { Key = Enum.KeyCode.X, Hold = hold.X or 0 },
        { Key = Enum.KeyCode.C, Hold = hold.C or 0 },
        { Key = Enum.KeyCode.V, Hold = hold.V or 0 }
    }
    for _, item in ipairs(keys) do
        VirtualInputManager:SendKeyEvent(true, item.Key, false, game)
        if item.Hold > 0 then
            task.wait(item.Hold)
        end
        VirtualInputManager:SendKeyEvent(false, item.Key, false, game)
    end
end

local function prepareMobHitbox(mob)
    local hum = mob:FindFirstChildOfClass("Humanoid")
    local hrp = mob:FindFirstChild("HumanoidRootPart")
    if hum and hrp and hum.Health > 0 then
        hum.PlatformStand = true
        hum.Sit = true
        hrp.CanCollide = false
        hrp.Size = Vector3.new(50, 50, 50)
    end
end

local function findNearestEnemy(filterName, maxRange)
    local hrp = getRoot()
    local enemies = Workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then return nil end
    local closest, shortest = nil, maxRange or math.huge
    for _, mob in ipairs(enemies:GetChildren()) do
        if not filterName or mob.Name == filterName then
            local hum = mob:FindFirstChildOfClass("Humanoid")
            local mRoot = mob:FindFirstChild("HumanoidRootPart")
            if hum and mRoot and hum.Health > 0 then
                local dist = (hrp.Position - mRoot.Position).Magnitude
                if dist < shortest then
                    shortest = dist
                    closest = mob
                end
            end
        end
    end
    return closest
end

local function findMobFromList(nameList)
    local hrp = getRoot()
    local enemies = Workspace:FindFirstChild("Enemies")
    if not hrp or not enemies or type(nameList) ~= "table" then return nil end
    local closest, shortest = nil, math.huge
    for _, mob in ipairs(enemies:GetChildren()) do
        if table.find(nameList, mob.Name) then
            local hum = mob:FindFirstChildOfClass("Humanoid")
            local mRoot = mob:FindFirstChild("HumanoidRootPart")
            if hum and mRoot and hum.Health > 0 then
                local dist = (hrp.Position - mRoot.Position).Magnitude
                if dist < shortest then
                    shortest = dist
                    closest = mob
                end
            end
        end
    end
    return closest
end

local function engageTarget(target, useMasterySwitch, customHeight)
    local mRoot = target:FindFirstChild("HumanoidRootPart")
    local mHum = target:FindFirstChildOfClass("Humanoid")
    if not mRoot or not mHum or mHum.Health <= 0 then
        Engine.IsAttacking = false
        return
    end
    local hpPercent = (mHum.Health / math.max(1, mHum.MaxHealth)) * 100
    local threshold = _G.KuroFarm.MasteryHealth or 25
    if useMasterySwitch and hpPercent <= threshold then
        equipCategory(_G.KuroSettings.Combat.SelectWeapon or "Blox Fruit")
        task.spawn(castSkills)
    else
        equipCategory(useMasterySwitch and "Melee" or (_G.KuroSettings.Combat.SelectWeapon or "Melee"))
        if _G.KuroSettings.Combat.UseSkills and not useMasterySwitch then
            task.spawn(castSkills)
        end
    end
    maintainBuffs()
    prepareMobHitbox(target)
    local height = customHeight or _G.KuroSettings.Position.DistY or 18
    local offset = CFrame.new(
        _G.KuroSettings.Position.DistX or 0,
        height,
        _G.KuroSettings.Position.DistZ or 0
    )
    Engine.TweenTo(mRoot.CFrame * offset)
    bringMobs(target.Name, mRoot.CFrame)
    Engine.IsAttacking = true
end

local function hasToolNamed(toolName)
    local containers = { LP:FindFirstChild("Backpack"), LP.Character }
    for _, box in ipairs(containers) do
        if box and box:FindFirstChild(toolName) then return true end
    end
    return false
end

local function hasRareItem()
    return hasToolNamed("God's Chalice") or hasToolNamed("Fist of Darkness")
end

local function unstoreCheapFruit()
    local cheapList = {
        "Rocket-Rocket", "Spin-Spin", "Blade-Blade", "Spring-Spring",
        "Bomb-Bomb", "Smoke-Smoke", "Spike-Spike", "Flame-Flame",
        "Falcon-Falcon", "Ice-Ice", "Sand-Sand", "Dark-Dark"
    }
    local inv = invokeComm("getInventoryFruits")
    if type(inv) == "table" then
        for _, item in ipairs(inv) do
            if type(item) == "table" and item.Name and table.find(cheapList, item.Name) then
                invokeComm("LoadFruit", item.Name)
                return true
            end
        end
    end
    return false
end

local function countLitEagleEyes()
    local map = Workspace:FindFirstChild("Map")
    local tiki = map and map:FindFirstChild("TikiOutpost")
    if not tiki then return 0 end
    local litCount = 0
    for _, obj in ipairs(tiki:GetDescendants()) do
        if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "eye", 1, true) then
            if obj.Material == Enum.Material.Neon or obj.Transparency < 0.5 then
                litCount = litCount + 1
            end
        end
    end
    return litCount
end

local function findTemplePot()
    local map = Workspace:FindFirstChild("Map")
    local tiki = map and map:FindFirstChild("TikiOutpost")
    if not tiki then return nil end
    for _, obj in ipairs(tiki:GetDescendants()) do
        if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "pot", 1, true) then
            if obj.Transparency < 1 and obj.CanCollide then
                return obj
            end
        end
    end
    return nil
end

local function runSummonRitual(bossKey)
    local boss = _G.KuroBoss
    if bossKey == "Tyrant" and boss.SummonTyrant then
        if countLitEagleEyes() < 4 then
            local mob = findMobFromList(TikiMobs)
            if mob then
                engageTarget(mob, false)
            else
                Engine.IsAttacking = false
                Engine.TweenTo(CFrame.new(-16224, 60, 439))
            end
        else
            local pot = findTemplePot()
            if pot then
                equipCategory(_G.KuroSettings.Combat.SelectWeapon or "Melee")
                Engine.TweenTo(pot.CFrame * CFrame.new(0, 6, 0))
                Engine.IsAttacking = true
                task.spawn(castSkills)
            else
                Engine.IsAttacking = false
            end
        end
        return true
    elseif bossKey == "Indra" and boss.SummonIndra then
        local map = Workspace:FindFirstChild("Map")
        local castle = map and map:FindFirstChild("Castle on the Sea")
        if castle then
            for _, pad in ipairs(castle:GetDescendants()) do
                if pad:IsA("BasePart") and pad.Name == "Button" and pad.BrickColor ~= BrickColor.new("Lime green") then
                    Engine.TweenTo(pad.CFrame * CFrame.new(0, 2, 0))
                    return true
                end
            end
        end
        if hasToolNamed("God's Chalice") then
            equipCategory("God's Chalice")
            Engine.TweenTo(CFrame.new(-5561, 314, -2663))
            return true
        end
        return false
    elseif bossKey == "Darkbeard" and boss.SummonDarkbeard then
        if hasToolNamed("Fist of Darkness") then
            equipCategory("Fist of Darkness")
            Engine.TweenTo(CFrame.new(3780, 15, -3498))
            return true
        end
        return false
    elseif bossKey == "DoughKing" and boss.AutoDoughKing then
        if hasToolNamed("God's Chalice") then
            invokeComm("SweetChaliceNpc")
        end
        if hasToolNamed("Sweet Chalice") then
            equipCategory("Sweet Chalice")
            invokeComm("CakePrinceSpawner")
        end
        local cMob = findMobFromList(CakeMobs)
        if cMob then
            engageTarget(cMob, false)
        else
            Engine.TweenTo(CFrame.new(-2122, 75, -10159))
        end
        return true
    elseif bossKey == "CakePrince" and boss.SummonCakeBoss then
        invokeComm("CakePrinceSpawner")
        local cMob = findMobFromList(CakeMobs)
        if cMob then
            engageTarget(cMob, false)
        else
            Engine.TweenTo(CFrame.new(-2122, 75, -10159))
        end
        return true
    end
    return false
end

task.spawn(function()
    while Engine.Running do
        task.wait(0.1)
        pcall(function()
            local farm = _G.KuroFarm

            if _G.KuroPriority.Safety and isLowHP(_G.KuroPriority.Safety.PauseLowHP, _G.KuroPriority.Safety.SafeHP) then
                local hrp = getRoot()
                if hrp then
                    Engine.IsAttacking = false
                    Engine.TweenTo(CFrame.new(hrp.Position.X, hrp.Position.Y + 140, hrp.Position.Z))
                end
                return
            end

            if farm.AutoNearest then
                local nearest = findNearestEnemy(nil, 1500)
                if nearest then
                    engageTarget(nearest, false)
                else
                    Engine.IsAttacking = false
                end
            end

            if farm.AutoMaterial and farm.SelectedMaterial and _G.KuroMaterial and _G.KuroMaterial.Find then
                local matInfo = _G.KuroMaterial.Find(farm.SelectedMaterial, CurrentSea)
                if matInfo and matInfo.Targets then
                    local targetMob = findMobFromList(matInfo.Targets)
                    if targetMob then
                        engageTarget(targetMob, false)
                    else
                        Engine.IsAttacking = false
                    end
                end
            end

            if farm.AutoBones then
                local bMob = findMobFromList(BoneMobs)
                if bMob then
                    engageTarget(bMob, false)
                else
                    Engine.IsAttacking = false
                    Engine.TweenTo(CFrame.new(-9515, 165, 5535))
                end
            end

            if farm.AutoEctoplasm then
                local eMob = findMobFromList(EctoMobs)
                if eMob then
                    engageTarget(eMob, false)
                else
                    Engine.IsAttacking = false
                    Engine.TweenTo(CFrame.new(923, 140, 32885))
                end
            end

            if farm.AutoChest then
                if farm.StopRareItem and hasRareItem() then
                    farm.AutoChest = false
                    Engine.StopTween()
                    return
                end
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and string.find(obj.Name, "Chest", 1, true) and obj:FindFirstChild("TouchInterest") then
                        Engine.TweenTo(obj.CFrame)
                        break
                    end
                end
            end

            if farm.AutoLevel or farm.AutoMastery then
                if _G.KuroQuest and _G.KuroQuest.GetQuest then
                    local data = LP:FindFirstChild("Data")
                    local lvl = data and data:FindFirstChild("Level") and data.Level.Value or 1
                    local qInfo = _G.KuroQuest.GetQuest(lvl)
                    if qInfo then
                        local mainGui = LP.PlayerGui:FindFirstChild("Main")
                        local questFrame = mainGui and mainGui:FindFirstChild("Quest")
                        local hasQuest = questFrame and questFrame.Visible

                        if farm.AcceptQuest and not hasQuest and qInfo.NpcPos then
                            Engine.IsAttacking = false
                            Engine.TweenTo(qInfo.NpcPos)
                            local hrp = getRoot()
                            if hrp and (hrp.Position - qInfo.NpcPos.Position).Magnitude <= 20 then
                                task.wait(0.4)
                                invokeComm("SetSpawnPoint")
                                invokeComm("StartQuest", qInfo.QuestName, qInfo.QuestLevel)
                            end
                        else
                            local titleLabel = questFrame
                                and questFrame:FindFirstChild("Container")
                                and questFrame.Container:FindFirstChild("QuestTitle")
                                and questFrame.Container.QuestTitle:FindFirstChild("Title")

                            if hasQuest and titleLabel and qInfo.MobName and not string.find(titleLabel.Text, qInfo.MobName, 1, true) then
                                Engine.IsAttacking = false
                                Engine.StopTween()
                                invokeComm("AbandonQuest")
                            else
                                local mob = findNearestEnemy(qInfo.MobName)
                                if mob then
                                    engageTarget(mob, farm.AutoMastery)
                                else
                                    Engine.IsAttacking = false
                                    if qInfo.MobPos then
                                        Engine.TweenTo(qInfo.MobPos * CFrame.new(0, _G.KuroSettings.Position.DistY or 18, 0))
                                    end
                                end
                            end
                        end
                    end
                end
            end

            if farm.AutoStats then
                local data = LP:FindFirstChild("Data")
                local pts = data and data:FindFirstChild("Points")
                if pts and pts.Value > 0 then
                    invokeComm("AddPoint", farm.StatTarget or "Melee", 1)
                end
            end

            if farm.AutoNormalBoss then
                local bossMob = nil
                if farm.SelectedNormalBoss == "All" then
                    local enemies = Workspace:FindFirstChild("Enemies")
                    if enemies then
                        for _, mob in ipairs(enemies:GetChildren()) do
                            local hum = mob:FindFirstChildOfClass("Humanoid")
                            if hum and hum.Health > 0 and hum.MaxHealth >= 25000 then
                                bossMob = mob
                                break
                            end
                        end
                    end
                else
                    bossMob = findNearestEnemy(farm.SelectedNormalBoss, 5000)
                end
                if bossMob then
                    engageTarget(bossMob, false, 28)
                else
                    Engine.IsAttacking = false
                    if farm.HopNoNormalBoss then
                        Engine.ServerHop()
                        task.wait(3)
                    end
                end
            end

            if farm.AutoAllNormalBoss then
                local enemies = Workspace:FindFirstChild("Enemies")
                if enemies then
                    for _, mob in ipairs(enemies:GetChildren()) do
                        local hum = mob:FindFirstChildOfClass("Humanoid")
                        if hum and hum.Health > 0 and hum.MaxHealth >= 25000 then
                            engageTarget(mob, false, 28)
                            break
                        end
                    end
                end
            end
        end)
    end
end)

task.spawn(function()
    while Engine.Running do
        task.wait(0.15)
        pcall(function()
            local boss = _G.KuroBoss

            if boss.AutoAllAwakened then
                local awakened = findMobFromList(SummonBossNames)
                if awakened then
                    engageTarget(awakened, false, 28)
                    if boss.InstantKill then
                        local aHum = awakened:FindFirstChildOfClass("Humanoid")
                        if aHum and aHum.Health < aHum.MaxHealth * 0.85 then
                            aHum.Health = 0
                        end
                    end
                    return
                end
            end

            if boss.AutoTyrant then
                local tyrant = findNearestEnemy("Tyrant of the Skies", 6000)
                if tyrant then
                    engageTarget(tyrant, false, 30)
                    if boss.InstantKill then
                        local tHum = tyrant:FindFirstChildOfClass("Humanoid")
                        if tHum and tHum.Health < tHum.MaxHealth * 0.85 then
                            tHum.Health = 0
                        end
                    end
                    return
                end
                if runSummonRitual("Tyrant") then return end
            end

            if boss.AutoIndra then
                local indra = findNearestEnemy("rip_indra True Form", 6000)
                if indra then
                    engageTarget(indra, false, 30)
                    if boss.InstantKill then
                        local iHum = indra:FindFirstChildOfClass("Humanoid")
                        if iHum and iHum.Health < iHum.MaxHealth * 0.85 then
                            iHum.Health = 0
                        end
                    end
                    return
                end
                if runSummonRitual("Indra") then return end
            end

            if boss.AutoDoughKing then
                local dough = findNearestEnemy("Dough King", 6000)
                if dough then
                    engageTarget(dough, false, 30)
                    if boss.InstantKill then
                        local dHum = dough:FindFirstChildOfClass("Humanoid")
                        if dHum and dHum.Health < dHum.MaxHealth * 0.85 then
                            dHum.Health = 0
                        end
                    end
                    return
                end
                if runSummonRitual("DoughKing") then return end
            end

            if boss.AutoCakePrince then
                local cake = findNearestEnemy("Cake Prince", 6000)
                if cake then
                    engageTarget(cake, false, 30)
                    if boss.InstantKill then
                        local cHum = cake:FindFirstChildOfClass("Humanoid")
                        if cHum and cHum.Health < cHum.MaxHealth * 0.85 then
                            cHum.Health = 0
                        end
                    end
                    return
                end
                if runSummonRitual("CakePrince") then return end
            end

            if boss.AutoDarkbeard then
                local dark = findNearestEnemy("Darkbeard", 6000)
                if dark then
                    engageTarget(dark, false, 28)
                    if boss.InstantKill then
                        local dbHum = dark:FindFirstChildOfClass("Humanoid")
                        if dbHum and dbHum.Health < dbHum.MaxHealth * 0.85 then
                            dbHum.Health = 0
                        end
                    end
                    return
                end
                if runSummonRitual("Darkbeard") then return end
            end
        end)
    end
end)

task.spawn(function()
    while Engine.Running do
        task.wait(0.15)
        pcall(function()
            local misc = _G.KuroMisc
            if misc.AutoSurprise then
                invokeComm("Bones", "Buy", 1, 1)
            end
            if misc.AutoFactory then
                local core = findNearestEnemy("Core", 3000)
                if core then engageTarget(core, false) end
            end
            if misc.AutoElite then
                local elite = findMobFromList(EliteMobs)
                if elite then
                    engageTarget(elite, false)
                else
                    invokeComm("EliteHunter")
                end
            end
            if misc.AutoPirateRaid then
                local hrp = getRoot()
                local castlePos = Vector3.new(-5074, 315, -3153)
                local enemies = Workspace:FindFirstChild("Enemies")
                if enemies and hrp then
                    for _, mob in ipairs(enemies:GetChildren()) do
                        local mRoot = mob:FindFirstChild("HumanoidRootPart")
                        local mHum = mob:FindFirstChildOfClass("Humanoid")
                        if mRoot and mHum and mHum.Health > 0 and (mRoot.Position - castlePos).Magnitude <= 900 then
                            engageTarget(mob, false)
                            break
                        end
                    end
                end
            end
            if misc.AutoKenFarm then
                fireCommE("Ken", true)
                local mob = findNearestEnemy(nil, 800)
                if mob then
                    local mRoot = mob:FindFirstChild("HumanoidRootPart")
                    if mRoot then
                        Engine.TweenTo(mRoot.CFrame * CFrame.new(0, 5, 4))
                    end
                end
            end
        end)
    end
end)

task.spawn(function()
    while Engine.Running do
        task.wait(0.15)
        pcall(function()
            local raid = _G.KuroRaid
            local chip = raid.Chip or {}
            local flow = raid.Flow or {}
            local combat = raid.Combat or {}

            if combat.SafeDodge and isLowHP(combat.SafeDodge, combat.SafeHP) then
                local hrp = getRoot()
                if hrp then
                    Engine.IsAttacking = false
                    Engine.TweenTo(CFrame.new(hrp.Position.X, hrp.Position.Y + 140, hrp.Position.Z))
                end
                return
            end

            if chip.AutoUnstoreFruit and not hasToolNamed("Special Microchip") then
                unstoreCheapFruit()
            end

            if chip.AutoBuy and not hasToolNamed("Special Microchip") then
                invokeComm("RaidsNpc", "Select", chip.Selected or "Flame")
            end

            if flow.AutoStart or flow.AutoLoop then
                if hasToolNamed("Special Microchip") then
                    Engine.TeleportToRaidLab()
                    local map = Workspace:FindFirstChild("Map")
                    local circle = map and map:FindFirstChild("CircleIsland", true)
                    if circle then
                        safeClickDetector(circle:FindFirstChildWhichIsA("ClickDetector", true))
                    end
                end
            end

            if chip.AutoLawRaid then
                local order = findNearestEnemy("Order", 6000)
                if order then
                    engageTarget(order, false)
                else
                    invokeComm("BlackbeardReward", "Microchip", "2")
                    Engine.TweenTo(CFrame.new(-6217, 28, -5053))
                end
            end

            if flow.AutoNextIsland then
                local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
                local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
                if locations then
                    for i = 5, 1, -1 do
                        local isl = locations:FindFirstChild("Island " .. tostring(i))
                        if isl then
                            Engine.TweenTo(isl.CFrame * CFrame.new(0, 65, 0))
                            break
                        end
                    end
                end
            end

            if combat.AutoClear or combat.KillAura then
                local mob = findNearestEnemy(nil, 1200)
                if mob then
                    engageTarget(mob, false, 25)
                    if combat.BringMobs then
                        local mRoot = mob:FindFirstChild("HumanoidRootPart")
                        if mRoot then
                            bringMobs(nil, mRoot.CFrame, true)
                        end
                    end
                    if combat.KillAura then
                        local enemies = Workspace:FindFirstChild("Enemies")
                        if enemies then
                            for _, e in ipairs(enemies:GetChildren()) do
                                local eHum = e:FindFirstChildOfClass("Humanoid")
                                if eHum and eHum.Health > 0 then
                                    eHum.Health = 0
                                end
                            end
                        end
                    end
                end
            end

            if flow.AutoAwaken then
                invokeComm("Awakener", "Check")
                invokeComm("Awakener", "Awaken")
            end
        end)
    end
end)

task.spawn(function()
    while Engine.Running do
        task.wait(0.2)
        pcall(function()
            local dg = _G.KuroDungeon

            if dg.SafeDodge and isLowHP(dg.SafeDodge, dg.SafeHP) then
                local hrp = getRoot()
                if hrp then
                    Engine.IsAttacking = false
                    Engine.TweenTo(CFrame.new(hrp.Position.X, hrp.Position.Y + 140, hrp.Position.Z))
                end
                return
            end

            if dg.AutoCreateParty then
                invokeComm("Dungeon", "CreateParty", dg.PartyMode == "Solo Only")
                if dg.PartyMode == "Private Team" then
                    for _, memberName in ipairs(dg.PartyMembers or {}) do
                        local targetPlr = Players:FindFirstChild(memberName)
                        if targetPlr then
                            invokeComm("Dungeon", "Invite", targetPlr)
                        end
                    end
                end
            end

            if dg.AutoJoin or dg.AutoReplay then
                invokeComm("Dungeon", "Join", dg.Mode or "Normal")
            end

            if dg.AutoStart then
                invokeComm("Dungeon", "Start")
            end

            if dg.AutoPickBuff then
                local pg = LP:FindFirstChild("PlayerGui")
                if pg then
                    local keyword = string.split(dg.BuffPriority or "Damage", " ")[1]
                    local picked = false
                    for _, guiObj in ipairs(pg:GetDescendants()) do
                        if guiObj:IsA("TextButton") and guiObj.Visible then
                            if string.find(guiObj.Text, keyword, 1, true) then
                                safeFireSignal(guiObj.MouseButton1Click)
                                picked = true
                                break
                            end
                        end
                    end
                    if not picked and dg.AutoRerollBuff then
                        invokeComm("Dungeon", "RerollBuff")
                    end
                end
            end

            if dg.AutoClear or dg.KillAura then
                local enemies = Workspace:FindFirstChild("Enemies")
                local chosen = nil
                if enemies then
                    for _, mob in ipairs(enemies:GetChildren()) do
                        local hum = mob:FindFirstChildOfClass("Humanoid")
                        if hum and hum.Health > 0 then
                            if dg.PrioritizeBoss and hum.MaxHealth >= 50000 then
                                chosen = mob
                                break
                            end
                            chosen = chosen or mob
                        end
                    end
                end
                if chosen then
                    engageTarget(chosen, false, 22)
                    if dg.KillAura and enemies then
                        for _, mob in ipairs(enemies:GetChildren()) do
                            local hum = mob:FindFirstChildOfClass("Humanoid")
                            if hum and hum.Health > 0 then
                                hum.Health = 0
                            end
                        end
                    end
                end
            end

            if dg.AutoReward then
                invokeComm("Dungeon", "ClaimReward")
            end
        end)
    end
end)

task.spawn(function()
    while Engine.Running do
        task.wait(0.15)
        pcall(function()
            local sea = _G.KuroSea
            local automation = sea.Automation or {}
            local monsters = sea.Monsters or {}
            local boat = sea.Boat or {}
            local enemies = Workspace:FindFirstChild("Enemies")
            local seaBeasts = Workspace:FindFirstChild("SeaBeasts")
            local inSeaCombat = false

            if monsters.Terrorshark and enemies then
                local tShark = findNearestEnemy("Terrorshark", 3000)
                if tShark then
                    inSeaCombat = true
                    engageTarget(tShark, false, 35)
                end
            end

            if monsters.SeaBeast and seaBeasts then
                for _, sb in ipairs(seaBeasts:GetChildren()) do
                    local sbRoot = sb:FindFirstChild("HumanoidRootPart") or sb:FindFirstChildWhichIsA("BasePart")
                    local sbHum = sb:FindFirstChildOfClass("Humanoid")
                    if sbRoot and sbHum and sbHum.Health > 0 then
                        inSeaCombat = true
                        equipCategory(_G.KuroSettings.Combat.SelectWeapon or "Blox Fruit")
                        maintainBuffs()
                        Engine.TweenTo(sbRoot.CFrame * CFrame.new(0, 45, 0))
                        Engine.IsAttacking = true
                        task.spawn(castSkills)
                        break
                    end
                end
            end

            if monsters.ShipRaid and enemies then
                for _, ship in ipairs(enemies:GetChildren()) do
                    if string.find(ship.Name, "Brigade", 1, true) or string.find(ship.Name, "Ship", 1, true) then
                        local sPart = ship:FindFirstChildWhichIsA("BasePart")
                        if sPart then
                            inSeaCombat = true
                            equipCategory(_G.KuroSettings.Combat.SelectWeapon or "Blox Fruit")
                            Engine.TweenTo(sPart.CFrame * CFrame.new(0, 35, 0))
                            Engine.IsAttacking = true
                            task.spawn(castSkills)
                            break
                        end
                    end
                end
            end

            if monsters.Shark and enemies then
                local shark = findMobFromList({ "Shark", "Piranha" })
                if shark then
                    inSeaCombat = true
                    engageTarget(shark, false, 20)
                end
            end

            if automation.AutoShipwreck or automation.AutoTreasureIsland or automation.AutoSeaDrops then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and string.find(obj.Name, "Chest", 1, true) and obj:FindFirstChild("TouchInterest") then
                        Engine.TweenTo(obj.CFrame)
                        break
                    end
                end
            end

            if boat.AutoSit and not (inSeaCombat and boat.FreezeCombat) then
                local boats = Workspace:FindFirstChild("Boats")
                if boats then
                    for _, b in ipairs(boats:GetChildren()) do
                        local owner = b:FindFirstChild("Owner")
                        if owner and tostring(owner.Value) == LP.Name then
                            local seat = b:FindFirstChildWhichIsA("VehicleSeat", true)
                            local hum = getHumanoid()
                            if seat and hum then
                                if hum.SeatPart ~= seat then
                                    Engine.TweenTo(seat.CFrame)
                                else
                                    seat.MaxSpeed = boat.Speed or 250
                                    b:PivotTo(b:GetPivot() * CFrame.new(0, 0, -(boat.Speed or 250) * 0.15))
                                end
                            end
                            break
                        end
                    end
                end
            end
        end)
    end
end)

task.spawn(function()
    while Engine.Running do
        task.wait(0.15)
        pcall(function()
            local ev = _G.KuroEvents
            local ph = ev.Prehistoric or {}
            local kit = ev.Kitsune or {}
            local mir = ev.Mirage or {}
            local lev = ev.Leviathan or {}
            local heart = ev.Heart or {}
            local enemies = Workspace:FindFirstChild("Enemies")

            if ph.Find then
                Engine.TeleportToIslandEvent("Prehistoric Island")
            end
            if ph.Start then
                invokeComm("PrehistoricEvent", "Start")
            end
            if ph.InstantKillGolem and enemies then
                for _, g in ipairs(enemies:GetChildren()) do
                    if string.find(g.Name, "Golem", 1, true) then
                        local gHum = g:FindFirstChildOfClass("Humanoid")
                        if gHum and gHum.Health > 0 then
                            gHum.Health = 0
                        end
                    end
                end
            end
            if ph.CollectBones and not ph.IgnoreBones then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and string.find(obj.Name, "Bone", 1, true) and obj:FindFirstChild("TouchInterest") then
                        Engine.TweenTo(obj.CFrame)
                        break
                    end
                end
            end
            if ph.CollectEgg and not ph.IgnoreEggs then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and string.find(obj.Name, "DragonEgg", 1, true) then
                        Engine.TweenTo(obj.CFrame)
                        break
                    end
                end
            end
            if ph.CraftMagnet then
                invokeComm("CraftItem", "Craft", "Volcanic Magnet")
            end

            if kit.Find then
                Engine.TeleportToIslandEvent("Kitsune Island")
            end
            if kit.CollectEmber then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and string.find(obj.Name, "Ember", 1, true) then
                        Engine.TweenTo(obj.CFrame)
                        break
                    end
                end
            end
            if kit.TradeEmber then
                invokeComm("KitsuneStatuePray")
            end
            if kit.Statue then
                local statue = Workspace:FindFirstChild("KitsuneStatue")
                if statue then
                    Engine.TweenTo(statue:GetPivot())
                end
            end

            if mir.Find then
                Engine.TeleportToIslandEvent("Mirage Island")
            end
            if mir.Highest then
                local map = Workspace:FindFirstChild("Map")
                local mirage = map and map:FindFirstChild("MysticIsland")
                if mirage then
                    Engine.TweenTo(mirage:GetPivot() * CFrame.new(0, 120, 0))
                end
            end
            if mir.CollectBlueGear then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and string.find(obj.Name, "BlueGear", 1, true) then
                        Engine.TweenTo(obj.CFrame)
                        break
                    end
                end
            end

            if lev.TradeSpy then
                invokeComm("InfoLeviathan", "2")
            end
            if lev.FindGate then
                Engine.TeleportToIslandEvent("Frozen Dimension")
            end
            if lev.Kill and enemies then
                local levi = findNearestEnemy("Leviathan", 4000)
                if levi then
                    engageTarget(levi, false, 40)
                end
            end
            if heart.Shoot then
                invokeComm("LeviathanHeart", "Shoot")
            end
            if heart.IgniteTorches then
                invokeComm("DragonDojo", "IgniteTorch")
            end
        end)
    end
end)

task.spawn(function()
    while Engine.Running do
        task.wait(0.35)
        pcall(function()
            local race = _G.KuroRace
            local reroll = race.Reroll or {}
            local prog = race.Progression or {}
            local awk = race.Awakening or {}

            if reroll.Auto and reroll.Target then
                local data = LP:FindFirstChild("Data")
                local raceVal = data and data:FindFirstChild("Race")
                if raceVal and tostring(raceVal.Value) ~= reroll.Target then
                    invokeComm("BlackbeardReward", "Reroll", "2")
                end
            end

            if prog.AutoV2 then
                local flowers = { "Flower1", "Flower2", "Flower3" }
                for _, fName in ipairs(flowers) do
                    local fl = Workspace:FindFirstChild(fName)
                    if fl and fl:IsA("BasePart") and not hasToolNamed(fName) then
                        Engine.TweenTo(fl.CFrame)
                        break
                    end
                end
                invokeComm("Alchemist", "1")
                invokeComm("Alchemist", "2")
            end

            if prog.AutoV3 then
                invokeComm("Wenlocktoad", "1")
                invokeComm("Wenlocktoad", "2")
            end

            if prog.AutoPullLever then
                Engine.TweenTo(CFrame.new(28575, 14936, 72))
            end

            if awk.AutoTrial then
                local mob = findNearestEnemy(nil, 600)
                if mob then
                    engageTarget(mob, false, 20)
                else
                    Engine.TeleportToTrialDoor()
                end
            end

            if awk.AutoTrialKill then
                local hrp = getRoot()
                if hrp then
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LP and plr.Character then
                            local pRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                            local pHum = plr.Character:FindFirstChildOfClass("Humanoid")
                            if pRoot and pHum and pHum.Health > 0 and (hrp.Position - pRoot.Position).Magnitude <= 500 then
                                equipCategory(_G.KuroSettings.Combat.SelectWeapon or "Melee")
                                Engine.TweenTo(pRoot.CFrame * CFrame.new(0, 6, 0))
                                Engine.IsAttacking = true
                                task.spawn(castSkills)
                                break
                            end
                        end
                    end
                end
            end

            if awk.AutoTrain then
                _G.KuroSettings.Buffs.AutoRaceV4 = true
                local mob = findNearestEnemy(nil, 1200)
                if mob then
                    engageTarget(mob, false, 20)
                end
            end

            if awk.AutoBuyGear then
                invokeComm("UpgradeRace", "Buy")
            end
        end)
    end
end)

task.spawn(function()
    while Engine.Running do
        task.wait(0.5)
        pcall(function()
            local fruit = _G.KuroFruit

            if fruit.AutoRandom then
                invokeComm("Cousin", "Buy")
            end

            if fruit.AutoStore then
                local containers = { LP:FindFirstChild("Backpack"), LP.Character }
                for _, box in ipairs(containers) do
                    if box then
                        for _, item in ipairs(box:GetChildren()) do
                            if item:IsA("Tool") and string.find(item.Name, "Fruit", 1, true) then
                                local original = item:GetAttribute("OriginalName") or item.Name
                                local stored = invokeComm("StoreFruit", original, item)
                                if not stored and fruit.AutoDrop then
                                    item.Parent = Workspace
                                end
                            end
                        end
                    end
                end
            end

            if fruit.AutoEat and fruit.SniperTarget then
                local shortName = string.split(fruit.SniperTarget, "-")[1]
                local containers = { LP:FindFirstChild("Backpack"), LP.Character }
                for _, box in ipairs(containers) do
                    if box then
                        for _, item in ipairs(box:GetChildren()) do
                            if item:IsA("Tool") and string.find(item.Name, shortName, 1, true) then
                                local hum = getHumanoid()
                                if hum then
                                    hum:EquipTool(item)
                                    task.wait(0.2)
                                    item:Activate()
                                end
                            end
                        end
                    end
                end
            end

            local foundSpawned = false
            for _, obj in ipairs(Workspace:GetChildren()) do
                if string.find(obj.Name, "Fruit", 1, true) then
                    local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                    if handle then
                        foundSpawned = true
                        if fruit.FruitESP and not handle:FindFirstChild("KuroFruitESP") then
                            local bb = Instance.new("BillboardGui")
                            bb.Name = "KuroFruitESP"
                            bb.Size = UDim2.fromOffset(120, 30)
                            bb.AlwaysOnTop = true
                            bb.Parent = handle
                            local lbl = Instance.new("TextLabel")
                            lbl.Size = UDim2.fromScale(1, 1)
                            lbl.BackgroundTransparency = 1
                            lbl.TextColor3 = Color3.fromRGB(255, 220, 80)
                            lbl.Font = Enum.Font.GothamBold
                            lbl.TextSize = 12
                            lbl.Text = obj.Name
                            lbl.Parent = bb
                        end
                        local hrp = getRoot()
                        if hrp then
                            if fruit.AutoBring then
                                handle.CFrame = hrp.CFrame
                            elseif fruit.AutoCollect then
                                Engine.TweenTo(handle.CFrame)
                            end
                        end
                    end
                end
            end

            if fruit.HopSpawnedFruit and not foundSpawned then
                Engine.ServerHop()
                task.wait(3)
            end

            if fruit.AutoBuySniper and fruit.SniperTarget then
                invokeComm("PurchaseRawFruit", fruit.SniperTarget, false)
                if fruit.CheckMirageStock then
                    invokeComm("PurchaseRawFruit", fruit.SniperTarget, true)
                end
            end

            if fruit.AutoUnstoreRaid then
                unstoreCheapFruit()
            end
        end)
    end
end)

task.spawn(function()
    while Engine.Running do
        task.wait(0.35)
        pcall(function()
            local items = _G.KuroItems
            local qAuto = _G.KuroQuests
            local pvp = _G.KuroPvp

            if items.AutoSwordDealer then
                invokeComm("LegendarySwordDealer", "1")
                invokeComm("LegendarySwordDealer", "2")
                invokeComm("LegendarySwordDealer", "3")
            end
            if items.AutoHakiDealer then
                invokeComm("ColorsDealer", "1")
                invokeComm("ColorsDealer", "2")
            end
            if items.AutoPaleScarf then
                local cp = findNearestEnemy("Cake Prince", 4000)
                if cp then engageTarget(cp, false, 30) end
            end
            if items.AutoDarkCoat then
                local db = findNearestEnemy("Darkbeard", 4000)
                if db then engageTarget(db, false, 28) end
            end
            if items.AutoValkyrie then
                local indra = findNearestEnemy("rip_indra True Form", 4000)
                if indra then engageTarget(indra, false, 30) end
            end

            if items.AutoCraft and items.SelectedCraft then
                invokeComm("CraftItem", "Craft", items.SelectedCraft)
            end
            if items.AutoUpgrade and items.SelectedUpgrade then
                invokeComm("Blacksmith", "Upgrade", items.SelectedUpgrade)
            end

            if qAuto.AutoSaber then
                local saberExpert = findNearestEnemy("Saber Expert", 2000)
                if saberExpert then engageTarget(saberExpert, false, 20) end
            end
            if qAuto.AutoPole then
                local tg = findNearestEnemy("Thunder God", 2000)
                if tg then engageTarget(tg, false, 20) end
            end
            if qAuto.AutoBartilo then
                local jeremy = findNearestEnemy("Jeremy", 2000)
                if jeremy then
                    engageTarget(jeremy, false, 20)
                else
                    invokeComm("BartiloQuestProgress", "Bartilo")
                end
            end
            if qAuto.AutoColosseum then
                invokeComm("ColosseumQuest")
            end
            if qAuto.AutoSecondSea then
                local iceAdm = findNearestEnemy("Ice Admiral", 2000)
                if iceAdm then
                    engageTarget(iceAdm, false, 20)
                else
                    invokeComm("DressrosaQuestProgress", "Dressrosa")
                end
            end
            if qAuto.AutoThirdSea then
                local rip = findNearestEnemy("rip_indra", 2000)
                if rip then
                    engageTarget(rip, false, 20)
                else
                    invokeComm("ZQuestProgress", "Check")
                end
            end
            if qAuto.AutoYama then
                invokeComm("EliteHunter", "Progress")
                local elite = findMobFromList(EliteMobs)
                if elite then engageTarget(elite, false, 20) end
            end
            if qAuto.AutoTushita then
                local longma = findNearestEnemy("Longma", 3000)
                if longma then engageTarget(longma, false, 20) end
            end
            if qAuto.AutoCDK then
                invokeComm("CDKQuest", "Progress", "Good")
                invokeComm("CDKQuest", "Progress", "Evil")
            end
            if qAuto.AutoSoulGuitar then
                invokeComm("soulGuitarBuy", true)
            end
            if qAuto.AutoGodhuman then
                invokeComm("BuyGodhuman")
            end
            if qAuto.AutoRainbowHaki then
                invokeComm("HornedMan", "Bet")
            end
            if qAuto.AutoDojoBelt then
                invokeComm("DojoTrainer", "Claim")
            end

            if pvp.TargetPlayer and pvp.TargetPlayer ~= "" then
                local targetPlr = Players:FindFirstChild(pvp.TargetPlayer)
                local tChar = targetPlr and targetPlr.Character
                local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
                local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")

                if pvp.Spectate and tHum then
                    Workspace.CurrentCamera.CameraSubject = tHum
                end

                if pvp.TweenTarget and tRoot and tHum and tHum.Health > 0 then
                    if isLowHP(true, pvp.EscapeHP) then
                        local hrp = getRoot()
                        if hrp then
                            Engine.TweenTo(CFrame.new(hrp.Position.X, hrp.Position.Y + 180, hrp.Position.Z))
                        end
                    else
                        equipCategory(_G.KuroSettings.Combat.SelectWeapon or "Melee")
                        Engine.TweenTo(tRoot.CFrame * CFrame.new(0, 6, 0))
                        Engine.IsAttacking = true
                        task.spawn(castSkills)
                    end
                end
            end
        end)
    end
end)

function Engine.Destroy()
    Engine.Running = false
    Engine.StopTween()
    for _, conn in ipairs(Engine.Connections) do
        if conn.Connected then
            conn:Disconnect()
        end
    end
    table.clear(Engine.Connections)
end

_G.KuroScripts = Engine
return Engine