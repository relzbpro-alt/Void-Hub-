-- Configuration Settings
local Config = {
    FarmEnabled = true,
    AttackDistance = 5, -- Distance to stand from the enemy while attacking
    WeaponName = "Combat" -- Change to "Superhuman", "Cursed Dual Katana", etc.
}

-- Essential Services
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local TweenService = game:GetService("TweenService")

-- Function to safely move the player to a position using Tweens (avoids anti-cheat kicks)
local function teleportTo(targetCFrame, speed)
    local character = LocalPlayer.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    local distance = (rootPart.Position - targetCFrame.p).Magnitude
    local duration = distance / speed
    
    local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
    local tween = TweenService:Create(rootPart, {CFrame = targetCFrame}, tweenInfo)
    tween:Play()
    tween.Completed:Wait()
end

-- Function to automatically grab the correct quest
local function takeQuest(questNpcName, questName)
    local npc = workspace.NPCs:FindFirstChild(questNpcName) -- Adjust path based on current map structure
    if npc and npc:FindFirstChild("HumanoidRootPart") then
        -- Teleport to the Quest NPC
        teleportTo(npc.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3), 300)
        
        -- Fire the remote to accept the quest (Example structure, varies by script/game version)
        -- game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("StartQuest", questName, 1)
    end
end

-- Main Auto-Farm Loop Function
local function autoFarmLevel()
    while Config.FarmEnabled and task.wait() do
        local character = LocalPlayer.Character
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        
        if rootPart and humanoid and humanoid.Health > 0 then
            -- 1. Check if player has an active quest. If not, go get one.
            -- (You would add a check for the game's quest UI or data here)
            -- takeQuest("Bandit Officer [Lv. 10]", "BanditQuest")

            -- 2. Find the target enemy
            local targetEnemy = nil
            for _, enemy in pairs(workspace.Enemies:GetChildren()) do -- Adjust path to where enemies spawn
                if enemy.Name == "Bandit" and enemy:FindFirstChild("Humanoid") and enemy.Humanoid.Health > 0 then
                    targetEnemy = enemy
                    break
                end
            end

            -- 3. If enemy exists, equip weapon and attack
            if targetEnemy and targetEnemy:FindFirstChild("HumanoidRootPart") then
                -- Equip Weapon
                local backpackWeapon = LocalPlayer.Backpack:FindFirstChild(Config.WeaponName)
                if backpackWeapon then
                    humanoid:EquipTool(backpackWeapon)
                end

                -- Teleport slightly above/behind the enemy to avoid damage
                local farmPosition = targetEnemy.HumanoidRootPart.CFrame * CFrame.new(0, Config.AttackDistance, 0)
                rootPart.CFrame = farmPosition
                
                -- Attack (Simulates clicking/tapping)
                local virtualUser = game:GetService("VirtualUser")
                virtualUser:CaptureController()
                virtualUser:ClickButton1(Vector2.new(0, 0))
            else
                -- If no enemies are found, teleport to their spawn zone
                -- teleportTo(EnemySpawnCFrame, 300)
            end
        end
    end
end

-- To start the farm:
-- task.spawn(autoFarmLevel)
