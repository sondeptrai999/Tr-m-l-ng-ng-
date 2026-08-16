-- ==========================================
-- SCRIPT FIX LAG + MENU VIỀN CẦU VỒNG (by nOD0MuXQTVN)
-- "Thích lọ giờ Ngọ" + Hiệu ứng Thanh Load
-- ==========================================

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Lighting = game:GetService("Lighting")
local Terrain = workspace:FindFirstChildOfClass("Terrain")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Camera = Workspace.CurrentCamera
local TweenService = game:GetService("TweenService")

-- Xóa menu cũ nếu có để tránh trùng lặp
if CoreGui:FindFirstChild("LagFixerMenu_nOD0MuXQTVN") then
    CoreGui.LagFixerMenu_nOD0MuXQTVN:Destroy()
end

-- Tạo ScreenGui chứa Menu
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LagFixerMenu_nOD0MuXQTVN"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

-- Tạo khung bo góc chứa nút để làm hiệu ứng viền cầu vồng
local Frame = Instance.new("Frame")
Frame.Parent = ScreenGui
Frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Frame.Position = UDim2.new(0, 20, 0, 50)
Frame.Size = UDim2.new(0, 184, 0, 64)
Frame.Active = true
Frame.Draggable = true

-- Tạo hiệu ứng chuyển màu cầu vồng cho viền khung
task.spawn(function()
    while Frame and Frame.Parent do
        for i = 0, 1, 0.005 do
            if not Frame or not Frame.Parent then break end
            Frame.BackgroundColor3 = Color3.fromHSV(i, 1, 1)
            task.wait(0.03)
        end
    end
end)

-- Tạo nút bấm chính bên trong khung
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleButton"
ToggleBtn.Parent = Frame
ToggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ToggleBtn.BorderSizePixel = 0
ToggleBtn.Position = UDim2.new(0, 2, 0, 2)
ToggleBtn.Size = UDim2.new(0, 180, 0, 40)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Text = "Thích lọ giờ Ngọ: TẮT"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
ToggleBtn.TextSize = 13

-- Tạo nhãn phụ đề tên tác giả bên dưới nút
local CreditLabel = Instance.new("TextLabel")
CreditLabel.Parent = ToggleBtn
CreditLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
CreditLabel.BackgroundTransparency = 0.5
CreditLabel.Position = UDim2.new(0, 0, 1, 0)
CreditLabel.Size = UDim2.new(0, 180, 0, 18)
CreditLabel.Font = Enum.Font.Gotham
CreditLabel.Text = "by nOD0MuXQTVN"
CreditLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
CreditLabel.TextSize = 11

-- Tạo thanh load (Loading Bar nằm phía dưới nút)
local LoadingBarBg = Instance.new("Frame")
LoadingBarBg.Name = "LoadingBarBg"
LoadingBarBg.Parent = Frame
LoadingBarBg.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
LoadingBarBg.BorderSizePixel = 0
LoadingBarBg.Position = UDim2.new(0, 2, 0, 44)
LoadingBarBg.Size = UDim2.new(0, 180, 0, 16)

local LoadingBarFill = Instance.new("Frame")
LoadingBarFill.Name = "LoadingBarFill"
LoadingBarFill.Parent = LoadingBarBg
LoadingBarFill.BackgroundColor3 = Color3.fromRGB(0, 255, 127)
LoadingBarFill.BorderSizePixel = 0
LoadingBarFill.Size = UDim2.new(0, 0, 1, 0)

local LoadingText = Instance.new("TextLabel")
LoadingText.Parent = LoadingBarBg
LoadingText.BackgroundTransparency = 1
LoadingText.Size = UDim2.new(1, 0, 1, 0)
LoadingText.Font = Enum.Font.GothamBold
LoadingText.Text = "Đang lọ từ từ..."
LoadingText.TextColor3 = Color3.fromRGB(255, 255, 255)
LoadingText.TextSize = 10

-- Biến trạng thái Fix Lag
local isEnabled = false
local connectionWorkspace = nil
local connectionRender = nil

