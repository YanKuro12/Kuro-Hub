local Scripts = {}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
local CommF = Remotes and Remotes:WaitForChild("CommF_", 10)
local CommE = Remotes and Remotes:WaitForChild("CommE", 5)

local activeTween = nil
local lastKenTime = 0
local lastRaceTime = 0
local isCastingSkill = false

function Scripts.GetPlayerLevel()
    local data = LP:FindFirstChild("Data")
    if data and data:FindFirstChild("Level") then
        return data.Level.Value
    end
    return 1
end

function Scripts.GetCurrentSea()
    local placeId = game.PlaceId
    if placeId == 2753915549 then
        return 1
    elseif placeId == 4442272183 then
        return 2
    elseif placeId == 7449423635 then
        return 3
    end
    return 1
end

function Scripts.GetBestQuest(QuestData)
    if not QuestData then
        return nil
    end

    local playerLevel = Scripts.GetPlayerLevel()
    local currentSea = Scripts.GetCurrentSea()
    local seaData = QuestData["Sea" .. tostring(currentSea)]

    if not seaData then
        return nil
    end

    local bestQuest = nil
    local closestDiff = math.huge

    for _, data in pairs(seaData) do
        if data.LevelReq and playerLevel >= data.LevelReq then
            local diff = playerLevel - data.LevelReq
            if diff < closestDiff then
                closestDiff = diff
                bestQuest = data
            end
        end
    end

    return bestQuest
end

function Scripts.HasActiveQuest(expectedMobName)
    local pGui = LP:FindFirstChild("PlayerGui")
    local mainGui = pGui and pGui:FindFirstChild("Main")
    local questFrame = mainGui and mainGui:FindFirstChild("Quest")

    if not questFrame or not questFrame.Visible then
        return false
    end

    if expectedMobName then
        local container = questFrame:FindFirstChild("Container")
        local questTitle = container and container:FindFirstChild("QuestTitle")
        local titleLabel = questTitle and questTitle:FindFirstChild("Title")
        if titleLabel and titleLabel:IsA("TextLabel") then
            return string.find(titleLabel.Text, expectedMobName, 1, true) ~= nil
        end
    end

    return true
end

function Scripts.AcceptQuest(questName, questID)
    if CommF and questName and questID then
        pcall(function()
            CommF:InvokeServer("StartQuest", questName, questID)
        end)
    end
end

function Scripts.EquipWeapon(weaponCategory)
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local backpack = LP:FindFirstChild("Backpack")
    if not char or not hum or not backpack then
        return
    end

    weaponCategory = weaponCategory or "Melee"

    local equipped = char:FindFirstChildOfClass("Tool")
    if equipped and equipped.ToolTip == weaponCategory then
        return
    end

    for _, tool in ipairs(backpack:GetChildren()) do
        if tool:IsA("Tool") and tool.ToolTip == weaponCategory then
            hum:EquipTool(tool)
            return
        end
    end
end

function Scripts.TweenTo(targetCFrame, speed)
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root or not targetCFrame then
        return
    end

    speed = speed or _G.KuroTweenSpeed or 300
    local distance = (root.Position - targetCFrame.Position).Magnitude

    if distance <= 15 then
        if activeTween then
            activeTween:Cancel()
            activeTween = nil
        end
        root.CFrame = targetCFrame
        return
    end

    if activeTween then
        activeTween:Cancel()
    end

    local duration = distance / speed
    activeTween = TweenService:Create(
        root,
        TweenInfo.new(duration, Enum.EasingStyle.Linear),
        { CFrame = targetCFrame }
    )
    activeTween:Play()
end

function Scripts.StopTween()
    if activeTween then
        activeTween:Cancel()
        activeTween = nil
    end
end

function Scripts.FindNearestEnemy(mobName)
    local enemies = Workspace:FindFirstChild("Enemies")
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not enemies or not root then
        return nil
    end

    local nearest = nil
    local shortestDist = math.huge

    for _, enemy in ipairs(enemies:GetChildren()) do
        local eHum = enemy:FindFirstChildOfClass("Humanoid")
        local eRoot = enemy:FindFirstChild("HumanoidRootPart")
        if eHum and eRoot and eHum.Health > 0 then
            if not mobName or string.find(enemy.Name, mobName, 1, true) then
                local dist = (root.Position - eRoot.Position).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    nearest = enemy
                end
            end
        end
    end

    return nearest
end

function Scripts.BringMobs(mobName, primaryTarget)
    local enemies = Workspace:FindFirstChild("Enemies")
    local targetRoot = primaryTarget and primaryTarget:FindFirstChild("HumanoidRootPart")
    if not enemies or not targetRoot then
        return
    end

    local anchorCFrame = targetRoot.CFrame

    for _, enemy in ipairs(enemies:GetChildren()) do
        if enemy ~= primaryTarget and (not mobName or string.find(enemy.Name, mobName, 1, true)) then
            local eHum = enemy:FindFirstChildOfClass("Humanoid")
            local eRoot = enemy:FindFirstChild("HumanoidRootPart")
            if eHum and eRoot and eHum.Health > 0 then
                local dist = (anchorCFrame.Position - eRoot.Position).Magnitude
                if dist <= 250 then
                    eRoot.CanCollide = false
                    eRoot.CFrame = anchorCFrame
                end
            end
        end
    end
