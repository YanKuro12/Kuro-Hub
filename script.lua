local Scripts = {}
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")

local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
local CommF = Remotes and Remotes:WaitForChild("CommF_", 10)

function Scripts.GetPlayerLevel()
    local data = LP:FindFirstChild("Data")
    if data and data:FindFirstChild("Level") then
        return data.Level.Value
    end
    return 1
end

function Scripts.GetCurrentSea()
    local placeId = game.PlaceId
    if placeId == 2753915549 or placeId == 4442272183 then
        return 1
    elseif placeId == 7449423635 or placeId == 85211729168715 then
        return 2
    else
        return 3
    end
end

function Scripts.GetBestQuest(QuestData)
    local playerLevel = Scripts.GetPlayerLevel()
    local currentSea = Scripts.GetCurrentSea()
    local seaData = nil
    
    if currentSea == 1 then seaData = QuestData.Sea1
    elseif currentSea == 2 then seaData = QuestData.Sea2
    else seaData = QuestData.Sea3 end
    
    if not seaData then return nil end
    
    local bestQuest = nil
    local closestDiff = math.huge
    
    for name, data in pairs(seaData) do
        if playerLevel >= data.LevelReq then
            local diff = playerLevel - data.LevelReq
            if diff < closestDiff then
                closestDiff = diff
                bestQuest = data
            end
        end
    end
    
    return bestQuest
end

function Scripts.AcceptQuest(questName, questID)
    if CommF then
        local args = { [1] = "StartQuest", [2] = questName, [3] = questID }
        pcall(function() CommF:InvokeServer(unpack(args)) end)
    end
end

function Scripts.TeleportTo(cframe)
    if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
        LP.Character.HumanoidRootPart.CFrame = cframe
    end
end

function Scripts.SpamSkills()
    if not LP.Character then return end
    
    VirtualUser:CaptureController()
    VirtualUser:ClickButton1(Vector2.new(0, 0), Workspace.CurrentCamera.CFrame)
    
    local keys = {"Z", "X", "C", "V"}
    for _, key in ipairs(keys) do
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, key, false, game)
            task.wait(0.05)
            VirtualInputManager:SendKeyEvent(false, key, false, game)
        end)
    end
end

function Scripts.AutoFarm(QuestData, currentQuestName)
    task.spawn(function()
        while _G.KuroAutoFarm do
            local bestQuest = Scripts.GetBestQuest(QuestData)
            
            if bestQuest then
                if currentQuestName ~= bestQuest.QuestName then
                    Scripts.AcceptQuest(bestQuest.QuestName, bestQuest.QuestID)
                    currentQuestName = bestQuest.QuestName
                end
                
                if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                    local targetPos = bestQuest.CFrame
                    local distance = (LP.Character.HumanoidRootPart.Position - targetPos.Position).Magnitude
                    
                    if distance > 50 then
                        Scripts.TeleportTo(targetPos * CFrame.new(0, 5, 0))
                    else
                        Scripts.SpamSkills()
                    end
                end
            end
            task.wait(0.1)
        end
    end)
end

return Scripts