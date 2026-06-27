-- ==========================================================
-- REY HUB - SOUTH BRONX REAL FULL AUTOMATION
-- ==========================================================

if not game:IsLoaded() then 
    game.Loaded:Wait() 
end

-- Bypass Optimization
local set_thread_identity = setidentity or setthreadidentity or set_thread_context
if set_thread_identity then set_thread_identity(7) end

local Material = loadstring(game:HttpGet("https://raw.githubusercontent.com/Kinlei/MaterialLua/master/Module.lua"))()
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local VirtualInputManager = game:GetService("VirtualInputManager")

-- Window Utama
local X = Material.Load({
    Title = "Rey Store",
    Style = 1,
    Size = Vector2.new(400, 440),
    Theme = "Dark",
    UpdateBlur = true
})

local Y = X.New({ Title = "Auto MS" })

-- Label Tampilan
local SisaMS_Label = Y.Label({ Text = "Sisa MS: 0" })
local Space1 = Y.Label({ Text = "----------------------------------------" })
local MSJadi_Label = Y.Label({ Text = "MS Sudah Jadi:" })
local Small_Label = Y.Label({ Text = "Small: 0" })
local Medium_Label = Y.Label({ Text = "Medium: 0" })
local Large_Label = Y.Label({ Text = "Large: 0" })
local Space2 = Y.Label({ Text = "----------------------------------------" })
local Water_Label = Y.Label({ Text = "Water: 0" })
local Sugar_Label = Y.Label({ Text = "Sugar Block Bag: 0" })
local Gelatin_Label = Y.Label({ Text = "Gelatin: 0" })

-- Variabel Penyimpan Data Nyata
local current_Water = 0
local current_Sugar = 0
local current_Gelatin = 0

_G.AutoMS = false
_G.AutoBuy = false
_G.AutoSell = false

-- ==========================================================
-- REALTIME INVENTORY DETECTOR (REAL VALUE)
-- ==========================================================
task.spawn(function()
    while task.wait(0.5) do
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        local character = LocalPlayer.Character
        
        local t_Water, t_Sugar, t_Gelatin = 0, 0, 0
        local t_Small, t_Medium, t_Large, t_Sisa = 0, 0, 0, 0
        
        local function checkContainer(container)
            if container then
                for _, item in pairs(container:GetChildren()) do
                    if item:IsA("Tool") then
                        -- Cek bahan baku
                        if item.Name == "Water" then t_Water = t_Water + 1
                        elseif item.Name == "Sugar Block Bag" then t_Sugar = t_Sugar + 1
                        elseif item.Name == "Gelatin" then t_Gelatin = t_Gelatin + 1
                        -- Cek hasil jadi Marshmallow di South Bronx
                        elseif string.find(string.lower(item.Name), "small") then t_Small = t_Small + 1; t_Sisa = t_Sisa + 1
                        elseif string.find(string.lower(item.Name), "medium") then t_Medium = t_Medium + 1; t_Sisa = t_Sisa + 1
                        elseif string.find(string.lower(item.Name), "large") then t_Large = t_Large + 1; t_Sisa = t_Sisa + 1
                        end
                    end
                end
            end
        end
        
        checkContainer(backpack)
        checkContainer(character)
        
        current_Water = t_Water
        current_Sugar = t_Sugar
        current_Gelatin = t_Gelatin
        
        -- Mengubah teks UI berdasarkan jumlah asli yang kamu pegang di tas
        Water_Label.SetText("Water: " .. tostring(t_Water))
        Sugar_Label.SetText("Sugar Block Bag: " .. tostring(t_Sugar))
        Gelatin_Label.SetText("Gelatin: " .. tostring(t_Gelatin))
        
        Small_Label.SetText("Small: " .. tostring(t_Small))
        Medium_Label.SetText("Medium: " .. tostring(t_Medium))
        Large_Label.SetText("Large: " .. tostring(t_Large))
        SisaMS_Label.SetText("Sisa MS: " .. tostring(t_Sisa))
    end
end)

-- ==========================================================
-- REAL AUTO COOKING & INTERACTION LOOP
-- ==========================================================
task.spawn(function()
    while task.wait(0.3) do
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
        
        -- 1. REAL AUTO MS (Memicu ProximityPrompt Kompor / Alat Masak)
        if _G.AutoMS then
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.Enabled then
                    -- Mencari ProximityPrompt terdekat yang mengandung kata kunci memasak/kompor/stove/marshmallow
                    local parentName = string.lower(obj.Parent.Name)
                    if string.find(parentName, "stove") or string.find(parentName, "cook") or string.find(parentName, "make") or string.find(parentName, "marshmallow") then
                        local distance = (char.HumanoidRootPart.Position - obj.Parent:GetPosition()).Magnitude
                        if distance < obj.MaxActivationDistance then
                            fireproximityprompt(obj) -- Menembakkan trigger klik asli game
                            task.wait(obj.HoldDuration + 0.2)
                        end
                    end
                end
            end
        end
        
        -- 2. REAL AUTO BUY (Berdirilah di dekat NPC/Kasir Toko Bahan)
        if _G.AutoBuy then
            if current_Water == 0 or current_Sugar == 0 or current_Gelatin == 0 then
                for _, obj in pairs(workspace:GetDescendants()) do
                    if obj:IsA("ProximityPrompt") and obj.Enabled then
                        local parentName = string.lower(obj.Parent.Name)
                        if string.find(parentName, "shop") or string.find(parentName, "seller") or string.find(parentName, "ingredients") or string.find(parentName, "npc") then
                            local distance = (char.HumanoidRootPart.Position - obj.Parent:GetPosition()).Magnitude
                            if distance < obj.MaxActivationDistance then
                                fireproximityprompt(obj)
                                task.wait(0.5)
                            end
                        end
                    end
                end
            end
        end
        
        -- 3. REAL AUTO SELL (Berdirilah di dekat NPC Pembeli)
        if _G.AutoSell then
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.Enabled then
                    local parentName = string.lower(obj.Parent.Name)
                    if string.find(parentName, "sell") or string.find(parentName, "buyer") or string.find(parentName, "dealer") then
                        local distance = (char.HumanoidRootPart.Position - obj.Parent:GetPosition()).Magnitude
                        if distance < obj.MaxActivationDistance then
                            fireproximityprompt(obj)
                            task.wait(0.5)
                        end
                    end
                end
            end
        end
        
    end
end)

-- ==========================================================
-- TOGGLES
-- ==========================================================
local StartToggle = Y.Toggle({
    Text = "Start AutoMS",
    Callback = function(Value) _G.AutoMS = Value end,
    Enabled = false
})

local BuyToggle = Y.Toggle({
    Text = "Auto Buy Ingredients",
    Callback = function(Value) _G.AutoBuy = Value end,
    Enabled = false
})

local SellToggle = Y.Toggle({
    Text = "Auto Sell Marshmallow",
    Callback = function(Value) _G.AutoSell = Value end,
    Enabled = false
})

-- Keybind K
local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end 
    if input.KeyCode == Enum.KeyCode.K then
        local success, coreGui = pcall(function() return game:GetService("CoreGui") end)
        local targetGui = success and coreGui or LocalPlayer:WaitForChild("PlayerGui")
        local screenGui = targetGui:FindFirstChild("Rey Store") or targetGui:FindFirstChild("Material")
        if screenGui then
            local mainFrame = screenGui:FindFirstChild("Main")
            if mainFrame then mainFrame.Visible = not mainFrame.Visible end
        end
    end
end)
