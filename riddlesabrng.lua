-- ============================================================
-- ============================================================
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local StarterGui = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local MAX_LOGS = 50
local dragging, dragStart, startPos
local isMinimized = false
local isClosed = false
local isArmed = false
local missedTrigger = false
local lastAttemptedCode = ""

local config = {
    wordLimit = 3,
    mode = "Normal",
    logAll = true,
    triggers = { 
        -- Riddle Triggers
        "the riddle og is :", "the riddle og is", "the riddle og is:",
        "riddle og is :", "riddle og is", "riddle og is:",
        "the riddle is:", "the riddle is :", "the riddle is...", "the riddle is", 
        "the final riddle is:", "the final riddle is...",
        "riddle is...", "riddle is:", "riddle is :", "riddle is", 
        "riddle:", "riddle :", "riddle...", "riddle!",
        "use riddle...", "use riddle:"
    }
}

local buffer = {}
local tabButtons = {}
local processedSet = {}
local lastProcessed = {}

-- UI CREATION
local oldGui = PlayerGui:FindFirstChild("WinzyRiddleSolver")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "WinzyRiddleSolver"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = PlayerGui

-- MAIN UI (320x280) - RED THEME
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 320, 0, 280)
main.Position = UDim2.new(0.5, -160, 0.5, -140)
main.BackgroundColor3 = Color3.fromRGB(25, 15, 20)
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)
local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(200, 40, 60)
stroke.Thickness = 1.5

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 25)
header.BackgroundColor3 = Color3.fromRGB(40, 20, 25)
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 1, 0)
title.Position = UDim2.new(0, 8, 0, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 11
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "WINZYY RIDDLE SOLVER"
title.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 20, 1, 0)
minBtn.Position = UDim2.new(1, -40, 0, 0)
minBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 60)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 12
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Text = "-"
minBtn.Parent = header
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 4)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 20, 1, 0)
closeBtn.Position = UDim2.new(1, -20, 0, 0)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 60)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Text = "×"
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 4)

-- Tab Bar
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -16, 0, 25)
tabBar.Position = UDim2.new(0, 8, 0, 28)
tabBar.BackgroundTransparency = 1
tabBar.Parent = main

local function makeTab(name, xPos)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.33, -3, 1, 0)
    b.Position = UDim2.new(xPos, 0, 0, 0)
    b.BackgroundColor3 = name == "MAIN" and Color3.fromRGB(180, 20, 40) or Color3.fromRGB(40, 20, 25)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = name
    b.Parent = tabBar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
    tabButtons[name] = b
    return b
end

local mainTab = makeTab("MAIN", 0)
local featTab = makeTab("FEATURES", 0.33)
local trigTab = makeTab("TRIGGERS", 0.66)

local pageContainer = Instance.new("Frame")
pageContainer.Size = UDim2.new(1, -8, 1, -58)
pageContainer.Position = UDim2.new(0, 4, 0, 55)
pageContainer.BackgroundTransparency = 1
pageContainer.Parent = main

-- MAIN PAGE
local mainPage = Instance.new("Frame")
mainPage.Size = UDim2.new(1, 0, 1, 0)
mainPage.BackgroundTransparency = 1
mainPage.Parent = pageContainer

local logFrame = Instance.new("ScrollingFrame")
logFrame.Size = UDim2.new(1, 0, 1, -50)
logFrame.BackgroundColor3 = Color3.fromRGB(15, 10, 12)
logFrame.BorderSizePixel = 0
logFrame.ScrollBarThickness = 3
logFrame.ScrollBarImageColor3 = Color3.fromRGB(200, 40, 60)
logFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
logFrame.Parent = mainPage
Instance.new("UICorner", logFrame).CornerRadius = UDim.new(0, 6)

local logLayout = Instance.new("UIListLayout", logFrame)
logLayout.Padding = UDim.new(0, 2)
logLayout.SortOrder = Enum.SortOrder.LayoutOrder

