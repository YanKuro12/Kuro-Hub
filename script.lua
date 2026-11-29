local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

local LP = Players.LocalPlayer
local Scripts = {}

_G.KuroHovering = false
_G.KuroFarmHeight = 18
_G.KuroTweenSpeed = 300
_G.KuroSelectedIslandEvent = "Mirage Island"
_G.KuroAutoIslandEvent = false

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

function Scripts.GetCurrentSea()
    local id = game.PlaceId
    if id == 2753915549 then
        return 1
    elseif id == 4442272183 then
        return 2
    elseif id == 7449423635 then
        return 3
    end
    return 1
end

RunService.Stepped:Connect(function()
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end

    local bv = root:FindFirstChild("KuroFlyBV")
    local bg = root:FindFirstChild("KuroFlyBG")

    if _G.KuroHovering then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end

        hum.PlatformStand = true

        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.Name = "KuroFlyBV"
            bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bv.Velocity = Vector3.zero
            bv.Parent = root
        end

        if not bg then
            bg = Instance.new("BodyGyro")
            bg.Name = "KuroFlyBG"
            bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
            bg.P = 9e4
            bg.CFrame = root.CFrame
            bg.Parent = root
        else
            bg.CFrame = root.CFrame
        end

        if root.Position.Y < 15 then
            root.CFrame = CFrame.new(root.Position.X, 20, root.Position.Z) * root.CFrame.Rotation
        end
    else
        hum.PlatformStand = false
        if bv then bv:Destroy() end
        if bg then bg:Destroy() end
    end
end)

function Scripts.GetFarmCFrame(targetRoot)
    local height = _G.KuroFarmHeight or 18
    return targetRoot.CFrame * CFrame.new(0, height, 0) * CFrame.Angles(math.rad(-90), 0, 0)
end

function Scripts.TweenTo(targetCF, speed)
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    _G.KuroHovering = true
    local moveSpeed = speed or _G.KuroTweenSpeed or 300
    local safeY = math.max(targetCF.Position.Y, 18)
    local destCF = CFrame.new(targetCF.Position.X, safeY, targetCF.Position.Z) * targetCF.Rotation

    local flatDist = (Vector3.new(destCF.X, 0, destCF.Z) - Vector3.new(root.Position.X, 0, root.Position.Z)).Magnitude
    if flatDist > 250 then
        destCF = CFrame.new(destCF.X, math.max(safeY, 180), destCF.Z) * destCF.Rotation
    end

    local dist = (destCF.Position - root.Position).Magnitude
    if dist <= 12 then
        if Scripts.ActiveTween then Scripts.ActiveTween:Cancel() end
        root.CFrame = CFrame.new(targetCF.Position.X, safeY, targetCF.Position.Z) * targetCF.Rotation
        return
    end

    if Scripts.ActiveTween then Scripts.ActiveTween:Cancel() end
    local info = TweenInfo.new(dist / moveSpeed, Enum.EasingStyle.Linear)
    Scripts.ActiveTween = TweenService:Create(root, info, { CFrame = destCF })
    Scripts.ActiveTween:Play()
end

function Scripts.StopTween()
    _G.KuroHovering = false
    if Scripts.ActiveTween then
        Scripts.ActiveTween:Cancel()
        Scripts.ActiveTween = nil
    end
end

