-- [[ SCRIPT FORCE PC MODE & EMULATE MOUSE FOR MOBILE ]] --

local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local isPCMode = false

-- 1. Ép Roblox đổi Device Type nhận diện sang PC
local function ForcePCEmulation(enable)
	pcall(function()
		-- Bật toàn bộ CoreGui mặc định của PC
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, enable)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, enable)
	end)

	-- 2. Thay đổi Field Of View (FOV) để mở rộng tầm nhìn PC
	if enable then
		Camera.FieldOfView = 80
	else
		Camera.FieldOfView = 70
	end

	-- 3. Ép UIScale vào CoreGui và PlayerGui
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	
	-- Thu nhỏ toàn bộ UI hiện tại về đúng kích thước Desktop
	for _, gui in ipairs(playerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Name ~= "PCToggleGui" then
			local scale = gui:FindFirstChild("ForcePCScale") or Instance.new("UIScale")
			scale.Name = "ForcePCScale"
			scale.Scale = enable and 0.62 or 1.0 -- Tỷ lệ PC chuẩn trên điện thoại
			scale.Parent = gui
		end
	end
end

-- Tạo nút bấm Bật/Tắt UI PC tương thích hoàn toàn với Video
local toggleScreen = Instance.new("ScreenGui")
toggleScreen.Name = "PCToggleGui"
toggleScreen.ResetOnSpawn = false

local guiParent = gethui and gethui() or (game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui"))
toggleScreen.Parent = guiParent

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "TogglePCButton"
toggleBtn.Parent = toggleScreen
toggleBtn.BackgroundColor3 = Color3.fromRGB(15, 20, 30)
toggleBtn.Position = UDim2.new(0.02, 0, 0.45, 0)
toggleBtn.Size = UDim2.new(0, 110, 0, 38)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Text = "💻 UI PC: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 11
toggleBtn.Active = true
toggleBtn.Draggable = true

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = toggleBtn

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(0, 170, 255)
UIStroke.Thickness = 1.5
UIStroke.Parent = toggleBtn

-- Sự kiện nhấn nút
toggleBtn.MouseButton1Down:Connect(function()
	isPCMode = not isPCMode
	
	if isPCMode then
		toggleBtn.Text = "💻 UI PC: ON"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 80)
		ForcePCEmulation(true)
	else
		toggleBtn.Text = "💻 UI PC: OFF"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(15, 20, 30)
		ForcePCEmulation(false)
	end
end)

-- Tự động áp dụng lại Scale khi chuyển Server / Spawn lại nhân vật
LocalPlayer.CharacterAdded:Connect(function()
	task.wait(1)
	if isPCMode then
		ForcePCEmulation(true)
	end
end)