local function addLog(text, color)
    local cleanText = tostring(text)
    if #cleanText > 80 then cleanText = string.sub(cleanText, 1, 80) .. "..." end

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -10, 0, 14)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 10
    lbl.TextColor3 = color or Color3.fromRGB(200, 220, 255)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = " " .. cleanText
    lbl.Parent = logFrame

    local allLogs = {}
    for _, child in ipairs(logFrame:GetChildren()) do
        if child:IsA("TextLabel") then table.insert(allLogs, child) end
    end
    if #allLogs > MAX_LOGS then
        if allLogs[1] then allLogs[1]:Destroy() end
    end

    task.defer(function()
        if logFrame.Parent then logFrame.CanvasPosition = Vector2.new(0, math.huge) end
    end)
end

local simulateBox = Instance.new("TextBox")
simulateBox.Size = UDim2.new(1, 0, 0, 22)
simulateBox.Position = UDim2.new(0, 0, 1, -46)
simulateBox.BackgroundColor3 = Color3.fromRGB(30, 15, 20)
simulateBox.PlaceholderText = "Simulate announcement..."
simulateBox.PlaceholderColor3 = Color3.fromRGB(200, 100, 120)
simulateBox.TextColor3 = Color3.fromRGB(255, 255, 255)
simulateBox.Font = Enum.Font.Gotham
simulateBox.TextSize = 10
simulateBox.TextXAlignment = Enum.TextXAlignment.Left
simulateBox.Parent = mainPage
Instance.new("UICorner", simulateBox).CornerRadius = UDim.new(0, 4)
local simPad = Instance.new("UIPadding", simulateBox)
simPad.PaddingLeft = UDim.new(0, 5)

local actionRow = Instance.new("Frame")
actionRow.Size = UDim2.new(1, 0, 0, 22)
actionRow.Position = UDim2.new(0, 0, 1, -22)
actionRow.BackgroundTransparency = 1
actionRow.Parent = mainPage

local clearBtn = Instance.new("TextButton")
clearBtn.Size = UDim2.new(0.5, -3, 1, 0)
clearBtn.BackgroundColor3 = Color3.fromRGB(180, 20, 40)
clearBtn.Font = Enum.Font.GothamBold
clearBtn.TextSize = 10
clearBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
clearBtn.Text = "CLEAR"
clearBtn.Parent = actionRow
Instance.new("UICorner", clearBtn).CornerRadius = UDim.new(0, 4)

local sendBtn = Instance.new("TextButton")
sendBtn.Size = UDim2.new(0.5, -3, 1, 0)
sendBtn.Position = UDim2.new(0.5, 3, 0, 0)
sendBtn.BackgroundColor3 = Color3.fromRGB(180, 20, 40)
sendBtn.Font = Enum.Font.GothamBold
sendBtn.TextSize = 10
sendBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
sendBtn.Text = "SEND"
sendBtn.Parent = actionRow
Instance.new("UICorner", sendBtn).CornerRadius = UDim.new(0, 4)

-- FEATURES PAGE
local featPage = Instance.new("Frame")
featPage.Size = UDim2.new(1, 0, 1, 0)
featPage.BackgroundTransparency = 1
featPage.Visible = false
featPage.Parent = pageContainer

local wordRow = Instance.new("Frame")
wordRow.Size = UDim2.new(1, 0, 0, 25)
wordRow.BackgroundColor3 = Color3.fromRGB(40, 20, 25)
wordRow.Parent = featPage
Instance.new("UICorner", wordRow).CornerRadius = UDim.new(0, 4)

local wordLbl = Instance.new("TextLabel")
wordLbl.Size = UDim2.new(0.5, 0, 1, 0)
wordLbl.Position = UDim2.new(0, 8, 0, 0)
wordLbl.BackgroundTransparency = 1
wordLbl.Font = Enum.Font.GothamBold
wordLbl.TextSize = 10
wordLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
wordLbl.TextXAlignment = Enum.TextXAlignment.Left
wordLbl.Text = "Word Limit:"
wordLbl.Parent = wordRow

local minusBtn = Instance.new("TextButton")
minusBtn.Size = UDim2.new(0, 20, 0, 20)
minusBtn.Position = UDim2.new(1, -75, 0.5, -10)
minusBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 40)
minusBtn.Font = Enum.Font.GothamBold
minusBtn.TextSize = 10
minusBtn.Text = "-"
minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minusBtn.Parent = wordRow
Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 4)

