
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local animals = {
    Fox = Color3.fromRGB(220, 105, 35),
    Bunny = Color3.fromRGB(225, 210, 195),
    Bear = Color3.fromRGB(120, 75, 45),
    Lion = Color3.fromRGB(205, 160, 55),
    Tiger = Color3.fromRGB(235, 130, 35),
    Wolf = Color3.fromRGB(120, 125, 135),
    Deer = Color3.fromRGB(155, 105, 65),
    Penguin = Color3.fromRGB(45, 50, 60),
    Panda = Color3.fromRGB(235, 235, 235),
    Crocodile = Color3.fromRGB(70, 135, 75)
}

local gui = Instance.new("ScreenGui")
gui.Name = "NOXAnimalPreview"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(540, 350)
panel.Position = UDim2.new(0.5, -270, 0.5, -175)
panel.BackgroundColor3 = Color3.fromRGB(17, 17, 23)
panel.BorderSizePixel = 0
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 45)
title.BackgroundTransparency = 1
title.Text = "NØX HUB  |  ANIMAL PREVIEW"
title.TextColor3 = Color3.fromRGB(235, 235, 245)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = panel

local viewport = Instance.new("ViewportFrame")
viewport.Position = UDim2.fromOffset(15, 60)
viewport.Size = UDim2.fromOffset(320, 270)
viewport.BackgroundColor3 = Color3.fromRGB(27, 27, 36)
viewport.BorderSizePixel = 0
viewport.Parent = panel

local world = Instance.new("WorldModel")
world.Parent = viewport

local camera = Instance.new("Camera")
camera.Parent = viewport
viewport.CurrentCamera = camera
camera.CFrame = CFrame.lookAt(Vector3.new(0, 2, 8), Vector3.new(0, 1, 0))

local function makePart(parent, name, size, position, color, shape)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Color = color
    part.Shape = shape or Enum.PartType.Block
    part.Anchored = true
    part.CanCollide = false
    part.Parent = parent
    return part
end

local function createAnimal(name, color)
    world:ClearAllChildren()

    local model = Instance.new("Model")
    model.Name = name .. "Preview"
    model.Parent = world

    makePart(model, "Body",
        Vector3.new(2.5, 1.4, 1.2),
        Vector3.new(0, 1.4, 0),
        color, Enum.PartType.Ball)

    makePart(model, "Head",
        Vector3.new(1.2, 1.2, 1.1),
        Vector3.new(0, 2.4, -0.8),
        color, Enum.PartType.Ball)

    makePart(model, "Snout",
        Vector3.new(0.55, 0.4, 0.55),
        Vector3.new(0, 2.2, -1.35),
        Color3.fromRGB(235, 205, 185),
        Enum.PartType.Ball)

    for _, x in ipairs({-0.8, 0.8}) do
        for _, z in ipairs({-0.35, 0.35}) do
            makePart(model, "Leg",
                Vector3.new(0.35, 1.1, 0.35),
                Vector3.new(x, 0.55, z),
                color, Enum.PartType.Cylinder)
        end
    end

    makePart(model, "LeftEar",
        Vector3.new(0.35, 0.8, 0.35),
        Vector3.new(-0.38, 3.15, -0.8),
        color, Enum.PartType.Ball)

    makePart(model, "RightEar",
        Vector3.new(0.35, 0.8, 0.35),
        Vector3.new(0.38, 3.15, -0.8),
        color, Enum.PartType.Ball)

    makePart(model, "Tail",
        Vector3.new(0.45, 1.5, 0.45),
        Vector3.new(0, 1.9, 1.1),
        color, Enum.PartType.Ball)

    for _, x in ipairs({-0.25, 0.25}) do
        makePart(model, "Eye",
            Vector3.new(0.13, 0.13, 0.13),
            Vector3.new(x, 2.55, -1.3),
            Color3.new(0, 0, 0),
            Enum.PartType.Ball)
    end

    model.PrimaryPart = model:FindFirstChild("Body")
    camera.CFrame = CFrame.lookAt(
        Vector3.new(0, 2.2, 7),
        Vector3.new(0, 1.5, 0)
    )
end

local selected = Instance.new("TextLabel")
selected.Position = UDim2.fromOffset(350, 65)
selected.Size = UDim2.fromOffset(175, 35)
selected.BackgroundTransparency = 1
selected.Text = "SELECT AN ANIMAL"
selected.TextColor3 = Color3.new(1, 1, 1)
selected.Font = Enum.Font.GothamBold
selected.TextSize = 13
selected.Parent = panel

local list = Instance.new("ScrollingFrame")
list.Position = UDim2.fromOffset(350, 105)
list.Size = UDim2.fromOffset(175, 220)
list.BackgroundColor3 = Color3.fromRGB(25, 25, 33)
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.CanvasSize = UDim2.new(0, 0, 0, #animals * 38)
list.Parent = panel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.Parent = list

for name, color in pairs(animals) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -8, 0, 32)
    button.BackgroundColor3 = Color3.fromRGB(42, 42, 55)
    button.Text = name
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.Gotham
    button.TextSize = 13
    button.Parent = list

    button.MouseButton1Click:Connect(function()
        selected.Text = "PREVIEW: " .. string.upper(name)
        createAnimal(name, color)
    end)
end

createAnimal("Fox", animals.Fox)
