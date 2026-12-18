local Players = game:GetService("Players")

local UIHelpers = {}
UIHelpers.Background = Color3.fromRGB(12, 16, 38)
UIHelpers.Panel = Color3.fromRGB(22, 28, 58)
UIHelpers.Cyan = Color3.fromRGB(100, 225, 255)
UIHelpers.Purple = Color3.fromRGB(190, 120, 255)
UIHelpers.Gold = Color3.fromRGB(255, 215, 110)
UIHelpers.Text = Color3.fromRGB(235, 240, 255)
UIHelpers.Muted = Color3.fromRGB(155, 170, 205)

function UIHelpers.createGui(name)
    local gui = Instance.new("ScreenGui")
    gui.Name = name
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    return gui
end

function UIHelpers.panel(parent, name, position, size, color)
    local frame = Instance.new("Frame")
    frame.Name = name
    frame.BackgroundColor3 = color or UIHelpers.Panel
    frame.BackgroundTransparency = 0.08
    frame.BorderSizePixel = 0
    frame.Position = position
    frame.Size = size
    frame.Parent = parent
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame
    local stroke = Instance.new("UIStroke")
    stroke.Color = UIHelpers.Cyan
    stroke.Transparency = 0.55
    stroke.Thickness = 1
    stroke.Parent = frame
    return frame
end

function UIHelpers.label(parent, name, text, position, size, textSize, color, font)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.BackgroundTransparency = 1
    label.Position = position
    label.Size = size
    label.Font = font or Enum.Font.Gotham
    label.Text = text
    label.TextColor3 = color or UIHelpers.Text
    label.TextSize = textSize or 16
    label.TextWrapped = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.Parent = parent
    return label
end

function UIHelpers.button(parent, name, text, position, size, callback, color)
    local button = Instance.new("TextButton")
    button.Name = name
    button.BackgroundColor3 = color or UIHelpers.Cyan
    button.BackgroundTransparency = 0.08
    button.BorderSizePixel = 0
    button.Position = position
    button.Size = size
    button.Font = Enum.Font.GothamBold
    button.Text = text
    button.TextColor3 = UIHelpers.Background
    button.TextSize = 14
    button.TextWrapped = true
    button.AutoButtonColor = true
    button.Parent = parent
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = button
    if callback then
        button.Activated:Connect(callback)
    end
    return button
end

function UIHelpers.clear(parent)
    for _, child in ipairs(parent:GetChildren()) do
        if not child:IsA("UICorner") and not child:IsA("UIStroke") and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

return UIHelpers
