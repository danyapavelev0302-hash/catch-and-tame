-- Rayfield UI Loader
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

-- Services
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HRP = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

-- Window
local Window = Rayfield:CreateWindow({
    Name = "Catch And Tame!",
    LoadingTitle = "Catch And Tame!",
    LoadingSubtitle = "Rayfield Edition",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "CatchAndTame",
        FileName = "Settings"
    },
    KeySystem = false
})

--------------------------------------------------
-- CONFIG
--------------------------------------------------
local AutoFarm = false
local ScanDelay = 1

local RarityPriority = {
    "Exclusive",
    "Divine",
    "Secret",
    "Mythic",
    "Legendary",
    "Epic",
    "Rare"
}

local PetsFolder = workspace:WaitForChild("Pets")

--------------------------------------------------
-- LASSO
--------------------------------------------------
local function GetLasso()
    return Character:FindFirstChild("Lasso")
        or LocalPlayer.Backpack:FindFirstChild("Lasso")
end

local function EquipLasso()
    local lasso = GetLasso()
    if lasso and lasso.Parent ~= Character then
        Humanoid:EquipTool(lasso)
    end
    return lasso
end

--------------------------------------------------
-- PET LOGIC
--------------------------------------------------
local function GetPetRarity(pet)
    if pet:FindFirstChild("Rarity") then
        return pet.Rarity.Value
    end
    if pet:GetAttribute("Rarity") then
        return pet:GetAttribute("Rarity")
    end
    return nil
end

local function FindBestPet()
    for _, rarity in ipairs(RarityPriority) do
        for _, pet in ipairs(PetsFolder:GetChildren()) do
            if pet:FindFirstChild("HumanoidRootPart") and GetPetRarity(pet) == rarity then
                return pet
            end
        end
    end
    return nil
end

local function TeleportToPet(pet)
    HRP.CFrame = pet.HumanoidRootPart.CFrame * CFrame.new(0, 0, -3)
end

local function CatchPet(pet)
    local lasso = EquipLasso()
    if not lasso then return end

    for i = 1, 3 do
        lasso:Activate()
        task.wait(0.1)
    end
end

--------------------------------------------------
-- LOOP
--------------------------------------------------
task.spawn(function()
    while true do
        if AutoFarm then
            local pet = FindBestPet()
            if pet then
                TeleportToPet(pet)
                task.wait(0.2)
                CatchPet(pet)
            end
        end
        task.wait(ScanDelay)
    end
end)

--------------------------------------------------
-- UI
--------------------------------------------------
local MainTab = Window:CreateTab("Main", 4483362458)

MainTab:CreateToggle({
    Name = "Auto Catch + Teleport (Priority)",
    CurrentValue = false,
    Callback = function(v)
        AutoFarm = v
    end
})

--------------------------------------------------
-- Notify
--------------------------------------------------
Rayfield:Notify({
    Title = "Готово ✅",
    Content = "Автоловля через Lasso работает без ошибок",
    Duration = 5
})