local wordCount = Instance.new("TextLabel")
wordCount.Size = UDim2.new(0, 20, 0, 20)
wordCount.Position = UDim2.new(1, -50, 0.5, -10)
wordCount.BackgroundColor3 = Color3.fromRGB(15, 10, 12)
wordCount.Font = Enum.Font.GothamBold
wordCount.TextSize = 10
wordCount.Text = tostring(config.wordLimit)
wordCount.TextColor3 = Color3.fromRGB(255, 255, 255)
wordCount.Parent = wordRow

local plusBtn = Instance.new("TextButton")
plusBtn.Size = UDim2.new(0, 20, 0, 20)
plusBtn.Position = UDim2.new(1, -25, 0.5, -10)
plusBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 40)
plusBtn.Font = Enum.Font.GothamBold
plusBtn.TextSize = 10
plusBtn.Text = "+"
plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusBtn.Parent = wordRow
Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 4)

local logRow = Instance.new("Frame")
logRow.Size = UDim2.new(1, 0, 0, 25)
logRow.Position = UDim2.new(0, 0, 0, 32)
logRow.BackgroundColor3 = Color3.fromRGB(40, 20, 25)
logRow.Parent = featPage
Instance.new("UICorner", logRow).CornerRadius = UDim.new(0, 4)

local logLbl = Instance.new("TextLabel")
logLbl.Size = UDim2.new(0.5, 0, 1, 0)
logLbl.Position = UDim2.new(0, 8, 0, 0)
logLbl.BackgroundTransparency = 1
logLbl.Font = Enum.Font.GothamBold
logLbl.TextSize = 10
logLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
logLbl.TextXAlignment = Enum.TextXAlignment.Left
logLbl.Text = "Log All Chat:"
logLbl.Parent = logRow

local logToggleBtn = Instance.new("TextButton")
logToggleBtn.Size = UDim2.new(0, 35, 0, 18)
logToggleBtn.Position = UDim2.new(1, -43, 0.5, -9)
logToggleBtn.BackgroundColor3 = config.logAll and Color3.fromRGB(180, 20, 40) or Color3.fromRGB(60, 30, 40)
logToggleBtn.Text = config.logAll and "ON" or "OFF"
logToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
logToggleBtn.Font = Enum.Font.GothamBold
logToggleBtn.TextSize = 9
logToggleBtn.Parent = logRow
Instance.new("UICorner", logToggleBtn).CornerRadius = UDim.new(0, 4)

logToggleBtn.MouseButton1Click:Connect(function()
    config.logAll = not config.logAll
    logToggleBtn.Text = config.logAll and "ON" or "OFF"
    logToggleBtn.BackgroundColor3 = config.logAll and Color3.fromRGB(180, 20, 40) or Color3.fromRGB(60, 30, 40)
end)

local modeRow = Instance.new("Frame")
modeRow.Size = UDim2.new(1, 0, 0, 25)
modeRow.Position = UDim2.new(0, 0, 0, 64)
modeRow.BackgroundTransparency = 1
modeRow.Parent = featPage

local function makeMode(name, xPos, w)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(w, -3, 1, 0)
    b.Position = UDim2.new(xPos, 0, 0, 0)
    b.BackgroundColor3 = name == config.mode and Color3.fromRGB(180, 20, 40) or Color3.fromRGB(60, 30, 40)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 9
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = name
    b.Parent = modeRow
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
    return b
end

local normalBtn = makeMode("Normal", 0, 0.33)
local twoWordBtn = makeMode("2-Word", 0.33, 0.33)
local spamBtn = makeMode("Spam", 0.66, 0.33)

-- TRIGGERS PAGE
local trigPage = Instance.new("Frame")
trigPage.Size = UDim2.new(1, 0, 1, 0)
trigPage.BackgroundTransparency = 1
trigPage.Visible = false
trigPage.Parent = pageContainer

local addRow = Instance.new("Frame")
addRow.Size = UDim2.new(1, 0, 0, 25)
addRow.BackgroundTransparency = 1
addRow.Parent = trigPage

