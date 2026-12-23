
--========================================================
--              ASTROITER: REBORN
--              RAINBOW HACKER GUI
--              COMPLETE LOCAL SCRIPT
--========================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--========================================================
-- CONFIG
--========================================================

local OriginalGravity = workspace.Gravity
local OriginalFOV = Camera.FieldOfView

local OriginalLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient
}

local Speed = 16
local States = {
    Noclip = false,
    Freeze = false,
    Fullbright = false,
    Particles = false,
    Decals = false,
    ESPAll = false,
    ESPSelected = false,
    DestroyMap = false,
    Horror = false
}

local SelectedPlayer
local SavedCollision = {}
local SavedMap = {}
local DecalObjects = {}
local HorrorObjects = {}
local ParticleAttachment
local FrozenCFrame
local CurrentPitch = 1
local SavedSoundSpeeds = {}

--========================================================
-- GUI
--========================================================

local GUI = Instance.new("ScreenGui")
GUI.Name = "AstroiterReborn"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 999
GUI.Parent = LP:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(490, 440)
Main.Position = UDim2.new(0.5, -245, 0.5, -220)
Main.BackgroundColor3 = Color3.fromRGB(3, 3, 6)
Main.BorderSizePixel = 0
Main.Parent = GUI

local MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 2
MainStroke.Parent = Main

local Scale = Instance.new("UIScale")
Scale.Scale = math.clamp(Camera.ViewportSize.X / 530, 0.65, 1)
Scale.Parent = Main

--========================================================
-- RAINBOW
--========================================================

local RainbowObjects = {}
local Hue = 0

local function AddRainbow(object, offset)
    table.insert(RainbowObjects, {
        Object = object,
        Offset = offset or math.random()
    })
end

AddRainbow(MainStroke, 0)

local RainbowConnection = RunService.RenderStepped:Connect(function(dt)
    Hue = (Hue + dt * 0.25) % 1

    for i = #RainbowObjects, 1, -1 do
        local item = RainbowObjects[i]
        if item.Object and item.Object.Parent then
            item.Object.Color = Color3.fromHSV(
                (Hue + item.Offset) % 1, 1, 1
            )
        else
            table.remove(RainbowObjects, i)
        end
    end
end)

--========================================================
-- HEADER
--========================================================

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 38)
Header.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
Header.BorderSizePixel = 0
Header.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -130, 1, 0)
Title.Position = UDim2.fromOffset(8, 0)
Title.BackgroundTransparency = 1
Title.Text = "Astroiter: Reborn"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.Code
Title.TextSize = 19
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header
AddRainbow(Title, 0.1)

local Face = Instance.new("TextLabel")
Face.Size = UDim2.fromOffset(35, 34)
Face.Position = UDim2.new(1, -123, 0, 2)
Face.BackgroundTransparency = 1
Face.Text = "☠"
Face.TextColor3 = Color3.fromRGB(255, 0, 30)
Face.TextSize = 27
Face.Font = Enum.Font.Code
Face.Parent = Header
AddRainbow(Face, 0.2)

local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(35, 27)
Minimize.Position = UDim2.new(1, -78, 0, 5)
Minimize.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Minimize.Text = "_"
Minimize.TextColor3 = Color3.new(1, 1, 1)
Minimize.Font = Enum.Font.Code
Minimize.TextSize = 18
Minimize.Parent = Header

local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(35, 27)
Close.Position = UDim2.new(1, -39, 0, 5)
Close.BackgroundColor3 = Color3.fromRGB(40, 0, 5)
Close.Text = "X"
Close.TextColor3 = Color3.new(1, 1, 1)
Close.Font = Enum.Font.Code
Close.TextSize = 16
Close.Parent = Header

--========================================================
-- DRAG
--========================================================

local function MakeDraggable(object, handle)
    local dragging = false
    local startPosition
    local startInput
    local dragInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPosition = object.Position
        end
    end)

    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - startInput
            object.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

MakeDraggable(Main, Header)

--========================================================
-- MINIMIZE BUTTON
--========================================================

local ShowGUI = Instance.new("TextButton")
ShowGUI.Name = "Show GUI"
ShowGUI.Size = UDim2.fromOffset(85, 27)
ShowGUI.Position = UDim2.new(0, 8, 0.5, 0)
ShowGUI.BackgroundColor3 = Color3.fromRGB(5, 5, 7)
ShowGUI.BackgroundTransparency = 0.25
ShowGUI.BorderSizePixel = 0
ShowGUI.Text = "SHOW GUI"
ShowGUI.TextColor3 = Color3.new(1, 1, 1)
ShowGUI.TextSize = 11
ShowGUI.Font = Enum.Font.Code
ShowGUI.Visible = false
ShowGUI.Parent = GUI

