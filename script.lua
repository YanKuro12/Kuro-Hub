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

local activeTween = nil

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

function Scripts.TweenTo(targetCFrame, speed)
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root or not targetCFrame then
        return
    end

    speed = speed or 300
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

function Scripts.SpamSkills()
    if not LP.Character then
        return
    end

    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0), Workspace.CurrentCamera.CFrame)
    end)

    local keys = { "Z", "X", "C", "V" }
    for _, key in ipairs(keys) do
        local keyCode = Enum.KeyCode[key]
        if keyCode then
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, keyCode, false, game)
                task.wait(0.04)
                VirtualInputManager:SendKeyEvent(false, keyCode, false, game)
            end)
        end
    end
end

task.spawn(function()
    while task.wait(1) do
        if _G.KuroAutoBuso and LP.Character and not LP.Character:FindFirstChild("HasBuso") then
            if CommF then
                pcall(function()
                    CommF:InvokeServer("Buso")
                end)
            end
        end
    end
end)

function Scripts.StartAutoFarm()
    task.spawn(function()
        while task.wait(0.15) do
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

                local questData = _G.KuroQuest
                local bestQuest = Scripts.GetBestQuest(questData)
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
                        Scripts.TweenTo(bestQuest.NPCFrame * CFrame.new(0, 3, 0))
                    end

                    Scripts.AcceptQuest(bestQuest.QuestName, bestQuest.QuestID)
                    task.wait(0.3)
                    return
                end

                local targetEnemy = Scripts.FindNearestEnemy(mobName)
                if targetEnemy and targetEnemy:FindFirstChild("HumanoidRootPart") then
                    local enemyRoot = targetEnemy.HumanoidRootPart
                    local attackPos = enemyRoot.CFrame * CFrame.new(0, 8, 0)
                    local dist = (root.Position - attackPos.Position).Magnitude

                    if dist > 20 then
                        Scripts.TweenTo(attackPos)
                    else
                        Scripts.StopTween()
                        root.CFrame = attackPos
                        Scripts.SpamSkills()
                    end
                elseif bestQuest.CFrame then
                    -- Tunggu di area spawn musuh jika musuh belum muncul
                    Scripts.TweenTo(bestQuest.CFrame * CFrame.new(0, 15, 0))
                end
            end)
        end
    end)
end

Scripts.StartAutoFarm()

return Scripts