Scripts.Islands = {
    [1] = {
        ["Starter Island (Pirate)"] = CFrame.new(1071, 16, 1426),
        ["Starter Island (Marine)"] = CFrame.new(-2573, 7, 2046),
        ["Jungle"] = CFrame.new(-1249, 11, 341),
        ["Pirate Village"] = CFrame.new(-1122, 4, 3855),
        ["Desert"] = CFrame.new(1094, 6, 4192),
        ["Middle Town"] = CFrame.new(-655, 7, 1436),
        ["Frozen Village"] = CFrame.new(1198, 27, -1211),
        ["Marineford"] = CFrame.new(-4505, 20, 4260),
        ["Skylands"] = CFrame.new(-4970, 717, -2622),
        ["Prison"] = CFrame.new(4854, 5, 740),
        ["Colosseum"] = CFrame.new(-1428, 7, -3014),
        ["Magma Village"] = CFrame.new(-5231, 8, 8467),
        ["Underwater City"] = CFrame.new(61163, 11, 1819),
        ["Fountain City"] = CFrame.new(5132, 4, 4037)
    },
    [2] = {
        ["Kingdom of Rose"] = CFrame.new(-387, 73, 17),
        ["Cafe"] = CFrame.new(-380, 77, 255),
        ["Green Zone"] = CFrame.new(-2448, 73, -3210),
        ["Graveyard"] = CFrame.new(-5411, 48, -721),
        ["Snow Mountain"] = CFrame.new(609, 401, -5372),
        ["Hot and Cold"] = CFrame.new(-6026, 15, -5071),
        ["Cursed Ship"] = CFrame.new(923, 125, 32885),
        ["Ice Castle"] = CFrame.new(5400, 28, -6236),
        ["Forgotten Island"] = CFrame.new(-3043, 238, -10191)
    },
    [3] = {
        ["Port Town"] = CFrame.new(-290, 6, 5343),
        ["Hydra Island"] = CFrame.new(5228, 604, 345),
        ["Great Tree"] = CFrame.new(2681, 1682, -7190),
        ["Floating Turtle"] = CFrame.new(-13274, 332, -7769),
        ["Castle on the Sea"] = CFrame.new(-5074, 314, -3150),
        ["Haunted Castle"] = CFrame.new(-9515, 142, 5535),
        ["Sea of Treats"] = CFrame.new(-2021, 38, -12028),
        ["Tiki Outpost"] = CFrame.new(-16218, 9, 445)
    }
}

function Scripts.TeleportToIsland(islandName)
    local sea = Scripts.GetCurrentSea()
    local target = Scripts.Islands[sea] and Scripts.Islands[sea][islandName]
    if target then
        Scripts.TweenTo(target, _G.KuroTweenSpeed)
    end
end

function Scripts.TeleportToNPC(npcName)
    if not npcName or npcName == "" then return end
    local folders = { Workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }
    for _, folder in ipairs(folders) do
        if folder then
            for _, npc in ipairs(folder:GetChildren()) do
                if string.find(string.lower(npc.Name), string.lower(npcName), 1, true) then
                    local root = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
                    local targetCF = root and root.CFrame or npc:GetPivot()
                    Scripts.TweenTo(targetCF * CFrame.new(0, 5, 3), _G.KuroTweenSpeed)
                    return
                end
            end
        end
    end
end

function Scripts.RejoinServer()
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
end

function Scripts.ServerHop()
    pcall(function()
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        local response = HttpService:JSONDecode(game:HttpGet(url))
        if response and response.data then
            for _, server in ipairs(response.data) do
                if server.id ~= game.JobId and tonumber(server.playing) < tonumber(server.maxPlayers) then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, LP)
                    break
                end
            end
        end
    end)
end

function Scripts.JoinByJobId(jobId)
    local cleanId = string.gsub(tostring(jobId or ""), "%s+", "")
    if cleanId ~= "" then
        TeleportService:TeleportToPlaceInstance(game.PlaceId, cleanId, LP)
    end
end

Scripts.IslandEvents = {
    ["Mirage Island"] = { loc = "Mirage Island", map = "MysticIsland", yOffset = 180 },
    ["Kitsune Island"] = { loc = "Kitsune Island", map = "KitsuneIsland", yOffset = 100 },
    ["Prehistoric Island"] = { loc = "Prehistoric Island", map = "PrehistoricIsland", yOffset = 120 },
    ["Frozen Dimension"] = { loc = "Frozen Dimension", map = "FrozenDimension", yOffset = 100 }
}