local addBox = Instance.new("TextBox")
addBox.Size = UDim2.new(0.7, -4, 1, 0)
addBox.BackgroundColor3 = Color3.fromRGB(40, 20, 25)
addBox.PlaceholderText = "Add new trigger..."
addBox.PlaceholderColor3 = Color3.fromRGB(200, 100, 120)
addBox.TextColor3 = Color3.fromRGB(255, 255, 255)
addBox.Font = Enum.Font.Gotham
addBox.TextSize = 10
addBox.TextXAlignment = Enum.TextXAlignment.Left
addBox.Parent = addRow
Instance.new("UICorner", addBox).CornerRadius = UDim.new(0, 4)
local addPad = Instance.new("UIPadding", addBox)
addPad.PaddingLeft = UDim.new(0, 5)

local addBtn = Instance.new("TextButton")
addBtn.Size = UDim2.new(0.3, -4, 1, 0)
addBtn.Position = UDim2.new(0.7, 4, 0, 0)
addBtn.BackgroundColor3 = Color3.fromRGB(180, 20, 40)
addBtn.Font = Enum.Font.GothamBold
addBtn.TextSize = 10
addBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
addBtn.Text = "ADD"
addBtn.Parent = addRow
Instance.new("UICorner", addBtn).CornerRadius = UDim.new(0, 4)

local trigList = Instance.new("ScrollingFrame")
trigList.Size = UDim2.new(1, 0, 1, -30)
trigList.Position = UDim2.new(0, 0, 0, 30)
trigList.BackgroundColor3 = Color3.fromRGB(15, 10, 12)
trigList.BorderSizePixel = 0
trigList.ScrollBarThickness = 2
trigList.AutomaticCanvasSize = Enum.AutomaticSize.Y
trigList.Parent = trigPage
Instance.new("UICorner", trigList).CornerRadius = UDim.new(0, 4)

local trigLayout = Instance.new("UIListLayout", trigList)
trigLayout.Padding = UDim.new(0, 2)
trigLayout.SortOrder = Enum.SortOrder.LayoutOrder

local function refreshTriggers()
    for _, child in ipairs(trigList:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    for i, trig in ipairs(config.triggers) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -8, 0, 22)
        row.BackgroundColor3 = Color3.fromRGB(40, 20, 25)
        row.Parent = trigList
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 4)
        
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -25, 1, 0)
        lbl.Position = UDim2.new(0, 5, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 9
        lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Text = trig
        lbl.Parent = row
        
        local delBtn = Instance.new("TextButton")
        delBtn.Size = UDim2.new(0, 16, 0, 16)
        delBtn.Position = UDim2.new(1, -20, 0.5, -8)
        delBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 60)
        delBtn.Font = Enum.Font.GothamBold
        delBtn.TextSize = 10
        delBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        delBtn.Text = "X"
        delBtn.Parent = row
        Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 4)
        
        delBtn.MouseButton1Click:Connect(function()
            table.remove(config.triggers, i)
            refreshTriggers()
        end)
    end
end
refreshTriggers()

addBtn.MouseButton1Click:Connect(function()
    if addBox.Text ~= "" then
        table.insert(config.triggers, addBox.Text)
        addBox.Text = ""
        refreshTriggers()
    end
end)

local function switchTab(name)
    for tabName, btn in pairs(tabButtons) do
        btn.BackgroundColor3 = Color3.fromRGB(40, 20, 25)
        btn.TextColor3 = Color3.fromRGB(150, 150, 150)
    end
    tabButtons[name].BackgroundColor3 = Color3.fromRGB(180, 20, 40)
    tabButtons[name].TextColor3 = Color3.fromRGB(255, 255, 255)

    mainPage.Visible = name == "MAIN"
    featPage.Visible = name == "FEATURES"
    trigPage.Visible = name == "TRIGGERS"
end

mainTab.MouseButton1Click:Connect(function() switchTab("MAIN") end)
featTab.MouseButton1Click:Connect(function() switchTab("FEATURES") end)
trigTab.MouseButton1Click:Connect(function() switchTab("TRIGGERS") end)