local ShowStroke = Instance.new("UIStroke")
ShowStroke.Thickness = 1
ShowStroke.Parent = ShowGUI
AddRainbow(ShowStroke, 0.3)

local minimized = false

local function SetMinimized(value)
    minimized = value
    Main.Visible = not value
    ShowGUI.Visible = value
end

Minimize.Activated:Connect(function()
    SetMinimized(true)
end)

ShowGUI.Activated:Connect(function()
    SetMinimized(false)
end)

--========================================================
-- CONTENT
--========================================================

local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -8, 1, -44)
Content.Position = UDim2.fromOffset(4, 41)
Content.BackgroundColor3 = Color3.fromRGB(5, 5, 8)
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 3
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.CanvasSize = UDim2.new()
Content.Parent = Main

local List = Instance.new("UIListLayout")
List.Padding = UDim.new(0, 5)
List.Parent = Content

local Padding = Instance.new("UIPadding")
Padding.PaddingTop = UDim.new(0, 5)
Padding.PaddingLeft = UDim.new(0, 5)
Padding.PaddingRight = UDim.new(0, 5)
Padding.PaddingBottom = UDim.new(0, 5)
Padding.Parent = Content

--========================================================
-- UI BUILDERS
--========================================================

local function Section(name)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 25)
    label.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
    label.Text = "  " .. name
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Code
    label.TextSize = 14
    label.Parent = Content
    AddRainbow(label)
end

local function Grid()
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 29)
    holder.BackgroundTransparency = 1
    holder.Parent = Content

    local layout = Instance.new("UIGridLayout")
    layout.CellSize = UDim2.new(1/3, -5, 0, 29)
    layout.CellPadding = UDim2.fromOffset(4, 4)
    layout.Parent = holder

    local function Resize()
        holder.Size = UDim2.new(
            1, 0, 0, layout.AbsoluteContentSize.Y
        )
    end

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(Resize)
    task.defer(Resize)

    return holder
end

local function MakeButton(parent, name, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 29)
    b.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
    b.BorderSizePixel = 0
    b.Text = name
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextSize = 11
    b.Font = Enum.Font.Code
    b.TextWrapped = true
    b.Parent = parent

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Parent = b
    AddRainbow(stroke)

    b.Activated:Connect(callback)
    return b
end

local function MakeToggle(parent, name, callback)
    local enabled = false
    local button

    button = MakeButton(parent, name .. " [OFF]", function()
        enabled = not enabled
        button.Text = name .. (enabled and " [ON]" or " [OFF]")
        callback(enabled)
    end)

    return button
end

local function MakeInput(parent, name, default, callback)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, 0, 0, 29)
    box.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
    box.TextColor3 = Color3.new(1, 1, 1)
    box.PlaceholderColor3 = Color3.fromRGB(170, 170, 170)
    box.PlaceholderText = name .. ": " .. tostring(default)
    box.Text = ""
    box.ClearTextOnFocus = false
    box.TextSize = 11
    box.Font = Enum.Font.Code
    box.Parent = parent

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Parent = box
    AddRainbow(stroke)

    box.FocusLost:Connect(function()
        local number = tonumber(box.Text)
        if number then callback(number) end
        box.Text = ""
    end)

    return box
end

--========================================================
-- PLAYER HELPERS
--========================================================

local function GetHumanoid()
    local char = LP.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function GetRoot()
    local char = LP.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

--========================================================
-- PLAYER
--========================================================

Section("PLAYER")
local PlayerGrid = Grid()

MakeInput(PlayerGrid, "SPEED 16-1000", 16, function(n)
    Speed = math.clamp(n, 16, 1000)
    local hum = GetHumanoid()
    if hum then hum.WalkSpeed = Speed end
end)

MakeToggle(PlayerGrid, "NOCLIP", function(on)
    States.Noclip = on

    if not on then
        for part, old in pairs(SavedCollision) do
            if part.Parent then part.CanCollide = old end
        end
        table.clear(SavedCollision)
    end
end)

