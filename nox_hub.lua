-- NØX HUB | Safe GUI Edition
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts
-- This version is for a Roblox experience you own or are authorized to develop.
-- It creates the interface and animal selector only. It does not exploit another
-- game's client, call hidden remotes, or spawn animals without your own server code.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local GUI_NAME = "NOXHUB"
local TOGGLE_KEY = Enum.KeyCode.RightShift

local THEME = {
    Background = Color3.fromRGB(8, 8, 12),
    Panel = Color3.fromRGB(16, 14, 24),
    Item = Color3.fromRGB(26, 22, 40),
    Accent = Color3.fromRGB(150, 60, 255),
    Text = Color3.fromRGB(238, 228, 255),
    Muted = Color3.fromRGB(150, 140, 175),
    Green = Color3.fromRGB(120, 255, 160),
}

local ANIMALS = {
    "Chick", "Bunny", "Pig", "Sheep", "Horse", "Cow",
    "Fox", "Owl", "Deer", "Bear", "Moose",
    "Zebra", "Hyena", "Rhino", "Giraffe", "Lion",
    "Monkey", "Sloth", "Tapir", "Jaguar", "Gorilla",
    "Fennec", "Vulture", "Mummy", "Cobra",
    "Walrus", "Polar Bear", "Mammoth", "Wendigo",
    "Crocodile", "Witch", "Basilisk", "Plague Doctor",
}

local previous = playerGui:FindFirstChild(GUI_NAME)
if previous then
    previous:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function addCorner(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 8)
    corner.Parent = object
end

local function addStroke(object, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Color = THEME.Accent
    stroke.Thickness = 1.5
    stroke.Transparency = transparency or 0.35
    stroke.Parent = object
    return stroke
end

local function makeTween(object, duration, properties)
    local tween = TweenService:Create(
        object,
        TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        properties
    )
    tween:Play()
    return tween
end

local function notify(message)
    local toast = Instance.new("TextLabel")
    toast.Name = "Notification"
    toast.AnchorPoint = Vector2.new(0.5, 0)
    toast.Position = UDim2.new(0.5, 0, 0, -48)
    toast.Size = UDim2.fromOffset(360, 38)
    toast.BackgroundColor3 = THEME.Panel
    toast.BorderSizePixel = 0
    toast.Text = message
    toast.TextColor3 = THEME.Text
    toast.TextSize = 14
    toast.Font = Enum.Font.GothamMedium
    toast.ZIndex = 20
    toast.Parent = gui
    addCorner(toast, 8)
    addStroke(toast, 0.2)

    makeTween(toast, 0.25, {Position = UDim2.new(0.5, 0, 0, 18)})
    task.delay(2.3, function()
        if toast.Parent then
            makeTween(toast, 0.2, {Position = UDim2.new(0.5, 0, 0, -48)})
            task.wait(0.22)
            toast:Destroy()