function Scripts.GetIslandEventCFrame(eventName)
    local info = Scripts.IslandEvents[eventName]
    if not info then return nil end

    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
    local locObj = locations and locations:FindFirstChild(info.loc)
    if locObj and locObj:IsA("BasePart") then
        return locObj.CFrame + Vector3.new(0, info.yOffset, 0)
    end

    local map = Workspace:FindFirstChild("Map")
    local mapObj = map and map:FindFirstChild(info.map)
    if mapObj then
        local pivot = mapObj:IsA("Model") and mapObj:GetPivot() or mapObj.CFrame
        return pivot + Vector3.new(0, info.yOffset, 0)
    end

    return nil
end

function Scripts.TeleportToIslandEvent(eventName)
    local targetCF = Scripts.GetIslandEventCFrame(eventName)
    if targetCF then
        Scripts.TweenTo(targetCF, _G.KuroTweenSpeed)
        return true
    end
    return false
end

task.spawn(function()
    while task.wait(1.5) do
        if _G.KuroAutoIslandEvent and _G.KuroSelectedIslandEvent then
            pcall(function()
                Scripts.TeleportToIslandEvent(_G.KuroSelectedIslandEvent)
            end)
        end
    end
end)

local function hasItem(itemName)
    local bp = LP:FindFirstChild("Backpack")
    local char = LP.Character
    return (bp and bp:FindFirstChild(itemName)) or (char and char:FindFirstChild(itemName))
end

local function isNearCrater(island, pos)
    if not _G.KuroPH.AvoidCrater or not island then return false end
    for _, obj in ipairs(island:GetDescendants()) do
        if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "lava") then
            if (obj.Position - pos).Magnitude < 35 then return true end
        end
    end
    return false
end

local function moveAndHit(island, targetPart)
    local targetCF = Scripts.GetFarmCFrame(targetPart)
    if isNearCrater(island, targetCF.Position) then
        targetCF = targetCF + Vector3.new(0, 25, 25)
    end
    Scripts.TweenTo(targetCF, _G.KuroTweenSpeed)
    local char = LP.Character
    if char and not char:FindFirstChildOfClass("Tool") then
        local tool = LP.Backpack:FindFirstChildOfClass("Tool")
        if tool then char.Humanoid:EquipTool(tool) end
    end
    VirtualUser:CaptureController()
    VirtualUser:Button1Down(Vector2.new(1280, 672))
end

task.spawn(function()
    while task.wait(0.35) do
        pcall(function()
            local ph = _G.KuroPH

            if ph.CraftMagnet and not hasItem("Volcanic Magnet") then
                local comm = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_")
                if comm then
                    comm:InvokeServer("CraftItem", "Craft", "Volcanic Magnet")
                end
            end

            local map = Workspace:FindFirstChild("Map")
            local island = map and map:FindFirstChild("PrehistoricIsland")
            if not island then return end

            if ph.FindPrehistoric then
                Scripts.TweenTo(island:GetPivot() + Vector3.new(0, 120, 0), _G.KuroTweenSpeed)
            end

            if ph.InstantKillGolem then
                local enemies = Workspace:FindFirstChild("Enemies")
                if enemies then
                    for _, mob in ipairs(enemies:GetChildren()) do
                        local hum = mob:FindFirstChildOfClass("Humanoid")
                        local root = mob:FindFirstChild("HumanoidRootPart")
                        if hum and root and hum.Health > 0 and string.find(string.lower(mob.Name), "golem") then
                            if sethiddenproperty then sethiddenproperty(LP, "SimulationRadius", math.huge) end
                            hum.Health = 0
                        end
                    end
                end
            end

            if ph.StartPrehistoric then
                for _, obj in ipairs(island:GetDescendants()) do
                    local lower = string.lower(obj.Name)
                    if string.find(lower, "relic") then
                        local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt and fireproximityprompt then fireproximityprompt(prompt) end
                    elseif obj:IsA("BasePart") and (string.find(lower, "crack") or string.find(lower, "flame")) and obj.Transparency < 1 then
                        moveAndHit(island, obj)
                        return
                    end
                end
            end

            local pendingLoot = false
            for _, obj in ipairs(Workspace:GetDescendants()) do
                local lower = string.lower(obj.Name)
                if ph.AutoCollectBones and not ph.IgnoreBones and string.find(lower, "bone") and obj:IsA("BasePart") then
                    pendingLoot = true
                    Scripts.TweenTo(obj.CFrame + Vector3.new(0, 18, 0), _G.KuroTweenSpeed)
                    if firetouchinterest and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                        firetouchinterest(LP.Character.HumanoidRootPart, obj, 0)
                        firetouchinterest(LP.Character.HumanoidRootPart, obj, 1)
                    end
                elseif ph.AutoCollectEgg and not ph.IgnoreEggs and string.find(lower, "egg") then
                    pendingLoot = true
                    local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                    if part then
                        Scripts.TweenTo(part.CFrame + Vector3.new(0, 18, 0), _G.KuroTweenSpeed)
                        local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt and fireproximityprompt then fireproximityprompt(prompt) end
                    end
                end
            end

            if ph.ResetAfter and not pendingLoot and (ph.AutoCollectBones or ph.AutoCollectEgg) then
                if LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") then
                    LP.Character.Humanoid.Health = 0
                    ph.ResetAfter = false
                end
            end
        end)
    end
end)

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