MakeButton(PlayerGrid, "FLING MYSELF", function()
    local root = GetRoot()
    if root then
        root.AssemblyLinearVelocity = Vector3.new(
            math.random(-300, 300),
            500,
            math.random(-300, 300)
        )
    end
end)

MakeToggle(PlayerGrid, "FREEZE SCREEN", function(on)
    States.Freeze = on

    if on then
        FrozenCFrame = Camera.CFrame
        Camera.CameraType = Enum.CameraType.Scriptable
    else
        Camera.CameraType = Enum.CameraType.Custom
        if GetHumanoid() then
            Camera.CameraSubject = GetHumanoid()
        end
        FrozenCFrame = nil
    end
end)

--========================================================
-- LOCAL DECAL SPAM
--========================================================

local DecalRunning = false
local DecalTexture = "rbxassetid://7074764"

local function ClearDecals()
    for _, decal in ipairs(DecalObjects) do
        if decal.Parent then decal:Destroy() end
    end
    table.clear(DecalObjects)
end

local function AddDecalsToPart(part)
    if not part:IsA("BasePart") then return end
    if LP.Character and part:IsDescendantOf(LP.Character) then return end

    local faces = {
        Enum.NormalId.Front,
        Enum.NormalId.Back,
        Enum.NormalId.Left,
        Enum.NormalId.Right,
        Enum.NormalId.Top,
        Enum.NormalId.Bottom
    }

    for _, face in ipairs(faces) do
        if #DecalObjects >= 600 then return end

        local decal = Instance.new("Decal")
        decal.Name = "AstroiterLocalDecal"
        decal.Texture = DecalTexture
        decal.Face = face
        decal.Parent = part

        table.insert(DecalObjects, decal)
    end
end

MakeToggle(PlayerGrid, "DECAL SPAM", function(on)
    States.Decals = on
    DecalRunning = on

    if on then
        task.spawn(function()
            while DecalRunning and GUI.Parent do
                for _, part in ipairs(workspace:GetDescendants()) do
                    if not DecalRunning then break end
                    if part:IsA("BasePart") then
                        AddDecalsToPart(part)
                    end
                    if #DecalObjects >= 600 then break end
                end
                task.wait(3)
            end
        end)
    else
        ClearDecals()
    end
end)

--========================================================
-- PARTICLES
--========================================================

MakeToggle(PlayerGrid, "PARTICLES", function(on)
    States.Particles = on

    if ParticleAttachment then
        ParticleAttachment:Destroy()
        ParticleAttachment = nil
    end

    if on then
        local root = GetRoot()
        if root then
            ParticleAttachment = Instance.new("Attachment")
            ParticleAttachment.Parent = root

            local emitter = Instance.new("ParticleEmitter")
            emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
            emitter.Rate = 70
            emitter.Lifetime = NumberRange.new(1, 2)
            emitter.Speed = NumberRange.new(3, 8)
            emitter.Parent = ParticleAttachment
        end
    end
end)

--========================================================
-- 666 LOCAL HORROR EFFECT
--========================================================

local HorrorEffect
local HorrorRunning = false

local function ClearHorror()
    HorrorRunning = false

    for _, object in ipairs(HorrorObjects) do
        if object and object.Parent then
            object:Destroy()
        end
    end

    table.clear(HorrorObjects)

    if HorrorEffect then
        HorrorEffect:Destroy()
        HorrorEffect = nil
    end
end

local function StartHorror()
    ClearHorror()
    HorrorRunning = true

    HorrorEffect = Instance.new("ColorCorrectionEffect")
    HorrorEffect.Name = "Astroiter666"
    HorrorEffect.Brightness = -0.12
    HorrorEffect.Contrast = 0.65
    HorrorEffect.Saturation = 0.8
    HorrorEffect.TintColor = Color3.fromRGB(255, 35, 20)
    HorrorEffect.Parent = Lighting

    local count = 0

    for _, part in ipairs(workspace:GetDescendants()) do
        if not HorrorRunning then break end

        if part:IsA("BasePart")
        and not (LP.Character and part:IsDescendantOf(LP.Character))
        and count < 45 then

            local attachment = Instance.new("Attachment")
            attachment.Name = "Astroiter666Fire"
            attachment.Parent = part

            local emitter = Instance.new("ParticleEmitter")
            emitter.Texture = "rbxasset://textures/particles/fire_main.dds"
            emitter.Rate = 35
            emitter.Lifetime = NumberRange.new(0.7, 1.5)
            emitter.Speed = NumberRange.new(2, 6)
            emitter.SpreadAngle = Vector2.new(180, 180)
            emitter.Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1.5),
                NumberSequenceKeypoint.new(1, 0)
            })
            emitter.Color = ColorSequence.new(
                Color3.fromRGB(255, 20, 0),
                Color3.fromRGB(255, 180, 0)
            )
            emitter.Parent = attachment

            table.insert(HorrorObjects, attachment)
            count += 1
        end
    end
