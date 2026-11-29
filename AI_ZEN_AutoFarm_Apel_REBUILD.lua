-- AI ZEN | AUTO FARM APEL (REBUILD)
-- Mobile GUI: drag, minimize, START/STOP.
-- Catatan: hanya bekerja jika game memakai ProximityPrompt dan executor
-- menyediakan fireproximityprompt. Nama prompt harus cocok dengan CONFIG.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Player = Players.LocalPlayer

--========================
-- CONFIG
--========================
local TREE_COOLDOWN = 4
local APPLE_SCAN_SECONDS = 18
local MOVE_TIMEOUT = 8
local ARRIVE_DISTANCE = 8

local TREE_WORDS = {"pohon", "tree"}
local APPLE_WORDS = {"apel", "apple"}
local PICKUP_WORDS = {"ambil", "collect", "pickup"}

--========================
-- GUI
--========================
local PlayerGui = Player:WaitForChild("PlayerGui")

pcall(function()
    local old = PlayerGui:FindFirstChild("AIZEN_AutoFarmApel")
    if old then old:Destroy() end
end)

pcall(function()
    local old = game:GetService("CoreGui"):FindFirstChild("AIZEN_AutoFarmApel")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "AIZEN_AutoFarmApel"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Pasang ke PlayerGui terlebih dahulu agar lebih mudah terlihat di mobile.
local parented = pcall(function()
    gui.Parent = PlayerGui
end)
if not parented or not gui.Parent then
    pcall(function()
        gui.Parent = game:GetService("CoreGui")
    end)
end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(310, 270)
main.Position = UDim2.new(0.5, -155, 0.5, -135)
main.BackgroundColor3 = Color3.fromRGB(13, 10, 25)
main.BorderSizePixel = 0
main.Active = true
main.Visible = true
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(151, 54, 255)
stroke.Thickness = 2
stroke.Parent = main

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 52)
header.BackgroundColor3 = Color3.fromRGB(34, 17, 60)
header.BorderSizePixel = 0
header.Active = true
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(13, 0)
title.Size = UDim2.new(1, -105, 1, 0)
title.Font = Enum.Font.GothamBold
title.Text = "✦ AI ZEN | AUTO FARM APEL"
title.TextColor3 = Color3.fromRGB(230, 205, 255)
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(34, 30)
mini.Position = UDim2.new(1, -43, 0, 11)
mini.BackgroundColor3 = Color3.fromRGB(105, 45, 175)
mini.Text = "—"
mini.TextColor3 = Color3.new(1, 1, 1)
mini.Font = Enum.Font.GothamBold
mini.TextSize = 18
mini.Parent = header
Instance.new("UICorner", mini).CornerRadius = UDim.new(0, 8)

local status = Instance.new("TextLabel")
status.Name = "Status"
status.BackgroundTransparency = 1
status.Position = UDim2.fromOffset(14, 61)
status.Size = UDim2.new(1, -28, 0, 27)
status.Font = Enum.Font.GothamBold
status.Text = "STATUS : STOP"
status.TextColor3 = Color3.fromRGB(255, 95, 115)
status.TextSize = 14
status.Parent = main

local info = Instance.new("TextLabel")
info.BackgroundColor3 = Color3.fromRGB(26, 20, 43)
info.Position = UDim2.fromOffset(14, 96)
info.Size = UDim2.new(1, -28, 0, 91)
info.Font = Enum.Font.Gotham
info.Text = "• Dekati dan aktifkan pohon\n• Cari prompt untuk mengambil apel\n• Ulangi proses secara otomatis\n• Jeda antar putaran: 4 detik"
info.TextColor3 = Color3.fromRGB(220, 210, 238)
info.TextSize = 12
info.TextXAlignment = Enum.TextXAlignment.Left
info.TextYAlignment = Enum.TextYAlignment.Center
info.Parent = main
Instance.new("UICorner", info).CornerRadius = UDim.new(0, 10)

local function makeButton(label, color, xScale, xOffset)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.5, -21, 0, 42)
    b.Position = UDim2.new(xScale, xOffset, 0, 200)
    b.BackgroundColor3 = color
    b.Text = label
    b.TextColor3 = Color3.new(1, 1, 1)
    b.TextSize = 14
    b.Font = Enum.Font.GothamBold
    b.Parent = main
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    return b
end

local startButton = makeButton("▶  START", Color3.fromRGB(123, 39, 220), 0, 14)
local stopButton = makeButton("■  STOP", Color3.fromRGB(170, 35, 62), 0.5, 7)

local footer = Instance.new("TextLabel")
footer.BackgroundTransparency = 1
footer.Position = UDim2.new(0, 8, 1, -22)
footer.Size = UDim2.new(1, -16, 0, 15)
footer.Font = Enum.Font.Gotham
footer.Text = "Geser menu dari bagian header"
footer.TextColor3 = Color3.fromRGB(155, 135, 180)
footer.TextSize = 10
footer.Parent = main

