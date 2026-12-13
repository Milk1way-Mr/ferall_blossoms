-- ===== АВТОПЕРЕЗАПУСК ПОСЛЕ ТЕЛЕПОРТА =====
local SCRIPT_URL = "https://raw.githubusercontent.com/Milk1way-Mr/ferall_blossoms/main/feral_blossom.lua"

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local env = (getgenv and getgenv()) or _G
if env.__FERAL_BLOSSOM_BOOT then
	return
end
env.__FERAL_BLOSSOM_BOOT = true

local qot = (syn and syn.queue_on_teleport)
	or queue_on_teleport
	or (fluxus and fluxus.queue_on_teleport)
	or queueonteleport

if qot then
	local ok, err = pcall(function()
		qot('loadstring(game:HttpGet("' .. SCRIPT_URL .. '", true))()')
	end)
	if not ok then
		warn("Не удалось поставить очередь телепорта: " .. tostring(err))
	end
else
	warn("Эксплойт не поддерживает queue_on_teleport")
end
-- ===== КОНЕЦ БЛОКА, ДАЛЬШЕ ОСНОВНОЙ КОД =====

local rawScript = [==[
repeat task.wait() until game:IsLoaded() and game:GetService("Players").LocalPlayer

if _G.FeralBlossomRunning then return end
_G.FeralBlossomRunning = true

local function getQueueFn()
	return (syn and syn.queue_on_teleport)
		or queue_on_teleport
		or (fluxus and fluxus.queue_on_teleport)
		or queueonteleport
end

local function setupNextTeleport()
	local qOT = getQueueFn()
	if qOT then
		pcall(function()
			local currentCode = (getgenv and getgenv().FeralBlossomSource) or _G.FeralBlossomSource
			if currentCode then
				qOT(currentCode)
			end
		end)
	end
end

task.spawn(function()
	task.wait(1.5)
	setupNextTeleport()
end)

game:GetService("Players").LocalPlayer.OnTeleport:Connect(function()
	setupNextTeleport()
end)

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local DEFAULT_POS_A = CFrame.new(1128, 4189, 5165)
local DEFAULT_POS_B = CFrame.new(-5913, 3998, 436)

local pointA: CFrame? = DEFAULT_POS_A
local pointB: CFrame? = DEFAULT_POS_B

local THEME = {
	bgMain = Color3.fromRGB(24, 9, 16),
	bgTop = Color3.fromRGB(36, 12, 24),
	bgCard = Color3.fromRGB(29, 10, 19),
	bgBtn = Color3.fromRGB(46, 14, 29),
	borderMain = Color3.fromRGB(150, 34, 82),
	borderSub = Color3.fromRGB(105, 24, 58),
	accentSetBg = Color3.fromRGB(78, 18, 46),
	accentSetBorder = Color3.fromRGB(210, 52, 118),
	accentTpBg = Color3.fromRGB(115, 20, 62),
	accentTpBorder = Color3.fromRGB(245, 70, 142),
	textMain = Color3.fromRGB(255, 224, 238),
	textSoft = Color3.fromRGB(225, 175, 198),
	textMuted = Color3.fromRGB(165, 115, 138),
}

local function getRoot(char: Model?): BasePart?
	if not char then
		return nil
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then
		return hrp
	end
	local prim = char.PrimaryPart
	if prim and prim:IsA("BasePart") then
		return prim
	end
	return char:FindFirstChildWhichIsA("BasePart")
end

local function formatCFrame(cf: CFrame?): string
	if not cf then
		return "NOT SET"
	end
	local p = cf.Position
	return string.format("%.0f, %.0f, %.0f", p.X, p.Y, p.Z)
end

local function teleportTo(cf: CFrame?): boolean
	if not cf then
		return false
	end
	local char = LocalPlayer.Character
	local root = getRoot(char)
	if not char or not root then
		return false
	end

	pcall(function()
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		char:PivotTo(cf)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end)
	return true
end

-- === UI ===
local existing = PlayerGui:FindFirstChild("FeralBlossom")
if existing then
	existing:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FeralBlossom"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "FeralBlossom"
MainFrame.Size = UDim2.new(0, 276, 0, 178)
MainFrame.Position = UDim2.new(0, 24, 0.55, 0)
MainFrame.BackgroundColor3 = THEME.bgMain
MainFrame.BorderSizePixel = 1
MainFrame.BorderColor3 = THEME.borderMain
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 30)
TopBar.BackgroundColor3 = THEME.bgTop
TopBar.BorderSizePixel = 1
TopBar.BorderColor3 = THEME.borderSub
TopBar.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -16, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "Feral Blossom [F6]"
Title.TextColor3 = THEME.textMain
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Font = Enum.Font.Code
Title.TextSize = 13
Title.Parent = TopBar

do
	local dragging = false
	local dragStart = Vector2.zero
	local startPos = UDim2.new()

	TopBar.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = MainFrame.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			MainFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
end

local function makeRow(yPos: number, tag: string, initialCf: CFrame?, onSet: () -> CFrame?, onTp: () -> ())
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -20, 0, 54)
	row.Position = UDim2.new(0, 10, 0, yPos)
	row.BackgroundColor3 = THEME.bgCard
	row.BorderSizePixel = 1
	row.BorderColor3 = THEME.borderSub
	row.Parent = MainFrame

	local infoLbl = Instance.new("TextLabel")
	infoLbl.Size = UDim2.new(1, -16, 0, 18)
	infoLbl.Position = UDim2.new(0, 8, 0, 4)
	infoLbl.BackgroundTransparency = 1
	infoLbl.TextXAlignment = Enum.TextXAlignment.Left
	infoLbl.Font = Enum.Font.Code
	infoLbl.TextSize = 11
	infoLbl.Parent = row

	local setBtn = Instance.new("TextButton")
	setBtn.Size = UDim2.new(0.48, -6, 0, 22)
	setBtn.Position = UDim2.new(0, 8, 0, 26)
	setBtn.BackgroundColor3 = THEME.accentSetBg
	setBtn.BorderSizePixel = 1
	setBtn.BorderColor3 = THEME.accentSetBorder
	setBtn.TextColor3 = THEME.textMain
	setBtn.Font = Enum.Font.Code
	setBtn.TextSize = 11
	setBtn.Text = "SET " .. tag
	setBtn.Parent = row

	local tpBtn = Instance.new("TextButton")
	tpBtn.Size = UDim2.new(0.52, -6, 0, 22)
	tpBtn.Position = UDim2.new(0.48, 2, 0, 26)
	tpBtn.BackgroundColor3 = THEME.accentTpBg
	tpBtn.BorderSizePixel = 1
	tpBtn.BorderColor3 = THEME.accentTpBorder
	tpBtn.TextColor3 = THEME.textMain
	tpBtn.Font = Enum.Font.Code
	tpBtn.TextSize = 11
	tpBtn.Text = "TP -> " .. tag
	tpBtn.Parent = row

	local function refreshInfo(cf: CFrame?)
		infoLbl.Text = string.format("POS %s: %s", tag, formatCFrame(cf))
		infoLbl.TextColor3 = cf and THEME.textMain or THEME.textMuted
	end

	refreshInfo(initialCf)

	setBtn.MouseButton1Click:Connect(function()
		local saved = onSet()
		refreshInfo(saved)
	end)

	tpBtn.MouseButton1Click:Connect(function()
		onTp()
	end)