minusBtn.MouseButton1Click:Connect(function()
    config.wordLimit = math.max(1, config.wordLimit - 1)
    wordCount.Text = tostring(config.wordLimit)
    buffer = {}
end)

plusBtn.MouseButton1Click:Connect(function()
    config.wordLimit = math.min(10, config.wordLimit + 1)
    wordCount.Text = tostring(config.wordLimit)
    buffer = {}
end)

local function setMode(mode, btn)
    config.mode = mode
    normalBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 40)
    twoWordBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 40)
    spamBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 40)
    btn.BackgroundColor3 = Color3.fromRGB(180, 20, 40)
end

normalBtn.MouseButton1Click:Connect(function() setMode("Normal", normalBtn) end)
twoWordBtn.MouseButton1Click:Connect(function() setMode("2-Word", twoWordBtn) end)
spamBtn.MouseButton1Click:Connect(function() setMode("Spam", spamBtn) end)

-- ============================================================
-- AI MATH SOLVER & REDEEM LOGIC
-- ============================================================
local function cleanRichText(text)
    local clean = text:gsub("<[^>]+>", "")
    return clean:match("^%s*(.-)%s*$")
end

local function solveMath(str)
    local expr = str:lower()
    expr = expr:gsub("plus", "+")
    expr = expr:gsub("minus", "-")
    expr = expr:gsub("times", "*")
    expr = expr:gsub("multiplied by", "*")
    expr = expr:gsub("divided by", "/")
    expr = expr:gsub("x", "*")
    
    local match = expr:match("[%d%+%-%*/%s%.%(%)]+")
    if not match then return nil end
    
    if not match:match("%d") or not match:match("[%+%-%*/]") then return nil end
    
    local f, err = loadstring("return " .. match)
    if f then
        local success, res = pcall(f)
        if success and type(res) == "number" then
            if res % 1 == 0 then
                return tostring(math.floor(res))
            else
                return tostring(res)
            end
        end
    end
    return nil
end

local function redeemCode(code)
    code = code:upper()
    if processedSet[code] then return end
    processedSet[code] = true
    lastAttemptedCode = code

    addLog("Attempting: \"" .. code .. "\"", Color3.fromRGB(100, 200, 255))

    task.spawn(function()
        local codesGui = PlayerGui:FindFirstChild("Codes")
        if not codesGui then 
            addLog("Failed to Redeem Code : " .. code .. " (UI Not Found)", Color3.fromRGB(255, 100, 100))
            return 
        end
        if codesGui:IsA("ScreenGui") then codesGui.Enabled = true end
        
        local codesFrame = codesGui:FindFirstChild("Codes")
        if codesFrame and codesFrame:IsA("GuiObject") then codesFrame.Visible = true end
        
        local codeRedeem = codesFrame and codesFrame:FindFirstChild("CodeRedeem")
        local tBox = codeRedeem and codeRedeem:FindFirstChild("TextBox")
        local confirmBtn = codesFrame and codesFrame:FindFirstChild("Confirm")

        if not tBox or not confirmBtn then
            addLog("Failed to Redeem Code : " .. code .. " (UI Missing)", Color3.fromRGB(255, 100, 100))
            return
        end

        tBox.Text = code
        task.wait(0.1)

        pcall(function() confirmBtn:Activate() end)
        if firesignal then
            pcall(function() firesignal(confirmBtn.MouseButton1Click) end)
            pcall(function() firesignal(confirmBtn.Activated) end)
        end
        
        local startTime = tick()
        local foundResult = false
        while tick() - startTime < 2 and not foundResult do
            task.wait(0.1)
            for _, desc in ipairs(PlayerGui:GetDescendants()) do
                if desc:IsA("TextLabel") and desc.Visible and desc.Text ~= "" and not desc:IsDescendantOf(gui) then
                    local txt = desc.Text:lower()
                    if txt:find("you got") or txt:find("success") or txt:find("redeemed") then
                        addLog("SUCCESS: \"" .. lastAttemptedCode .. "\"", Color3.fromRGB(0, 255, 100))
                        foundResult = true
                        break
                    end
                end
            end
        end
    end)