end

-- Serangan Basic Attack (M1)
function Scripts.DoBasicAttack()
    local char = LP.Character
    if not char then
        return
    end

    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function()
            tool:Activate()
        end)
    end

    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0), Workspace.CurrentCamera.CFrame)
    end)
end

-- Skill Opsional (Hanya untuk Non-Melee)
function Scripts.UseSkills()
    if isCastingSkill or not LP.Character then
        return
    end

    isCastingSkill = true
    task.spawn(function()
        local keys = { "Z", "X", "C", "V" }
        local holdTable = _G.KuroHold or {}

        for _, key in ipairs(keys) do
            if not _G.KuroAutoFarm or not _G.KuroUseSkills or _G.KuroSelectWeapon == "Melee" then
                break
            end

            local keyCode = Enum.KeyCode[key]
            local holdDuration = tonumber(holdTable[key]) or 0

            if keyCode then
                pcall(function()
                    VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
                    task.wait(math.max(0.05, holdDuration))
                    VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
                end)
                task.wait(0.08)
            end
        end

        isCastingSkill = false
    end)
end

task.spawn(function()
    while task.wait(0.8) do
        pcall(function()
            local char = LP.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not char or not hum or hum.Health <= 0 then
                return
            end

            if _G.KuroAutoBuso and not char:FindFirstChild("HasBuso") and CommF then
                CommF:InvokeServer("Buso")
            end

            if _G.KuroAutoKen and not char:FindFirstChild("KenActive") then
                if tick() - lastKenTime >= 4 then
                    lastKenTime = tick()
                    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                    task.wait(0.05)
                    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                end
            end

            if _G.KuroAutoFarm and tick() - lastRaceTime >= 5 then
                if _G.KuroAutoRaceV3 and CommE then
                    lastRaceTime = tick()
                    CommE:FireServer("ActivateAbility")
                end

                if _G.KuroAutoRaceV4 then
                    local awakening = char:FindFirstChild("RaceEnergy")
                    if awakening and awakening:IsA("NumberValue") and awakening.Value >= 1 then
                        lastRaceTime = tick()
                        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
                        task.wait(0.05)
                        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
                    end
                end
            end
        end)
    end
end)

function Scripts.StartAutoFarm()
    task.spawn(function()
        while task.wait(0.12) do
            if not _G.KuroAutoFarm then
                Scripts.StopTween()
                continue
            end

            pcall(function()
                local char = LP.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not root or not hum or hum.Health <= 0 then
                    Scripts.StopTween()
                    return
                end

                local bestQuest = Scripts.GetBestQuest(_G.KuroQuest)
                if not bestQuest then
                    return
                end

                local mobName = bestQuest.MobName or bestQuest.Enemy or bestQuest.Target

                if _G.KuroAcceptQuest and not Scripts.HasActiveQuest(mobName) then
                    if Scripts.HasActiveQuest() and CommF then
                        CommF:InvokeServer("AbandonQuest")
                        task.wait(0.2)
                    end

                    if bestQuest.NPCFrame then
                        Scripts.TweenTo(bestQuest.NPCFrame * CFrame.new(0, 3, 0), _G.KuroTweenSpeed)
                    end

                    Scripts.AcceptQuest(bestQuest.QuestName, bestQuest.QuestID)
                    task.wait(0.3)
                    return
                end

                local targetEnemy = Scripts.FindNearestEnemy(mobName)
                if targetEnemy and targetEnemy:FindFirstChild("HumanoidRootPart") then
                    local weaponType = _G.KuroSelectWeapon or "Melee"

                    if _G.KuroAutoEquip then
                        Scripts.EquipWeapon(weaponType)
                    end

                    if _G.KuroBringMob then
                        Scripts.BringMobs(mobName, targetEnemy)
                    end

                    local enemyRoot = targetEnemy.HumanoidRootPart
                    local dx = _G.KuroDistX or 0
                    local dy = _G.KuroDistY or 10
                    local dz = _G.KuroDistZ or 0

                    local desiredPos = enemyRoot.Position + Vector3.new(dx, dy, dz)
                    local attackCFrame = (dx == 0 and dy == 0 and dz == 0)
                        and enemyRoot.CFrame
                        or CFrame.lookAt(desiredPos, enemyRoot.Position)

                    local dist = (root.Position - desiredPos).Magnitude

                    if dist > 20 then
                        Scripts.TweenTo(attackCFrame, _G.KuroTweenSpeed)
                    else
                        Scripts.StopTween()
                        root.CFrame = attackCFrame

                        if weaponType == "Melee" or _G.KuroBasicAttack then
                            Scripts.DoBasicAttack()
                        end

                        -- Skill hanya dipakai jika Non-Melee & toggle Use Skills menyala
                        if weaponType ~= "Melee" and _G.KuroUseSkills then
                            Scripts.UseSkills()
                        end
                    end
                elseif bestQuest.CFrame then
                    Scripts.TweenTo(bestQuest.CFrame * CFrame.new(0, 15, 0), _G.KuroTweenSpeed)
                end
            end)
        end
    end)
end

Scripts.StartAutoFarm()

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


local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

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
                    Scripts.TweenTo(targetCF * CFrame.new(0, 3, 3), _G.KuroTweenSpeed)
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

_G.KuroScripts = Scripts


return Scripts