end

MakeToggle(PlayerGrid, "666 HORROR", function(on)
    States.Horror = on
    if on then
        StartHorror()
    else
        ClearHorror()
    end
end)

--========================================================
-- WORLD
--========================================================

Section("WORLD")
local WorldGrid = Grid()

MakeInput(WorldGrid, "FOV 1-120", 70, function(n)
    Camera.FieldOfView = math.clamp(n, 1, 120)
end)

MakeToggle(WorldGrid, "FULLBRIGHT", function(on)
    States.Fullbright = on

    if on then
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    else
        for key, value in pairs(OriginalLighting) do
            Lighting[key] = value
        end
    end
end)

MakeButton(WorldGrid, "LOW GRAVITY", function()
    workspace.Gravity = 50
end)

MakeButton(WorldGrid, "HIGH GRAVITY", function()
    workspace.Gravity = 400
end)

MakeButton(WorldGrid, "REGULAR GRAVITY", function()
    workspace.Gravity = OriginalGravity
end)

--========================================================
-- RGB BOX ESP
--========================================================

Section("VISUALS")
local VisualGrid = Grid()

local ESPObjects = {}
local ESPHue = 0
local SelectButton

local function RemoveESP(player)
    local data = ESPObjects[player]
    if not data then return end

    if data.Box then data.Box:Destroy() end
    if data.Name then data.Name:Destroy() end

    ESPObjects[player] = nil
end

local function ClearESP()
    for player in pairs(ESPObjects) do
        RemoveESP(player)
    end
end