end

-- ============================================================
-- CORE LOGIC
-- ============================================================
local function processMessage(text, senderName)
    if not text or text == "" then return end
    local cleanText = cleanRichText(text)
    if cleanText == "" then return end
    
    local lower = cleanText:lower()
    if lower:find("sold out") or lower:find("invalid") or lower:find("failed") or lower:find("expired") or lower:find("already") then
        return
    end
    
    if lastProcessed[cleanText] then return end
    lastProcessed[cleanText] = true
    task.delay(1, function() lastProcessed[cleanText] = nil end)

    local isSenderValid = false
    if senderName then
        local sLower = senderName:lower()
        if sLower:find("jumpscare") or sLower:find("devfreez") or sLower:find("ridle") or sLower:find("system") or sLower:find("sim") or sLower:find("global") then
            isSenderValid = true
        end
    end

    local matchedTrigger = false
    local codePart = cleanText
    for _, trig in ipairs(config.triggers) do
        local s, e = lower:find(trig:lower(), 1, true)
        if s then
            matchedTrigger = true
            codePart = cleanText:sub(e + 1):gsub("^[%s:;%-%.,!]+", "")
            break
        end
    end

    if isSenderValid and not matchedTrigger then
        missedTrigger = true
    end

    if isSenderValid and matchedTrigger then
        isArmed = true
        missedTrigger = false
        if codePart == "" then
            addLog("Trigger found! Waiting for riddle answer...", Color3.fromRGB(255, 200, 100))
        end
    end

    if isSenderValid and config.logAll then
        addLog(cleanText, Color3.fromRGB(150, 180, 220))
    end

    if isArmed and isSenderValid and codePart ~= "" then
        
        local mathAns = solveMath(codePart)
        if mathAns then
            addLog("Math Riddle: " .. codePart, Color3.fromRGB(255, 200, 100))
            addLog("Math Answer: " .. mathAns, Color3.fromRGB(100, 255, 150))
            redeemCode(mathAns)
            isArmed = false
            return
        end
        
        if config.mode == "Spam" then
            for word in codePart:gmatch("%S+") do
                if #word >= 1 and word:match("^[%w_%-]+$") then
                    addLog("Buffer (Spam): " .. word, Color3.fromRGB(200, 220, 255))
                    redeemCode(word)
                end
            end
            isArmed = false
            return
        end

        local targetLimit = (config.mode == "2-Word") and 2 or config.wordLimit
        for word in codePart:gmatch("%S+") do
            if #word >= 1 and word:match("^[%w_%-]+$") then
                table.insert(buffer, word)
                addLog("Buffer: " .. word, Color3.fromRGB(200, 220, 255))

                if #buffer >= targetLimit then
                    local finalCode = table.concat(buffer)
                    buffer = {}
                    isArmed = false
                    redeemCode(finalCode)
                end
            end
        end
    end
end

-- ============================================================
-- HOOKS (Notification & Global Chat)
-- ============================================================
-- 1. Hook StarterGui:SetCore
if hookfunction then
    local oldSetCore = StarterGui.SetCore
    local newSetCore
    newSetCore = hookfunction(StarterGui.SetCore, function(self, coreName, ...)
        local args = {...}
        if coreName == "SendNotification" then
            if args[1] and type(args[1]) == "table" then
                local text = args[1].Text or ""
                local title = args[1].Title or "Notif"
                if text ~= "" then
                    local lowerText = text:lower()
                    if lowerText:find("you got") or lowerText:find("success") or lowerText:find("redeemed") then
                        if lastAttemptedCode ~= "" then
                            addLog("SUCCESS: \"" .. lastAttemptedCode .. "\"", Color3.fromRGB(0, 255, 100))
                        else
                            addLog("SUCCESS: \"" .. text .. "\"", Color3.fromRGB(0, 255, 100))
                        end
                    else
                        processMessage(text, title)
                    end
                end
            end
        elseif coreName == "ChatMakeSystemMessage" then
            if args[1] and type(args[1]) == "table" then
                local text = args[1].Text or ""
                if text ~= "" then
                    local lowerText = text:lower()
                    if lowerText:find("you got") or lowerText:find("success") or lowerText:find("redeemed") then
                        if lastAttemptedCode ~= "" then
                            addLog("SUCCESS: \"" .. lastAttemptedCode .. "\"", Color3.fromRGB(0, 255, 100))
                        else
                            addLog("SUCCESS: \"" .. text .. "\"", Color3.fromRGB(0, 255, 100))
                        end
                    else
                        processMessage(text, "SYS")
                    end
                end
            end
        end
        return oldSetCore(self, coreName, ...)
    end)
