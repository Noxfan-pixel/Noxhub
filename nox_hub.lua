
-- CYBER SHR 1K
-- AKEY-47 GOLDEN FIRST-PERSON PREVIEW
-- LOCAL VISUAL DEMO

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local Camera = workspace.CurrentCamera

-- CLEANUP
if _G.NoxAkeyCleanup then
    _G.NoxAkeyCleanup()
end

local Running = true
local Model = Instance.new("Model")
Model.Name = "CYBER_AKEY47_PREVIEW"
Model.Parent = Camera

local GOLD = Color3.fromRGB(255, 190, 0)
local DARKGOLD = Color3.fromRGB(190, 125, 0)
local BLACK = Color3.fromRGB(20, 18, 15)
local GREEN = Color3.fromRGB(0, 255, 80)

local parts = {}

local function Part(name, size, offset, color, rotation)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Color = color
    p.Material = Enum.Material.Metal
    p.Anchored = true
    p.CanCollide = false
    p.CastShadow = false
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = Model

    table.insert(parts, {
        object = p,
        offset = CFrame.new(offset) *
            (rotation or CFrame.new())
    })

    return p
end

-- RECEIVER
Part("Main Receiver", Vector3.new(.25,.25,1.05),
    Vector3.new(0,0,-.15), GOLD)

Part("Upper Receiver", Vector3.new(.22,.16,.85),
    Vector3.new(0,.17,-.15), GOLD)

-- BARREL
Part("Barrel", Vector3.new(.13,.13,.95),
    Vector3.new(0,.04,-1.05), DARKGOLD)

Part("Muzzle", Vector3.new(.19,.19,.16),
    Vector3.new(0,.04,-1.57), BLACK)

-- TOP RAIL
Part("Top Rail", Vector3.new(.12,.07,.85),
    Vector3.new(0,.28,-.2), DARKGOLD)

-- STOCK
Part("Rear Stock", Vector3.new(.28,.27,.35),
    Vector3.new(0,-.02,.52), GOLD)

-- GRIP
Part("Grip", Vector3.new(.2,.48,.23),
    Vector3.new(0,-.34,.22), BLACK,
    CFrame.Angles(math.rad(18),0,0))

-- CURVED MAGAZINE
for i = 1, 5 do
    Part("Magazine Segment "..i,
        Vector3.new(.22,.17,.2),
        Vector3.new(0,-.28-(i*.115),-.18+(i*.065)),
        i % 2 == 0 and DARKGOLD or GOLD,
        CFrame.Angles(math.rad(-12),0,0))
end

-- HANDGUARD
Part("Handguard", Vector3.new(.29,.25,.62),
    Vector3.new(0,-.015,-.78), GOLD)

-- GOLD DETAILS
Part("Sight Front", Vector3.new(.08,.16,.08),
    Vector3.new(0,.36,-1.15), BLACK)

Part("Sight Rear", Vector3.new(.09,.15,.08),
    Vector3.new(0,.36,.25), BLACK)

-- GREEN CHARM
Part("Green Charm", Vector3.new(.12,.12,.12),
    Vector3.new(.17,-.1,.13), GREEN)

-- GUI
local Gui = Instance.new("ScreenGui")
Gui.Name = "CYBER_AKEY47"
Gui.ResetOnSpawn = false
Gui.Parent = CoreGui

local Button = Instance.new("TextButton")
Button.Size = UDim2.fromOffset(190,42)
Button.Position = UDim2.new(1,-205,0,85)
Button.BackgroundColor3 = Color3.fromRGB(65,8,22)
Button.TextColor3 = Color3.fromRGB(0,255,100)
Button.Text = "AKEY-47 PREVIEW: ON"
Button.Font = Enum.Font.GothamBold
Button.TextSize = 12
Button.Parent = Gui

Instance.new("UICorner",Button).CornerRadius =
    UDim.new(0,8)

local Stroke = Instance.new("UIStroke",Button)
Stroke.Color = Color3.fromRGB(255,30,90)

local Visible = true

Button.MouseButton1Click:Connect(function()
    Visible = not Visible
    Button.Text = Visible and
        "AKEY-47 PREVIEW: ON" or
        "AKEY-47 PREVIEW: OFF"
end)

local Connection = RunService.RenderStepped:Connect(function()
    if not Running then return end

    Camera = workspace.CurrentCamera

    Model.Parent = Camera
    Model:PivotTo(Camera.CFrame)

    local base = Camera.CFrame *
        CFrame.new(.65,-.65,-1.5)

    for _,data in ipairs(parts) do
        data.object.CFrame = base * data.offset
        data.object.Transparency = Visible and 0 or 1
    end
end)

-- RIGHT SHIFT TO TOGGLE
local InputConnection = UIS.InputBegan:Connect(function(input,processed)
    if not processed and
       input.KeyCode == Enum.KeyCode.RightShift then
        Visible = not Visible
        Button.Text = Visible and
            "AKEY-47 PREVIEW: ON" or
            "AKEY-47 PREVIEW: OFF"
    end
end)

_G.NoxAkeyCleanup = function()
    Running = false
    Connection:Disconnect()
    InputConnection:Disconnect()
    Model:Destroy()
    Gui:Destroy()
end

print("CYBER SHR 1K | AKEY-47 PREVIEW LOADED")
