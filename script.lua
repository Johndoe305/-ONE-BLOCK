--<< ONE Block | @FindNulla0.2 >>--

local player = game.Players.LocalPlayer
local RunService = game:GetService("RunService")

-- GUI
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "Find Nulla And Old Scripts"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 260, 0, 310)
frame.Position = UDim2.new(0.7, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(60, 0, 90)
frame.BackgroundTransparency = 0.2
frame.Active = true
frame.Draggable = true
frame.BorderSizePixel = 0

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 15)

local UIStroke = Instance.new("UIStroke", frame)
UIStroke.Thickness = 2
UIStroke.Color = Color3.fromRGB(200, 0, 255)

local title = Instance.new("TextLabel", frame)
title.Text = "ONE BLOCK"
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.TextColor3 = Color3.fromRGB(200, 0, 255)

-- VARIÁVEIS
local autoEquip = false
local autoSwing = false
local autoBring = false
local speedOn = false
local jumpOn = false

local normalSpeed = 16
local normalJump = 50

-- BOTÕES
local function makeBtn(y, text)
    local b = Instance.new("TextButton", frame)
    b.Size = UDim2.new(1, -20, 0, 40)
    b.Position = UDim2.new(0, 10, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(140, 0, 200)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 18
    b.TextColor3 = Color3.new(1,1,1)
    b.Text = text .. " | OFF"
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
    return b
end

local btn1 = makeBtn(45, "AUTO EQUIP Tool")
local btn2 = makeBtn(90, "AUTO ATTACK")
local btn3 = makeBtn(135, "BRING NPC Visual")
local btn4 = makeBtn(180, "SPEED TOGGLE")
local btn5 = makeBtn(225, "JUMP TOGGLE")

-- INPUT SPEED/JUMP
local speedBox = Instance.new("TextBox", frame)
speedBox.Size = UDim2.new(0, 100, 0, 35)
speedBox.Position = UDim2.new(0, 20, 0, 270)
speedBox.PlaceholderText = "Speed"
speedBox.Text = "50"
speedBox.TextColor3 = Color3.new(1,1,1)
speedBox.TextSize = 18
speedBox.BackgroundColor3 = Color3.fromRGB(80,0,120)
Instance.new("UICorner", speedBox)

local jumpBox = Instance.new("TextBox", frame)
jumpBox.Size = UDim2.new(0, 100, 0, 35)
jumpBox.Position = UDim2.new(0, 140, 0, 270)
jumpBox.PlaceholderText = "Jump"
jumpBox.Text = "100"
jumpBox.TextColor3 = Color3.new(1,1,1)
jumpBox.TextSize = 18
jumpBox.BackgroundColor3 = Color3.fromRGB(80,0,120)
Instance.new("UICorner", jumpBox)


-----------------------------------------------------------------
-- AUTO EQUIP
-----------------------------------------------------------------
local AXE = "Stone Axe"
local PICKAXE = "Stone Pickaxe"
local SHOVEL = "Stone Shovel"

RunService.Heartbeat:Connect(function()
    if autoEquip then
        local char = player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChild("Humanoid")
        if not hrp or not hum then return end

        local toolToEquip
        local equippedTool = hum:FindFirstChildOfClass("Tool")

        for _, obj in workspace:GetChildren() do
            if obj:IsA("Model") and obj:FindFirstChild("BlockInfo") and obj.PrimaryPart then
                local dist = (obj.PrimaryPart.Position - hrp.Position).Magnitude
                if dist <= 6 then
                    local hard = obj.BlockInfo:FindFirstChild("BlockHardness")
                    if hard then
                        if hard.Value == "Hard" then toolToEquip = PICKAXE
                        elseif hard.Value == "Medium" then toolToEquip = AXE
                        elseif hard.Value == "Soft" then toolToEquip = SHOVEL end
                    end
                end
            end
        end

        if toolToEquip and (not equippedTool or equippedTool.Name ~= toolToEquip) then
            local tool = player.Backpack:FindFirstChild(toolToEquip)
            if tool then hum:EquipTool(tool) end
        end
    end
end)

btn1.MouseButton1Click:Connect(function()
    autoEquip = not autoEquip
    btn1.Text = "AUTO EQUIP | " .. (autoEquip and "ON" or "OFF")
    btn1.BackgroundColor3 = autoEquip and Color3.fromRGB(200,0,255) or Color3.fromRGB(140,0,200)
end)


-----------------------------------------------------------------
-- AUTO ATTACK
-----------------------------------------------------------------
local swingLoop

btn2.MouseButton1Click:Connect(function()
    autoSwing = not autoSwing
    btn2.Text = "AUTO ATTACK | " .. (autoSwing and "ON" or "OFF")
    btn2.BackgroundColor3 = autoSwing and Color3.fromRGB(200,0,255) or Color3.fromRGB(140,0,200)

    if autoSwing then
        swingLoop = RunService.Heartbeat:Connect(function()
            local char = player.Character
            if char then
                local tool = char:FindFirstChildOfClass("Tool")
                if tool then tool:Activate() end
            end
        end)
    elseif swingLoop then
        swingLoop:Disconnect()
    end
end)


-----------------------------------------------------------------
-- BRING NPC + RESTAURAÇÃO
-----------------------------------------------------------------
local savedPositions = {}

btn3.MouseButton1Click:Connect(function()
    autoBring = not autoBring
    btn3.Text = "BRING NPC | " .. (autoBring and "ON" or "OFF")
    btn3.BackgroundColor3 = autoBring and Color3.fromRGB(200,0,255) or Color3.fromRGB(140,0,200)

    if not autoBring then
        for npc, oldCF in pairs(savedPositions) do
            if npc and npc:FindFirstChild("HumanoidRootPart") then
                npc.HumanoidRootPart.CFrame = oldCF
            end
        end
        savedPositions = {}
    end
end)

RunService.Heartbeat:Connect(function()
    if autoBring then
        local char = player.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local myHRP = char.HumanoidRootPart

        for _, npc in workspace:GetChildren() do
            if npc ~= char
            and npc:FindFirstChild("Humanoid")
            and npc:FindFirstChild("HumanoidRootPart")
            and npc.Humanoid.Health > 0
            and not npc:FindFirstChild("PlayerGui") then

                if not savedPositions[npc] then
                    savedPositions[npc] = npc.HumanoidRootPart.CFrame
                end
                npc.HumanoidRootPart.CFrame = myHRP.CFrame * CFrame.new(0, 0, -3)
            end
        end
    end
end)


---------------------
-- SPEED & JUMP
---------------------

local function applyMovement()
    local char = player.Character
    if not char then return end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    hum.UseJumpPower = true  -- força compatibilidade

    hum.WalkSpeed = speedOn and tonumber(speedBox.Text) or normalSpeed
    hum.JumpPower = jumpOn and tonumber(jumpBox.Text) or normalJump
    hum.JumpHeight = jumpOn and tonumber(jumpBox.Text) / 10 or normalJump / 10
end

btn4.MouseButton1Click:Connect(function()
    speedOn = not speedOn
    btn4.Text = "SPEED TOGGLE | " .. (speedOn and "ON" or "OFF")
    btn4.BackgroundColor3 = speedOn and Color3.fromRGB(200,0,255) or Color3.fromRGB(140,0,200)
    applyMovement()
end)

btn5.MouseButton1Click:Connect(function()
    jumpOn = not jumpOn
    btn5.Text = "JUMP TOGGLE | " .. (jumpOn and "ON" or "OFF")
    btn5.BackgroundColor3 = jumpOn and Color3.fromRGB(200,0,255) or Color3.fromRGB(140,0,200)
    applyMovement()
end)

player.CharacterAdded:Connect(function()
    task.wait(1)
    applyMovement()
end)

-- NOTIFICAÇÃO 
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "Made By Old Scripts";
    Text = "Script loaded";
    Icon = "rbxassetid://6034509993";  -- ícone verde de sucesso
    Duration = 6;
    Button1 = "OK"
})

-- Somzinho de carregado (opcional, mas fica foda)
task.spawn(function()
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://3023237993"  -- som perfeito
    s.Volume = 0.4
    s.Parent = game:GetService("SoundService")
    s:Play()
    task.delay(3, function() s:Destroy() end)
end)

print("[Old Scripts]")