local function AddESP(player)
    if player == LP or not player.Character then return end

    local root = player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    RemoveESP(player)

    local box = Instance.new("BoxHandleAdornment")
    box.Name = "AstroiterRGBBox"
    box.Adornee = root
    box.Size = Vector3.new(4, 6, 2)
    box.AlwaysOnTop = true
    box.ZIndex = 10
    box.Transparency = 0.25
    box.Color3 = Color3.fromHSV(ESPHue, 1, 1)
    box.Parent = GUI

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "AstroiterPlayerName"
    billboard.Adornee = root
    billboard.Size = UDim2.fromOffset(150, 30)
    billboard.StudsOffset = Vector3.new(0, 4, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = GUI

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = player.Name
    label.TextColor3 = Color3.fromHSV(ESPHue, 1, 1)
    label.TextStrokeTransparency = 0
    label.Font = Enum.Font.Code
    label.TextSize = 13
    label.Parent = billboard

    ESPObjects[player] = {
        Box = box,
        Name = billboard,
        Label = label,
        Character = player.Character
    }
end

local function RefreshESP()
    for player, data in pairs(ESPObjects) do
        local shouldShow =
            (States.ESPAll and player.Parent == Players)
            or (States.ESPSelected and player == SelectedPlayer)

        if not shouldShow or data.Character ~= player.Character then
            RemoveESP(player)
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        local shouldShow =
            (States.ESPAll and player ~= LP)
            or (States.ESPSelected and player == SelectedPlayer)

        if shouldShow then
            AddESP(player)
        end
    end
end

MakeToggle(VisualGrid, "ESP EVERYONE", function(on)
    States.ESPAll = on
    RefreshESP()
end)

SelectButton = MakeButton(VisualGrid, "SELECT: NONE", function()
    local list = {}

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            table.insert(list, player)
        end
    end

    if #list == 0 then
        SelectedPlayer = nil
        SelectButton.Text = "NO PLAYERS"
        RefreshESP()
        return
    end

    local index = table.find(list, SelectedPlayer) or 0
    SelectedPlayer = list[index % #list + 1]

    SelectButton.Text = "SELECT: " .. SelectedPlayer.Name
    RefreshESP()
end)

MakeToggle(VisualGrid, "ESP SELECTED", function(on)
    States.ESPSelected = on
    RefreshESP()
end)

MakeButton(VisualGrid, "RESTORE MAP", function()
    for part, old in pairs(SavedMap) do
        if part.Parent then
            part.LocalTransparencyModifier = old
        end
    end

    table.clear(SavedMap)
    States.DestroyMap = false
end)

MakeToggle(VisualGrid, "DESTROY MAP", function(on)
    States.DestroyMap = on

    if on then
        for _, part in ipairs(workspace:GetDescendants()) do
            if part:IsA("BasePart")
            and not (LP.Character and part:IsDescendantOf(LP.Character)) then

                SavedMap[part] = part.LocalTransparencyModifier
                part.LocalTransparencyModifier = 1
            end
        end
    else
        for part, old in pairs(SavedMap) do
            if part.Parent then
                part.LocalTransparencyModifier = old
            end
        end
        table.clear(SavedMap)
    end
end)

local ESPConnection = RunService.RenderStepped:Connect(function(dt)
    ESPHue = (ESPHue + dt * 0.35) % 1
    local colour = Color3.fromHSV(ESPHue, 1, 1)

    for player, data in pairs(ESPObjects) do
        if not player.Character
        or not player.Character:FindFirstChild("HumanoidRootPart") then
            RemoveESP(player)
        else
            if data.Box then data.Box.Color3 = colour end
            if data.Label then data.Label.TextColor3 = colour end
        end
    end
end)

local function RefreshSelector()
    if SelectedPlayer and SelectedPlayer.Parent ~= Players then
        SelectedPlayer = nil
    end

    if SelectedPlayer then
        SelectButton.Text = "SELECT: " .. SelectedPlayer.Name
    else
        SelectButton.Text = "SELECT: NONE"
    end

    RefreshESP()
end

task.spawn(function()
    while GUI.Parent do
        task.wait(3)
        RefreshSelector()
    end
end)

Players.PlayerAdded:Connect(function()
    task.defer(RefreshSelector)
end)

Players.PlayerRemoving:Connect(function(player)
    RemoveESP(player)

    if SelectedPlayer == player then
        SelectedPlayer = nil
    end

    task.defer(RefreshSelector)
end)

--========================================================
-- LOCAL SOUND PITCH
--========================================================

Section("LOCAL SOUND PITCH")
local PitchGrid = Grid()

local PitchStatus = MakeButton(
    PitchGrid,
    "PITCH: 1.00x",
    function() end
)

local function SetLocalPitch(value)
    CurrentPitch = math.clamp(value, 0.5, 2)

    for _, sound in ipairs(game:GetDescendants()) do
        if sound:IsA("Sound") then
            if SavedSoundSpeeds[sound] == nil then
                SavedSoundSpeeds[sound] = sound.PlaybackSpeed
            end

            pcall(function()
                sound.PlaybackSpeed = CurrentPitch
            end)
        end
    end

    PitchStatus.Text = "PITCH: " .. string.format("%.2fx", CurrentPitch)
end

MakeButton(PitchGrid, "PITCH -", function()
    SetLocalPitch(CurrentPitch - 0.1)
end)

MakeButton(PitchGrid, "PITCH +", function()
    SetLocalPitch(CurrentPitch + 0.1)
end)

MakeButton(PitchGrid, "PITCH RESET", function()
    SetLocalPitch(1)
end)

--========================================================
-- NOCLIP
--========================================================

local NoclipConnection = RunService.Stepped:Connect(function()
    if States.Noclip and LP.Character then
        for _, part in ipairs(LP.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                if SavedCollision[part] == nil then
                    SavedCollision[part] = part.CanCollide
                end
                part.CanCollide = false
            end
        end
    end
end)

--========================================================
-- FREEZE CAMERA
--========================================================

local FreezeConnection = RunService.RenderStepped:Connect(function()
    if States.Freeze and FrozenCFrame then
        Camera.CFrame = FrozenCFrame
    end
end)

--========================================================
-- RESPAWN
--========================================================

local CharacterConnection = LP.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid", 5)

    if hum then
        hum.WalkSpeed = Speed
    end

    if States.Particles then
        local root = char:WaitForChild("HumanoidRootPart", 5)

        if root then
            ParticleAttachment = Instance.new("Attachment")
            ParticleAttachment.Parent = root

            local emitter = Instance.new("ParticleEmitter")
            emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
            emitter.Rate = 70
            emitter.Lifetime = NumberRange.new(1, 2)
            emitter.Parent = ParticleAttachment
        end
    end
end)

--========================================================
-- UNLOAD POPUP
--========================================================

local Popup = Instance.new("Frame")
Popup.Name = "UnloadConfirmation"
Popup.Size = UDim2.fromOffset(280, 130)
Popup.Position = UDim2.new(0.5, -140, 0.5, -65)
Popup.BackgroundColor3 = Color3.fromRGB(5, 5, 8)
Popup.BorderSizePixel = 0
Popup.Visible = false
Popup.ZIndex = 20
Popup.Parent = GUI

local PopupStroke = Instance.new("UIStroke")
PopupStroke.Thickness = 2
PopupStroke.Parent = Popup
AddRainbow(PopupStroke)

local PopupTitle = Instance.new("TextLabel")
PopupTitle.Size = UDim2.new(1, 0, 0, 35)
PopupTitle.BackgroundTransparency = 1
PopupTitle.Text = "☠ UNLOAD SCRIPT?"
PopupTitle.TextColor3 = Color3.fromRGB(255, 0, 30)
PopupTitle.Font = Enum.Font.Code
PopupTitle.TextSize = 17
PopupTitle.ZIndex = 21
PopupTitle.Parent = Popup

local Question = Instance.new("TextLabel")
Question.Size = UDim2.new(1, -10, 0, 40)
Question.Position = UDim2.fromOffset(5, 35)
Question.BackgroundTransparency = 1
Question.Text = "Are you sure to unload This Script?"
Question.TextColor3 = Color3.new(1, 1, 1)
Question.Font = Enum.Font.Code
Question.TextSize = 12
Question.TextWrapped = true
Question.ZIndex = 21
Question.Parent = Popup

local Unload = Instance.new("TextButton")
Unload.Size = UDim2.fromOffset(110, 30)
Unload.Position = UDim2.fromOffset(15, 90)
Unload.BackgroundColor3 = Color3.fromRGB(65, 0, 5)
Unload.Text = "UNLOAD"
Unload.TextColor3 = Color3.new(1, 1, 1)
Unload.Font = Enum.Font.Code
Unload.TextSize = 13
Unload.ZIndex = 21
Unload.Parent = Popup

local Cancel = Instance.new("TextButton")
Cancel.Size = UDim2.fromOffset(110, 30)
Cancel.Position = UDim2.fromOffset(155, 90)
Cancel.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
Cancel.Text = "CANCEL"
Cancel.TextColor3 = Color3.new(1, 1, 1)
Cancel.Font = Enum.Font.Code
Cancel.TextSize = 13
Cancel.ZIndex = 21
Cancel.Parent = Popup

Close.Activated:Connect(function()
    Popup.Visible = true
end)

Cancel.Activated:Connect(function()
    Popup.Visible = false
end)

--========================================================
-- CLEANUP
--========================================================

local Closed = false

local function Cleanup()
    if Closed then return end
    Closed = true

    States.Noclip = false
    States.Freeze = false
    States.Particles = false
    States.Decals = false
    States.Horror = false

    DecalRunning = false

    for part, old in pairs(SavedCollision) do
        if part.Parent then
            part.CanCollide = old
        end
    end

    for part, old in pairs(SavedMap) do
        if part.Parent then
            part.LocalTransparencyModifier = old
        end
    end

    ClearDecals()
    ClearHorror()
    ClearESP()

    if ParticleAttachment then
        ParticleAttachment:Destroy()
        ParticleAttachment = nil
    end

    for sound, oldSpeed in pairs(SavedSoundSpeeds) do
        if sound.Parent then
            pcall(function()
                sound.PlaybackSpeed = oldSpeed
            end)
        end
    end

    for key, value in pairs(OriginalLighting) do
        Lighting[key] = value
    end

    workspace.Gravity = OriginalGravity
    Camera.FieldOfView = OriginalFOV
    Camera.CameraType = Enum.CameraType.Custom

    if GetHumanoid() then
        Camera.CameraSubject = GetHumanoid()
        GetHumanoid().WalkSpeed = 16
    end

    RainbowConnection:Disconnect()
    NoclipConnection:Disconnect()
    FreezeConnection:Disconnect()
    CharacterConnection:Disconnect()
    ESPConnection:Disconnect()

    GUI:Destroy()
end

Unload.Activated:Connect(Cleanup)

--========================================================
-- LOADED
--========================================================

print("ASTROITER: REBORN SUCCESSFULLY LOADED")
