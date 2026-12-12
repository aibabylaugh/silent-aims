local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Cam = workspace.CurrentCamera

local circle = Drawing.new("Circle")
local Radius = 150
circle.Radius = Radius
circle.Thickness = 1
circle.NumSides = 64
circle.Filled = false
circle.Color = Color3.fromRGB(255, 255, 255)
circle.Transparency = 1
circle.Visible = true

RunService.RenderStepped:Connect(function()
    circle.Radius = Radius
    circle.Position = Cam.ViewportSize / 2
end)

local function GetTarget()
    local center = Cam.ViewportSize / 2
    local closestPos, closestDist = nil, Radius

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= Players.LocalPlayer then
            local char = player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then
                local screenPos, onScreen = Cam:WorldToViewportPoint(root.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                    if dist <= closestDist then
                        closestDist = dist
                        closestPos = root.Position
                    end
                end
            end
        end
    end
    return CFrame.lookAt(Cam.CFrame.Position, closestPos)
end

local ShootFunc = getsenv(game:GetService("Players").LocalPlayer.PlayerScripts.GunLocal).Shoot
local Old; Old = hookmetamethod(game, "__index", function(t, k)
    if t == Cam and k == 'CFrame' then
        if debug.info(3, 'f') == ShootFunc then
            local P = GetTarget()
            if P then
                return P
            end
        end
    end
    return Old(t, k)
end)