end

-- 2. Hook NotificationController & Global Remote
task.spawn(function()
    local packages = ReplicatedStorage:FindFirstChild("Packages")
    local net = packages and packages:FindFirstChild("Net")
    if not net then return end
    
    for _, inst in ipairs(net:GetDescendants()) do
        if inst:IsA("RemoteEvent") then
            local ok, conns = pcall(getconnections, inst.OnClientEvent)
            if ok and type(conns) == "table" then
                for _, c in ipairs(conns) do
                    local fn = c.Function
                    if fn then
                        local src = ""
                        if debug and debug.info then
                            local ok2, s = pcall(debug.info, fn, "s")
                            if ok2 then src = s end
                        end
                        if src:find("NotificationController", 1, true) then
                            addLog("Hooked NotificationController!", Color3.fromRGB(100, 255, 150))
                            inst.OnClientEvent:Connect(function(...)
                                local args = {...}
                                for _, arg in ipairs(args) do
                                    local text = ""
                                    local sender = "SYS"
                                    if type(arg) == "string" then
                                        text = arg
                                    elseif type(arg) == "table" then
                                        text = arg.Text or arg.Message or arg.Content or arg.text or ""
                                        sender = arg.Sender or arg.SenderName or arg.Name or "SYS"
                                    end
                                    
                                    if text ~= "" then
                                        local lowerText = text:lower()
                                        if lowerText:find("you got") or lowerText:find("success") or lowerText:find("redeemed") then
                                            if lastAttemptedCode ~= "" then
                                                addLog("SUCCESS: \"" .. lastAttemptedCode .. "\"", Color3.fromRGB(0, 255, 100))
                                            else
                                                addLog("SUCCESS: \"" .. text .. "\"", Color3.fromRGB(0, 255, 100))
                                            end
                                        else
                                            processMessage(text, sender)
                                        end
                                    end
                                end
                            end)
                            return
                        end
                    end
                end
            end
        end
    end
end)

-- 3. Hook TextChatService
if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
    TextChatService.MessageReceived:Connect(function(message)
        local senderName = "SYS"
        if message.TextSource then
            local sender = Players:GetPlayerByUserId(message.TextSource.UserId)
            if sender then
                senderName = sender.Name
            elseif message.TextSource.Name then
                senderName = message.TextSource.Name
            end
        end
        
        local text = message.Text
        if text then
            local lowerText = text:lower()
            if lowerText:find("you got") or lowerText:find("success") or lowerText:find("redeemed") then
                if lastAttemptedCode ~= "" then
                    addLog("SUCCESS: \"" .. lastAttemptedCode .. "\"", Color3.fromRGB(0, 255, 100))
                else
                    addLog("SUCCESS: \"" .. text .. "\"", Color3.fromRGB(0, 255, 100))
                end
            else
                processMessage(text, senderName)
            end
        end
    end)
end

-- 4. Global UI Sniffer
local function sniffUI(obj)
    if not obj:IsA("TextLabel") and not obj:IsA("TextButton") then return end
    if obj:IsDescendantOf(gui) then return end 
    
    local text = obj.Text
    if text and text ~= "" then
        local lowerText = text:lower()
        
        if lowerText:find("sold") or lowerText:find("invalid") or lowerText:find("failed") or lowerText:find("expired") or lowerText:find("already") then return end
        if lowerText:find("your fuse") or lowerText:find("rolled") or lowerText:find("1 in") or lowerText:find("spawned!") or lowerText:find("SNAP!") or lowerText:find("Press E") then return end
        
        if lowerText:find("jumpscare") or lowerText:find("devfreez") then
            local detectedSender = "GLOBAL"
            if lowerText:find("jumpscare") then detectedSender = "Jumpscare" end
            if lowerText:find("devfreez") then detectedSender = "DEVFREEZ" end
            processMessage(text, detectedSender)
        else
            local hasTrigger = false
            for _, trig in ipairs(config.triggers) do
                if lowerText:find(trig:lower(), 1, true) then hasTrigger = true break end
            end
            if hasTrigger then
                processMessage(text, "GLOBAL")
            end
        end
    end
