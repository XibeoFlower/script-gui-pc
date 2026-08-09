-- [[ SCRIPT FIX FOV & UI PC CHO DIEN THOAI ]] --

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Lưu lại FOV mặc định của camera
local defaultFOV = Camera.FieldOfView
local isPCMode = false

-- Hàm ép giao diện & Góc nhìn PC
local function ApplyPCMode(enable)
	if enable then
		-- 1. Mở rộng góc nhìn Camera (FOV) để tạo cảm giác màn hình PC rộng
		Camera.FieldOfView = 85

		-- 2. Ép hiển thị lại Leaderboard & Chat của PC
		task.spawn(function()
			for i = 1, 5 do
				pcall(function()
					StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
					StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
					StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
					StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, true)
					StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
				end)
				task.wait(0.2)
			end
		end)

		-- 3. Gắn UIScale vào từng Gui trong PlayerGui thay vì gắn tổng
		local playerGui = LocalPlayer:WaitForChild("PlayerGui")
		for _, gui in ipairs(playerGui:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Name ~= "PCToggleGui" then
				local scale = gui:FindFirstChild("PC_Scale") or Instance.new("UIScale")
				scale.Name = "PC_Scale"
				scale.Scale = 0.65 -- Thu nhỏ UI theo tỉ lệ PC
				scale.Parent = gui
			end
		end
	else
		-- Khôi phục về mặc định của Điện thoại
		Camera.FieldOfView = defaultFOV

		local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
		if playerGui then
			for _, gui in ipairs(playerGui:GetChildren()) do
				if gui:IsA("ScreenGui") then
					local scale = gui:FindFirstChild("PC_Scale")
					if scale then
						scale:Destroy()
					end
				end
			end
		end
	end
end

-- Tạo nút Bật/Tắt UI PC tương thích mọi Executor Điện thoại
local toggleScreen = Instance.new("ScreenGui")
toggleScreen.Name = "PCToggleGui"
toggleScreen.ResetOnSpawn = false

local guiParent = gethui and gethui() or (game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui"))
toggleScreen.Parent = guiParent

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "TogglePCButton"
toggleBtn.Parent = toggleScreen
toggleBtn.BackgroundColor3 = Color3.fromRGB(25, 30, 45)
toggleBtn.Position = UDim2.new(0.05, 0, 0.3, 0)
toggleBtn.Size = UDim2.new(0, 100, 0, 40)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Text = "💻 UI PC: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.TextSize = 12
toggleBtn.Active = true
toggleBtn.Draggable = true -- Cho phép kéo thả nút bấm trên màn hình cảm ứng

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = toggleBtn

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(0, 170, 255)
UIStroke.Thickness = 2
UIStroke.Parent = toggleBtn

-- Sự kiện click bằng Touch/Button cho điện thoại
toggleBtn.Activated:Connect(function()
	isPCMode = not isPCMode
	
	if isPCMode then
		toggleBtn.Text = "💻 UI PC: ON"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 90)
		ApplyPCMode(true)
	else
		toggleBtn.Text = "💻 UI PC: OFF"
		toggleBtn.BackgroundColor3 = Color3.fromRGB(25, 30, 45)
		ApplyPCMode(false)
	end
end)

-- Giữ FOV PC không bị game tự động reset
Workspace.Changed:Connect(function(property)
	if property == "CurrentCamera" then
		Camera = Workspace.CurrentCamera
		if isPCMode then
			Camera.FieldOfView = 85
		end
	end
end)
