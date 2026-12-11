local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("XynusLoading")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "XynusLoading"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = playerGui

local bg = Instance.new("Frame")
bg.Size = UDim2.new(1, 0, 1, 0)
bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
bg.BorderSizePixel = 0
bg.Parent = gui

local text1 = Instance.new("TextLabel")
text1.Size = UDim2.new(0, 600, 0, 60)
text1.Position = UDim2.new(0.5, -300, 0.3, 0)
text1.BackgroundTransparency = 1
text1.Text = "F*UCK DONT SELL MY SC"
text1.TextColor3 = Color3.fromRGB(255, 0, 0)
text1.TextScaled = true
text1.Font = Enum.Font.GothamBlack
text1.TextStrokeTransparency = 0
text1.Parent = bg

local text2 = Instance.new("TextLabel")
text2.Size = UDim2.new(0, 500, 0, 50)
text2.Position = UDim2.new(0.5, -250, 0.45, 0)
text2.BackgroundTransparency = 1
text2.Text = "SCRIPT MAINTENANCE"
text2.TextColor3 = Color3.fromRGB(255, 255, 0)
text2.TextScaled = true
text2.Font = Enum.Font.GothamBold
text2.TextStrokeTransparency = 0
text2.Parent = bg

local text3 = Instance.new("TextLabel")
text3.Size = UDim2.new(0, 700, 0, 40)
text3.Position = UDim2.new(0.5, -350, 0.58, 0)
text3.BackgroundTransparency = 1
text3.Text = "https://discord.gg/AbUb7rzew"
text3.TextColor3 = Color3.fromRGB(0, 255, 255)
text3.TextScaled = true
text3.Font = Enum.Font.GothamMedium
text3.TextStrokeTransparency = 0
text3.Parent = bg

task.spawn(function()
    while gui.Parent do
        TweenService:Create(text1, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            Position = UDim2.new(0.5, -300, 0.3, 10),
            TextColor3 = Color3.fromRGB(255, 100, 100)
        }):Play()
        task.wait(0.8)
        TweenService:Create(text1, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            Position = UDim2.new(0.5, -300, 0.3, 0),
            TextColor3 = Color3.fromRGB(255, 0, 0)
        }):Play()
        task.wait(0.8)
    end
end)

task.spawn(function()
    while gui.Parent do
        TweenService:Create(text2, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            TextTransparency = 0.3,
            TextColor3 = Color3.fromRGB(255, 255, 150)
        }):Play()
        task.wait(0.6)
        TweenService:Create(text2, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            TextTransparency = 0,
            TextColor3 = Color3.fromRGB(255, 255, 0)
        }):Play()
        task.wait(0.6)
    end
end)

task.spawn(function()
    while gui.Parent do
        TweenService:Create(text3, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            Position = UDim2.new(0.5, -350, 0.58, -8),
            TextColor3 = Color3.fromRGB(150, 255, 255)
        }):Play()
        task.wait(1)
        TweenService:Create(text3, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            Position = UDim2.new(0.5, -350, 0.58, 0),
            TextColor3 = Color3.fromRGB(0, 255, 255)
        }):Play()
        task.wait(1)
    end
end)

local spinner = Instance.new("TextLabel")
spinner.Size = UDim2.new(0, 100, 0, 100)
spinner.Position = UDim2.new(0.5, -50, 0.72, 0)
spinner.BackgroundTransparency = 1
spinner.Text = "◐"
spinner.TextColor3 = Color3.fromRGB(0, 255, 255)
spinner.TextScaled = true
spinner.Font = Enum.Font.GothamBlack
spinner.Parent = bg

task.spawn(function()
    local frames = {"◐", "◓", "◑", "◒"}
    local i = 1
    while gui.Parent do
        spinner.Text = frames[i]
        i = i % #frames + 1
        task.wait(0.15)
    end
end)

task.wait(10)

local fadeOut = TweenService:Create(bg, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
    BackgroundTransparency = 1
})
fadeOut:Play()

for _, v in pairs(bg:GetDescendants()) do
    if v:IsA("TextLabel") then
        TweenService:Create(v, TweenInfo.new(1), {TextTransparency = 1}):Play()
    end
end

fadeOut.Completed:Wait()
gui:Destroy()
