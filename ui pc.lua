-- [[ SCRIPT TRANSFORM TOPBAR TO PC STYLE ]] --

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local isPCMode = false

-- Hàm biến đổi thanh Topbar điện thoại thành chuẩn PC
local function TransformTopbarToPC(enable)
	pcall(function()
		local topbarApp = CoreGui:FindFirstChild("TopBarApp") or CoreGui:FindFirstChild("RobloxGui")
		if not topbarApp then return end

		-- Tìm khung chứa thanh Topbar chính (Unibar / LeftFrame)
		for _, v in ipairs(topbarApp:GetDescendants()) do
			-- Chỉnh kích thước khung chứa icon về kiểu vuông nhẹ của PC
			if v:IsA("UICorner") then
				if enable then
					v.CornerRadius = UDim.new(0, 8) -- Bo góc vuông 8px kiểu PC thay vì hình viên thuốc (Pill shape)
				else
					v.CornerRadius = UDim.new(1, 0) -- Trở lại viên thuốc mặc định của Mobile
				end
			end

			-- Thu nhỏ kích thước thanh Topbar & Icon về đúng tỉ lệ Desktop
			if v:IsA("UIScale") and v.Name ~= "PCToggleScale" then
				if enable then
					v.Scale = 0.75 -- Tỉ lệ Icon PC nhỏ gọn
				else
					v.Scale = 1.0
				end
			end
		end
	end)
end

-- Hàm tổng hợp ép PC Mode + Topbar
local function ApplyPCMode(enable)
	-- 1. Ép hiển thị đầy đủ tính năng PC
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, enable)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, enable)
	end)

	-- 2. Đổi Topbar sang kiểu PC
	TransformTopbarToPC(enable)

	-- 3. Mở rộng Camera FOV
	Camera.FieldOfView = enable and 82 or 70

	-- 4. Thu nhỏ giao diện chung trong PlayerGui
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	for _, gui in ipairs(playerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Name ~= "PCToggleGui" then
			local scale = gui:FindFirstChild("ForcePCScale") or Instance.new("UIScale")
			scale.Name = "ForcePCScale"
			scale.Scale = enable and 0.65 or 1.0
			scale.Parent = gui
		end
	end
end

-- Tạo nút công tắc (Toggle)
local toggleScreen = Instance.new("ScreenGui")
toggleScreen.Name = "PCToggleGui"
toggleScreen.ResetOnSpawn = false

local guiParent = gethui and gethui() or (CoreGui or LocalPlayer:WaitForChild("PlayerGui"))
toggleScreen.Parent = guiParent

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "TogglePCButton"
toggleBtn.Parent = toggleScreen
toggleBtn.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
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

toggleBtn.MouseButton1Down:Connect(function()
	isPCMode = not isPCMode
	if isPCMode then
		toggleBtn.Text = "💻 UI PC: ON"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 80)
		ApplyPCMode(true)
	else
		toggleBtn.Text = "💻 UI PC: OFF"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
		ApplyPCMode(false)
	end
end)