-- Hàm kích hoạt Fix Lag kèm hiệu ứng chạy thanh load
local function enableFixLag()
    -- Chạy hiệu ứng thanh load "đang lọ từ từ" trong 1.5 giây
    LoadingBarFill.Size = UDim2.new(0, 0, 1, 0)
    LoadingText.Text = "Đang lọ từ từ..."
    
    local tweenInfo = TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local tween = TweenService:Create(LoadingBarFill, tweenInfo, {Size = UDim2.new(1, 0, 1, 0)})
    tween:Play()
    
    task.delay(1.5, function()
        if isEnabled then
            LoadingText.Text = "Đã lọ xong!"
        end
    end)

    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 0.9
        Lighting.ClockTime = 14
        Lighting.OutdoorAmbient = Color3.fromRGB(90, 90, 90)
        Lighting.Ambient = Color3.fromRGB(90, 90, 90)

        for _, v in pairs(Lighting:GetChildren()) do
            if v:IsA("Sky") or v:IsA("Atmosphere") or v:IsA("Clouds") or v:IsA("PostEffect") or v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("BloomEffect") then
                v:Destroy()
            end
        end

        local cleanSky = Instance.new("Sky")
        cleanSky.Parent = Lighting
    end)

    pcall(function()
        if Terrain then
            Terrain.WaterWaveSize = 0
            Terrain.WaterWaveSpeed = 0
            Terrain.WaterTransparency = 1
            Terrain.WaterReflectance = 0
            sethiddenproperty(Terrain, "Decoration", false)
        end
    end)

    local function cleanInstance(v)
        pcall(function()
            if v:IsA("BasePart") then
                v.CastShadow = false
                v.Reflectance = 0
                if v.BrickColor == BrickColor.new("Bright green") or v.Color == Color3.fromRGB(0, 204, 0) then
                    v.Color = Color3.fromRGB(40, 120, 50)
                end
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") or v:IsA("Explosion") then
                v:Destroy()
            elseif v:IsA("Decal") or v:IsA("Texture") then
                v:Destroy()
            elseif v:IsA("Light") then
                v:Destroy()
            elseif v:IsA("Highlight") or v:IsA("SelectionBox") then
                v:Destroy()
            elseif v:IsA("Model") then
                local name = v.Name:lower()
                if name:find("tree") or name:find("flower") or name:find("plant") or name:find("grass") or name:find("decoration") or name:find("prop") then
                    v:Destroy()
                end
            end
        end)
    end

    for _, v in pairs(Workspace:GetDescendants()) do
        cleanInstance(v)
    end

    connectionWorkspace = Workspace.DescendantAdded:Connect(function(v)
        cleanInstance(v)
    end)

    connectionRender = RunService.RenderStepped:Connect(function()
        pcall(function()
            if Camera then
                Camera.FieldOfView = 70
            end
        end)
    end)

    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        UserSettings():GetService("UserGameSettings").SavedQualityLevel = Enum.SavedQualityLevel.Level1
    end)
end

-- Hàm tắt Fix Lag
local function disableFixLag()
    if connectionWorkspace then
        connectionWorkspace:Disconnect()
        connectionWorkspace = nil
    end
    if connectionRender then
        connectionRender:Disconnect()
        connectionRender = nil
    end
    LoadingBarFill.Size = UDim2.new(0, 0, 1, 0)
    LoadingText.Text = "Đã dừng lọ!"
end

-- Xử lý sự kiện khi bấm nút Toggle
ToggleBtn.MouseButton1Click:Connect(function()
    isEnabled = not isEnabled
    if isEnabled then
        ToggleBtn.Text = "Thích lọ giờ Ngọ: BẬT"
        ToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 127)
        enableFixLag()
    else
        ToggleBtn.Text = "Thích lọ giờ Ngọ: TẮT"
        ToggleBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
        disableFixLag()
    end
end)

print("Menu Viền Cầu Vồng + Thanh Load (by nOD0MuXQTVN) đã sẵn sàng!")