end

local hookedText = setmetatable({}, {__mode = "k"})
local function hookTextObj(obj)
    if not obj:IsA("TextLabel") and not obj:IsA("TextButton") then return end
    if hookedText[obj] then return end
    hookedText[obj] = true
    
    obj:GetPropertyChangedSignal("Text"):Connect(function()
        sniffUI(obj)
    end)
end

PlayerGui.DescendantAdded:Connect(function(obj) task.wait(0.1); sniffUI(obj); hookTextObj(obj) end)
pcall(function() CoreGui.DescendantAdded:Connect(function(obj) task.wait(0.1); sniffUI(obj); hookTextObj(obj) end) end)
Workspace.DescendantAdded:Connect(function(obj) task.wait(0.1); sniffUI(obj); hookTextObj(obj) end)

for _, obj in ipairs(PlayerGui:GetDescendants()) do hookTextObj(obj) end
for _, obj in ipairs(CoreGui:GetDescendants()) do hookTextObj(obj) end
for _, obj in ipairs(Workspace:GetDescendants()) do hookTextObj(obj) end

-- ============================================================
-- SIMULATE LOGIC
-- ============================================================
local function doSimulate()
    local txt = simulateBox.Text
    if txt and txt ~= "" then
        local lowerTxt = txt:lower()
        
        if lowerTxt:find(":") or lowerTxt:find("riddle") then
            local triggerPart = txt
            local s, e = lowerTxt:find(":")
            if s then
                triggerPart = txt:sub(1, e):gsub("%s+$", "")
            end
            
            local alreadyExists = false
            for _, t in ipairs(config.triggers) do
                if t:lower() == triggerPart:lower() then alreadyExists = true break end
            end
            
            if not alreadyExists then
                table.insert(config.triggers, triggerPart)
                refreshTriggers()
                addLog("Added trigger: " .. triggerPart, Color3.fromRGB(100, 255, 150))
            end
            
            isArmed = true
            missedTrigger = false
        else
            isArmed = true
        end
        
        local cleanText = cleanRichText(txt)
        lastProcessed[cleanText] = nil
        processMessage(txt, "SIM")
        
        simulateBox.Text = ""
    end
end

simulateBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then doSimulate() end
end)

-- Actions
clearBtn.MouseButton1Click:Connect(function()
    for _, c in ipairs(logFrame:GetChildren()) do
        if c:IsA("TextLabel") then c:Destroy() end
    end
    addLog("Logs cleared.", Color3.fromRGB(255, 200, 100))
end)

sendBtn.MouseButton1Click:Connect(function()
    if simulateBox.Text ~= "" then
        doSimulate()
    elseif #buffer > 0 then
        local final = table.concat(buffer):upper()
        buffer = {}
        redeemCode(final)
    end
end)

-- ============================================================
-- WINDOW CONTROLS
-- ============================================================
minBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        pageContainer.Visible = false
        tabBar.Visible = false
        TweenService:Create(main, TweenInfo.new(0.3), {Size = UDim2.new(0, 320, 0, 25)}):Play()
        minBtn.Text = "+"
    else
        TweenService:Create(main, TweenInfo.new(0.3), {Size = UDim2.new(0, 320, 0, 280)}):Play()
        task.wait(0.1)
        pageContainer.Visible = true
        tabBar.Visible = true
        minBtn.Text = "-"
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    isClosed = true
    gui:Destroy()
end)

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)

addLog("TT:winzyynocure/Waiting For Triggers...", Color3.fromRGB(100, 255, 150))
