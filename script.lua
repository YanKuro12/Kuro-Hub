local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LP = Players.LocalPlayer

if _G.KuroScripts and _G.KuroScripts.Destroy then
    pcall(_G.KuroScripts.Destroy)
end

local Engine = {
    Running = true,
    ActiveTween = nil,
    IsFlying = false,
    Connections = {}
}

local SeaMap = {
    [2753915549] = 1,
    [4442272183] = 2,
    [7449423635] = 3,
    [85211729168715] = 3
}
local CurrentSea = SeaMap[game.PlaceId] or 1

local IslandCFrames = {
    [1] = {
        ["Starter Island (Pirate)"] = CFrame.new(1071, 16, 1426),
        ["Starter Island (Marine)"] = CFrame.new(-2573, 7, 2046),
        ["Jungle"] = CFrame.new(-1612, 37, 149),
        ["Pirate Village"] = CFrame.new(-1181, 5, 3803),
        ["Desert"] = CFrame.new(944, 21, 4373),
        ["Middle Town"] = CFrame.new(-655, 8, 1436),
        ["Frozen Village"] = CFrame.new(1198, 27, -1211),
        ["Marineford"] = CFrame.new(-4505, 21, 4260),
        ["Skylands"] = CFrame.new(-4869, 718, -2623),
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

addConnection(RunService.Stepped, function()
    if not Engine.Running then
        return
    end
    local char = LP.Character
    if not char then
        return
    end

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
    end
end)

function Engine.StopTween()
    Engine.IsFlying = false
    if Engine.ActiveTween then
        pcall(function()
            Engine.ActiveTween:Cancel()
        end)
        Engine.ActiveTween = nil
    end
    local hrp = getRoot()
    if hrp then
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
end

function Engine.TweenTo(targetCFrame, customSpeed)
    local hrp = getRoot()
    local hum = getHumanoid()
    if not hrp or not hum or hum.Health <= 0 or not targetCFrame then
        return
    end

    local distance = (hrp.Position - targetCFrame.Position).Magnitude
    if distance <= 12 then
        Engine.IsFlying = true
        hrp.CFrame = targetCFrame
        return
    end

    local speed = customSpeed or _G.KuroTweenSpeed or 300
    local duration = math.max(0.05, distance / speed)

    if Engine.ActiveTween then
        pcall(function()
            Engine.ActiveTween:Cancel()
        end)
    end

    Engine.IsFlying = true
    local tween = TweenService:Create(
        hrp,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        { CFrame = targetCFrame }
    )
    Engine.ActiveTween = tween
    tween:Play()
end

function Engine.GetIslands(sea)
    local list = {}
    local targetTable = IslandCFrames[sea or CurrentSea] or {}
    for name in pairs(targetTable) do
        table.insert(list, name)
    end
    table.sort(list)
    return list
end

function Engine.TeleportToIsland(islandName)
    local seaTable = IslandCFrames[CurrentSea]
    local targetCF = seaTable and seaTable[islandName]
    if not targetCF then
        return
    end

    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
    local locObj = locations and locations:FindFirstChild(islandName)

    if locObj and locObj:IsA("BasePart") then
        Engine.TweenTo(locObj.CFrame * CFrame.new(0, 25, 0))
        return
    end

    Engine.TweenTo(targetCF)
end

function Engine.TeleportToNPC(npcName)
    local wsNpcs = Workspace:FindFirstChild("NPCs")
    local rsNpcs = ReplicatedStorage:FindFirstChild("NPCs")
    local target = (wsNpcs and wsNpcs:FindFirstChild(npcName)) or (rsNpcs and rsNpcs:FindFirstChild(npcName))

    if target then
        local cf = target:GetPivot()
        Engine.TweenTo(cf * CFrame.new(0, 4, 4))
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

local function equipWeapon()
    if not _G.KuroAutoEquip then
        return
    end
    local char = LP.Character
    local hum = getHumanoid()
    local backpack = LP:FindFirstChild("Backpack")
    if not char or not hum or not backpack then
        return
    end

    local category = _G.KuroSelectWeapon or "Melee"
    local equipped = char:FindFirstChildOfClass("Tool")
    if equipped and equipped.ToolTip == category then
        return
    end

    for _, tool in ipairs(backpack:GetChildren()) do
        if tool:IsA("Tool") and tool.ToolTip == category then
            hum:EquipTool(tool)
            break
        end
    end
end

local lastBuffCheck = 0
local function maintainBuffs()
    if os.clock() - lastBuffCheck < 1.5 then
        return
    end
    lastBuffCheck = os.clock()

    local char = LP.Character
    if not char then
        return
    end

    if _G.KuroAutoBuso and not char:FindFirstChild("HasBuso") then
        invokeComm("Buso")
    end

    if _G.KuroAutoKen then
        fireCommE("Ken", true)
    end

    if _G.KuroAutoRaceV3 then
        fireCommE("ActivateAbility")
    end

    if _G.KuroAutoRaceV4 then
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

local function bringMobs(targetName, anchorCFrame)
    if not _G.KuroBringMob or not anchorCFrame then
        return
    end
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then
        return
    end

    for _, mob in ipairs(enemies:GetChildren()) do
        if mob.Name == targetName then
            local hum = mob:FindFirstChildOfClass("Humanoid")
            local hrp = mob:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 then
                if (hrp.Position - anchorCFrame.Position).Magnitude <= 250 then
                    hrp.CFrame = anchorCFrame
                    hrp.CanCollide = false
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hum.WalkSpeed = 0
                end
            end
        end
    end
end

local function castSkills()
    if not _G.KuroUseSkills then
        return
    end
    local keys = {
        { Key = Enum.KeyCode.Z, Hold = (_G.KuroHold and _G.KuroHold.Z) or 0 },
        { Key = Enum.KeyCode.X, Hold = (_G.KuroHold and _G.KuroHold.X) or 0 },
        { Key = Enum.KeyCode.C, Hold = (_G.KuroHold and _G.KuroHold.C) or 0 },
        { Key = Enum.KeyCode.V, Hold = (_G.KuroHold and _G.KuroHold.V) or 0 }
    }
    for _, item in ipairs(keys) do
        VirtualInputManager:SendKeyEvent(true, item.Key, false, game)
        if item.Hold > 0 then
            task.wait(item.Hold)
        end
        VirtualInputManager:SendKeyEvent(false, item.Key, false, game)
    end
end

local lastSwing = 0
local function performAttack()
    if not _G.KuroBasicAttack then
        return
    end
    if os.clock() - lastSwing < 0.12 then
        return
    end
    lastSwing = os.clock()

    local char = LP.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if tool then
        tool:Activate()
    end
end

local function findNearestEnemy(filterName, maxRange)
    local hrp = getRoot()
    local enemies = Workspace:FindFirstChild("Enemies")
    if not hrp or not enemies then
        return nil
    end

    local closest = nil
    local shortest = maxRange or math.huge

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

local function findBossTarget()
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then
        return nil
    end

    local awakenedList = { "rip_indra True Form", "Dough King", "Tyrant of the Skies" }

    for _, mob in ipairs(enemies:GetChildren()) do
        local hum = mob:FindFirstChildOfClass("Humanoid")
        local mRoot = mob:FindFirstChild("HumanoidRootPart")
        if hum and mRoot and hum.Health > 0 then
            if _G.KuroBoss.AutoAwakened and table.find(awakenedList, mob.Name) then
                return mob
            end
            if _G.KuroBoss.AutoAll and hum.MaxHealth >= 25000 then
                return mob
            end
            if _G.KuroBoss.AutoSelected then
                local sel = _G.KuroBoss.SelectedBoss
                if (sel == "All" and hum.MaxHealth >= 25000) or mob.Name == sel then
                    return mob
                end
            end
        end
    end

    return nil
end

local function engageTarget(target)
    local mRoot = target:FindFirstChild("HumanoidRootPart")
    local mHum = target:FindFirstChildOfClass("Humanoid")
    if not mRoot or not mHum or mHum.Health <= 0 then
        return
    end

    equipWeapon()
    maintainBuffs()

    local offset = CFrame.new(
        _G.KuroDistX or 0,
        _G.KuroDistY or 18,
        _G.KuroDistZ or 0
    )
    local hoverCF = mRoot.CFrame * offset

    Engine.TweenTo(hoverCF)
    bringMobs(target.Name, mRoot.CFrame)
    performAttack()

    if _G.KuroUseSkills then
        task.spawn(castSkills)
    end
end

task.spawn(function()
    while Engine.Running do
        task.wait(0.1)
        pcall(function()
            local farm = _G.KuroFarm
            local boss = _G.KuroBoss

            if boss.AutoSelected or boss.AutoAll or boss.AutoAwakened then
                local bTarget = findBossTarget()
                if bTarget then
                    engageTarget(bTarget)
                    return
                elseif boss.HopNoBoss and boss.AutoSelected then
                    Engine.ServerHop()
                    task.wait(3)
                    return
                end
            end

            if farm.AutoNearest then
                local nearest = findNearestEnemy(nil, 1500)
                if nearest then
                    engageTarget(nearest)
                    return
                end
            end

            if farm.AutoLevel and _G.KuroQuest and _G.KuroQuest.GetQuest then
                local data = LP:FindFirstChild("Data")
                local lvl = data and data:FindFirstChild("Level") and data.Level.Value or 1
                local qInfo = _G.KuroQuest.GetQuest(lvl)

                if qInfo then
                    local questGui = LP.PlayerGui:FindFirstChild("Main")
                    local questFrame = questGui and questGui:FindFirstChild("Quest")
                    local hasQuest = questFrame and questFrame.Visible

                    if farm.AcceptQuest and not hasQuest and qInfo.NpcPos then
                        Engine.TweenTo(qInfo.NpcPos)
                        local hrp = getRoot()
                        if hrp and (hrp.Position - qInfo.NpcPos.Position).Magnitude <= 15 then
                            invokeComm("StartQuest", qInfo.QuestName, qInfo.QuestLevel)
                        end
                    else
                        local mob = findNearestEnemy(qInfo.MobName)
                        if mob then
                            engageTarget(mob)
                        elseif qInfo.MobPos then
                            Engine.TweenTo(qInfo.MobPos * CFrame.new(0, _G.KuroDistY or 18, 0))
                        end
                    end
                end
                return
            end

            if _G.KuroAutoIslandEvent and _G.KuroSelectedIslandEvent then
                Engine.TeleportToIslandEvent(_G.KuroSelectedIslandEvent)
            end
        end)
    end
end)

task.spawn(function()
    while Engine.Running do
        task.wait(0.6)
        pcall(function()
            if _G.KuroFarm.AutoStats then
                local data = LP:FindFirstChild("Data")
                local pts = data and data:FindFirstChild("Points")
                if pts and pts.Value > 0 then
                    invokeComm("AddPoint", _G.KuroFarm.StatTarget or "Melee", 1)
                end
            end

            if _G.KuroFruit.AutoStore then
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
            end

            if _G.KuroFruit.AutoCollect or _G.KuroFruit.AutoBring then
                local hrp = getRoot()
                for _, obj in ipairs(Workspace:GetChildren()) do
                    if string.find(obj.Name, "Fruit", 1, true) then
                        local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                        if handle and hrp then
                            if _G.KuroFruit.AutoBring then
                                handle.CFrame = hrp.CFrame
                            elseif _G.KuroFruit.AutoCollect then
                                Engine.TweenTo(handle.CFrame)
                            end
                        end
                    end
                end
            end

            if _G.KuroFruit.AutoRandom then
                invokeComm("Cousin", "Buy")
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