-- Drag mouse + touch
local dragging = false
local dragStart, startPos
local dragInput

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

local minimized = false
mini.MouseButton1Click:Connect(function()
    minimized = not minimized
    info.Visible = not minimized
    status.Visible = not minimized
    startButton.Visible = not minimized
    stopButton.Visible = not minimized
    footer.Visible = not minimized
    main.Size = minimized and UDim2.fromOffset(230, 52) or UDim2.fromOffset(310, 270)
    title.Text = minimized and "✦ AI ZEN" or "✦ AI ZEN | AUTO FARM APEL"
    mini.Text = minimized and "+" or "—"
end)

--========================
-- FARM LOGIC
--========================
local running = false

local function setStatus(message, active)
    status.Text = "STATUS : " .. message
    status.TextColor3 = active and Color3.fromRGB(90, 255, 160)
        or Color3.fromRGB(255, 95, 115)
end

local function getCharacter()
    local char = Player.Character or Player.CharacterAdded:Wait()
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    return hum, root
end

local function containsAny(value, words)
    value = string.lower(value or "")
    for _, word in ipairs(words) do
        if string.find(value, word, 1, true) then
            return true
        end
    end
    return false
end

local function promptLabel(prompt)
    local parentName = prompt.Parent and prompt.Parent.Name or ""
    return (prompt.Name .. " " .. prompt.ActionText .. " "
        .. prompt.ObjectText .. " " .. parentName):lower()
end

local function promptPosition(prompt)
    local obj = prompt.Parent
    if not obj then return nil end
    if obj:IsA("Attachment") then obj = obj.Parent end
    if obj and obj:IsA("BasePart") then return obj.Position end
    if obj and obj:IsA("Model") then
        local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
        if part then return part.Position end
    end
    local model = obj and obj:FindFirstAncestorOfClass("Model")
    if model then
        local part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
        if part then return part.Position end
    end
    return nil
end

local function allPrompts()
    local result = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled then
            table.insert(result, obj)
        end
    end
    return result
end

local function moveNear(prompt)
    local hum, root = getCharacter()
    local pos = promptPosition(prompt)
    if not hum or not root or not pos then return false end

    if (root.Position - pos).Magnitude > ARRIVE_DISTANCE then
        hum:MoveTo(pos)
        local started = os.clock()
        repeat
            task.wait(0.2)
            if not running then return false end
            hum, root = getCharacter()
            if not hum or not root then return false end
        until (root.Position - pos).Magnitude <= ARRIVE_DISTANCE
            or os.clock() - started >= MOVE_TIMEOUT
    end
    return (root.Position - pos).Magnitude <= ARRIVE_DISTANCE
end

local function activatePrompt(prompt)
    if not running or not prompt or not prompt.Parent or not prompt.Enabled then
        return false
    end
    if not moveNear(prompt) then return false end

    if typeof(fireproximityprompt) == "function" then
        local ok = pcall(function()
            fireproximityprompt(prompt)
        end)
        task.wait(0.35)
        return ok
    end
    setStatus("FUNGSI PROMPT TIDAK DIDUKUNG", false)
    return false
end

local function findTree()
    for _, prompt in ipairs(allPrompts()) do
        if containsAny(promptLabel(prompt), TREE_WORDS) then
            return prompt
        end
    end
    return nil
end

local function findApples()
    local result = {}
    for _, prompt in ipairs(allPrompts()) do
        local label = promptLabel(prompt)
        if containsAny(label, APPLE_WORDS)
            and containsAny(label, PICKUP_WORDS)
            and not containsAny(label, TREE_WORDS) then
            table.insert(result, prompt)
        end
    end
    return result
end

startButton.MouseButton1Click:Connect(function()
    running = true
    setStatus("AKTIF", true)
end)

stopButton.MouseButton1Click:Connect(function()
    running = false
    setStatus("STOP", false)
end)

task.spawn(function()
    while gui.Parent do
        if running then
            setStatus("MENCARI POHON...", true)
            local tree = findTree()

            if tree then
                setStatus("MENUJU POHON...", true)
                if activatePrompt(tree) then
                    setStatus("MENCARI APEL...", true)
                    local started = os.clock()

                    repeat
                        if not running then break end
                        local apples = findApples()
                        for _, apple in ipairs(apples) do
                            if not running then break end
                            if apple.Parent and apple.Enabled then
                                setStatus("MENGAMBIL APEL...", true)
                                activatePrompt(apple)
                            end
                        end
                        task.wait(0.5)
                    until os.clock() - started >= APPLE_SCAN_SECONDS or not running

                    if running then
                        setStatus("MENUNGGU 4 DETIK...", true)
                        task.wait(TREE_COOLDOWN)
                    end
                else
                    if running then
                        setStatus("GAGAL MENDEKATI POHON", false)
                        task.wait(1)
                    end
                end
            else
                setStatus("PROMPT POHON TIDAK DITEMUKAN", false)
                task.wait(2)
            end
        else
            task.wait(0.25)
        end
    end
end)

setStatus("STOP", false)