end

makeRow(38, "A", pointA, function()
	local char = LocalPlayer.Character
	local root = getRoot(char)
	if root then
		pointA = root.CFrame
	end
	return pointA
end, function()
	teleportTo(pointA)
end)

makeRow(98, "B", pointB, function()
	local char = LocalPlayer.Character
	local root = getRoot(char)
	if root then
		pointB = root.CFrame
	end
	return pointB
end, function()
	teleportTo(pointB)
end)

local ClearBtn = Instance.new("TextButton")
ClearBtn.Size = UDim2.new(1, -20, 0, 18)
ClearBtn.Position = UDim2.new(0, 10, 0, 155)
ClearBtn.BackgroundColor3 = THEME.bgBtn
ClearBtn.BorderSizePixel = 1
ClearBtn.BorderColor3 = THEME.borderSub
ClearBtn.TextColor3 = THEME.textSoft
ClearBtn.Font = Enum.Font.Code
ClearBtn.TextSize = 10
ClearBtn.Text = "CLEAR POINTS"
ClearBtn.Parent = MainFrame

ClearBtn.MouseButton1Click:Connect(function()
	pointA = nil
	pointB = nil
	for _, child in ipairs(MainFrame:GetChildren()) do
		if child:IsA("Frame") and child ~= TopBar then
			for _, sub in ipairs(child:GetChildren()) do
				if sub:IsA("TextLabel") then
					if string.find(sub.Text, "POS A:") then
						sub.Text = "POS A: NOT SET"
						sub.TextColor3 = THEME.textMuted
					elseif string.find(sub.Text, "POS B:") then
						sub.Text = "POS B: NOT SET"
						sub.TextColor3 = THEME.textMuted
					end
				end
			end
		end
	end
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.F6 then
		MainFrame.Visible = not MainFrame.Visible
	elseif input.KeyCode == Enum.KeyCode.Z then
		teleportTo(pointA)
	elseif input.KeyCode == Enum.KeyCode.X then
		teleportTo(pointB)
	end
end)
]==]

if getgenv then
	getgenv().FeralBlossomSource = rawScript
end
_G.FeralBlossomSource = rawScript

local qOT = (syn and syn.queue_on_teleport)
	or queue_on_teleport
	or (fluxus and fluxus.queue_on_teleport)
	or queueonteleport

if qOT then
	pcall(function()
		qOT(rawScript)
	end)
end

assert(loadstring(rawScript))()