local segmentStartHP = {}

function Scripts.GetBoatNames()
    local names = { "Beast Hunter" }
    local boats = Workspace:FindFirstChild("Boats")
    if boats then
        for _, boat in ipairs(boats:GetChildren()) do
            if not table.find(names, boat.Name) then
                table.insert(names, boat.Name)
            end
        end
    end
    return names
end

local function equipAndSwing()
    local char = LP.Character
    if not char then return end
    if not char:FindFirstChildOfClass("Tool") then
        local tool = LP.Backpack:FindFirstChildOfClass("Tool")
        if tool then char.Humanoid:EquipTool(tool) end
    end
    VirtualUser:CaptureController()
    VirtualUser:Button1Down(Vector2.new(1280, 672))
end

local function getDestinationCFrame(destName)
    if destName == "Hydra" then
        return CFrame.new(5228, 25, 345)
    end
    return CFrame.new(-16218, 25, 445)
end

task.spawn(function()
    while task.wait(0.35) do
        pcall(function()
            local ev = _G.KuroEvents
            local map = Workspace:FindFirstChild("Map")

            if ev.TradeSpy then
                local comm = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_")
                if comm then
                    comm:InvokeServer("InfoLeviathan", "1")
                    comm:InvokeServer("InfoLeviathan", "2")
                end
            end

            local kitsune = map and map:FindFirstChild("KitsuneIsland")
            if kitsune then
                if ev.FindKitsune then
                    Scripts.TweenTo(kitsune:GetPivot() + Vector3.new(0, 100, 0), _G.KuroTweenSpeed)
                end
                if ev.TradeEmber or ev.KitsuneStatue then
                    for _, obj in ipairs(kitsune:GetDescendants()) do
                        local lower = string.lower(obj.Name)
                        if string.find(lower, "shrine") or string.find(lower, "statue") then
                            local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                            if part then
                                Scripts.TweenTo(part.CFrame + Vector3.new(0, 12, 0), _G.KuroTweenSpeed)
                                local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                                if prompt and fireproximityprompt then fireproximityprompt(prompt) end
                            end
                        end
                    end
                end
            end

            if ev.CollectEmber then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if string.find(string.lower(obj.Name), "ember") then
                        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            Scripts.TweenTo(part.CFrame + Vector3.new(0, 10, 0), _G.KuroTweenSpeed)
                            if firetouchinterest and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                                firetouchinterest(LP.Character.HumanoidRootPart, part, 0)
                                firetouchinterest(LP.Character.HumanoidRootPart, part, 1)
                            end
                        end
                    end
                end
            end

            local mirage = map and map:FindFirstChild("MysticIsland")
            if mirage then
                if ev.FindMirage then
                    Scripts.TweenTo(mirage:GetPivot() + Vector3.new(0, 180, 0), _G.KuroTweenSpeed)
                end
                if ev.MirageHighest then
                    local highestPart = nil
                    local maxY = -math.huge
                    for _, obj in ipairs(mirage:GetDescendants()) do
                        if obj:IsA("BasePart") and obj.Position.Y > maxY then
                            maxY = obj.Position.Y
                            highestPart = obj
                        end
                    end
                    if highestPart then
                        Scripts.TweenTo(highestPart.CFrame + Vector3.new(0, 12, 0), _G.KuroTweenSpeed)
                    end
                end
                if ev.CollectBlueGear then
                    for _, obj in ipairs(mirage:GetDescendants()) do
                        if string.find(string.lower(obj.Name), "gear") and obj:IsA("BasePart") and obj.Transparency < 1 then
                            Scripts.TweenTo(obj.CFrame + Vector3.new(0, 8, 0), _G.KuroTweenSpeed)
                            if firetouchinterest and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                                firetouchinterest(LP.Character.HumanoidRootPart, obj, 0)
                                firetouchinterest(LP.Character.HumanoidRootPart, obj, 1)
                            end
                            local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                            if prompt and fireproximityprompt then fireproximityprompt(prompt) end
                        end
                    end
                end
            end

            local frozen = map and map:FindFirstChild("FrozenDimension")
            if frozen and (ev.FindGate or ev.OpenGate) then
                for _, obj in ipairs(frozen:GetDescendants()) do
                    if string.find(string.lower(obj.Name), "gate") then
                        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                        if part then
                            if ev.FindGate then
                                Scripts.TweenTo(part.CFrame + Vector3.new(0, 20, 0), _G.KuroTweenSpeed)
                            end
                            if ev.OpenGate then
                                local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                                if prompt and fireproximityprompt then fireproximityprompt(prompt) end
                            end
                        end
                    end
                end
            end

            if ev.KillLeviathan then
                local enemies = Workspace:FindFirstChild("Enemies")
                if enemies then
                    for _, mob in ipairs(enemies:GetChildren()) do
                        local hum = mob:FindFirstChildOfClass("Humanoid")
                        local root = mob:FindFirstChild("HumanoidRootPart")
                        if hum and root and hum.Health > 0 and string.find(string.lower(mob.Name), "leviathan") then
                            if ev.SpreadDamage then
                                segmentStartHP[mob] = segmentStartHP[mob] or hum.Health
                                if (segmentStartHP[mob] - hum.Health) < ev.DamagePerSegment then
                                    Scripts.TweenTo(Scripts.GetFarmCFrame(root), _G.KuroTweenSpeed)
                                    equipAndSwing()
                                    return
                                end
                            else
                                Scripts.TweenTo(Scripts.GetFarmCFrame(root), _G.KuroTweenSpeed)
                                equipAndSwing()
                                return
                            end
                        end
                    end
                end
            end

            if ev.IgniteTorches then
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if string.find(string.lower(obj.Name), "torch") then
                        local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt and prompt.Enabled and fireproximityprompt then
                            local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                            if part then Scripts.TweenTo(part.CFrame + Vector3.new(0, 10, 0), _G.KuroTweenSpeed) end
                            fireproximityprompt(prompt)
                        end
                    end
                end
            end

            if ev.ShootHeart or ev.DeliverHeart then
                local heart = Workspace:FindFirstChild("Leviathan Heart", true)
                local boats = Workspace:FindFirstChild("Boats")
                local myBoat = boats and boats:FindFirstChild(ev.SelectedBoat)
                if heart then
                    local heartPart = heart:IsA("BasePart") and heart or heart:FindFirstChildWhichIsA("BasePart", true)
                    if ev.ShootHeart and heartPart then
                        Scripts.TweenTo(heartPart.CFrame + Vector3.new(0, 20, 0), _G.KuroTweenSpeed)
                        local prompt = heart:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt and fireproximityprompt then fireproximityprompt(prompt) end
                    end
                    if ev.DeliverHeart and myBoat and myBoat.PrimaryPart then
                        local destCF = getDestinationCFrame(ev.HeartDest)
                        myBoat:PivotTo(myBoat:GetPivot():Lerp(destCF, 0.05))
                    end
                end
            end
        end)
    end
end)


_G.KuroScripts = Scripts
return Scripts