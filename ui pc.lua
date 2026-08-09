-- [[ SCRIPT NÂNG CAP TỈ LỆ UI PC CHO ĐIỆN THOẠI ]] --

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- Bật/Thu nhỏ UI hệ thống để có giao diện như PC
local function EnablePCView()
	pcall(function()
		-- Bật lại Leaderboard (Danh sách người chơi góc phải)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
		-- Bật lại Chat góc trái
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
		-- Bật lại Emotes & Backpack
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, true)
	end)

	-- Điều chỉnh tỉ lệ UI bằng UIScale trên PlayerGui / CoreGui
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	
	-- Tìm hoặc tạo UIScale
	local uiScale = playerGui:FindFirstChild("PC_UIScale") or Instance.new("UIScale")
	uiScale.Name = "PC_UIScale"
	
	-- Màn hình PC thường có tỉ lệ UI nhỏ hơn (tầm 0.65 - 0.75 so với tỉ lệ to của Mobile)
	uiScale.Scale = 0.68
	uiScale.Parent = playerGui

	-- Áp dụng cho tất cả ScreenGui hiện có để không bị đè nút
	for _, gui in ipairs(playerGui:GetChildren()) do
		if gui:IsA("ScreenGui") then
			gui.IgnoreGuiInset = true
		end
	end
end

-- Tạo nút Toggle (Bật / Tắt UI PC) trên màn hình
local toggleScreen = Instance.new("ScreenGui")
toggleScreen.Name = "PCToggleGui"
toggleScreen.ResetOnSpawn = false

local guiContainer = gethui and gethui() or CoreGui
toggleScreen.Parent = guiContainer

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "TogglePCMode"
toggleBtn.Parent = toggleScreen
toggleBtn.BackgroundColor3 = Color3.fromRGB(20, 25, 35)
toggleBtn.Position = UDim2.new(0.02, 0, 0.4, 0)
toggleBtn.Size = UDim2.new(0, 90, 0, 35)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Text = "💻 UI PC: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 11
toggleBtn.Active = true
toggleBtn.Draggable = true -- Có thể kéo nút đi chỗ khác

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = toggleBtn

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 170, 255)
stroke.Thickness = 1.5
stroke.Parent = toggleBtn

-- Trạng thái Bật/Tắt
local isPCMode = false

toggleBtn.MouseButton1Click:Connect(function()
	isPCMode = not isPCMode
	
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	local existingScale = playerGui and playerGui:FindFirstChild("PC_UIScale")

	if isPCMode then
		toggleBtn.Text = "💻 UI PC: ON"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 80)
		EnablePCView()
	else
		toggleBtn.Text = "💻 UI PC: OFF"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(20, 25, 35)
		if existingScale then
			existingScale.Scale = 1 -- Trở về tỉ lệ Mobile mặc định
		end
	end
end)
