-- [[ 🍌 BANANA UNIVERSAL COMBAT BYPASS 🍌 ]] --
-- Ten skrypt wrzuć jako "Universal" do swojego generatora

local LPlayer = game.Players.LocalPlayer
local Mouse = LPlayer:GetMouse()
local Camera = game.Workspace.CurrentCamera

-- [[ CONFIG ]] --
_G.SilentAimEnabled = true
_G.FOVSize = 150
_G.AimPart = "HumanoidRootPart" -- Lub "Head"
_G.SpeedEnabled = true
_G.SpeedValue = 45

-- [[ FOV CIRCLE ]] --
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.Color = Color3.fromRGB(255, 215, 0)
FOVCircle.Filled = false
FOVCircle.Transparency = 1
FOVCircle.Visible = true

task.spawn(function()
    while task.wait() do
        FOVCircle.Radius = _G.FOVSize
        FOVCircle.Position = Vector2.new(Mouse.X, Mouse.Y + 36)
    end
end)

-- [[ SILENT AIM LOGIC ]] --
local function GetClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = _G.FOVSize

    for _, v in pairs(game.Players:GetPlayers()) do
        if v ~= LPlayer and v.Character and v.Character:FindFirstChild(_G.AimPart) and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
            local pos, onScreen = Camera:WorldToViewportPoint(v.Character[_G.AimPart].Position)
            if onScreen then
                local distance = (Vector2.new(pos.X, pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                if distance < shortestDistance then
                    closestPlayer = v
                    shortestDistance = distance
                end
            end
        end
    end
    return closestPlayer
end

-- [[ HOOKMETAMETHOD BYPASS ]] --
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = {...}

    if _G.SilentAimEnabled and method == "FindPartOnRayWithIgnoreList" then
        local target = GetClosestPlayer()
        if target then
            -- Podmieniamy wynik Raycasta na pozycję przeciwnika
            return target.Character[_G.AimPart], target.Character[_G.AimPart].Position, Vector3.new(0,1,0), target.Character[_G.AimPart].Material
        end
    end
    return oldNamecall(self, ...)
end)

-- [[ STEALTH SPEED (HOOK INDEX) ]] --
local oldIndex
oldIndex = hookmetamethod(game, "__index", function(self, index)
    if not checkcaller() and self:IsA("Humanoid") and index == "WalkSpeed" then
        return 16 -- Serwer widzi zawsze 16
    end
    return oldIndex(self, index)
end)

-- [[ COMBAT UTILS loop ]] --
task.spawn(function()
    while task.wait() do
        -- Speed Hack
        if _G.SpeedEnabled and LPlayer.Character and LPlayer.Character:FindFirstChild("Humanoid") then
            LPlayer.Character.Humanoid.WalkSpeed = _G.CustomSpeed or _G.SpeedValue
        end
        
        -- Bypass Auto-Dead (Jeśli chcesz szybko zginąć przy małym HP pod PVP)
        if LPlayer.Character and LPlayer.Character:FindFirstChild("Humanoid") then
            if LPlayer.Character.Humanoid.Health > 0 and LPlayer.Character.Humanoid.Health < 5 then
                 LPlayer.Character:BreakJoints() -- Szybki respawn przed "stompem"
            end
        end
    end
end)

-- [[ PROSTE ESP (Box) ]] --
local function CreateESP(p)
    local box = Drawing.new("Square")
    box.Visible = false
    box.Color = Color3.new(1, 1, 1)
    box.Thickness = 1
    box.Filled = false

    game:GetService("RunService").RenderStepped:Connect(function()
        if p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            local pos, onScreen = Camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
            if onScreen then
                box.Size = Vector2.new(1000 / pos.Z, 1500 / pos.Z)
                box.Position = Vector2.new(pos.X - box.Size.X / 2, pos.Y - box.Size.Y / 2)
                box.Visible = true
            else
                box.Visible = false
            end
        else
            box.Visible = false
        end
    end)
end

for _, v in pairs(game.Players:GetPlayers()) do
    if v ~= LPlayer then CreateESP(v) end
end
game.Players.PlayerAdded:Connect(CreateESP)

print("🍌 Banana Universal Combat Loaded!")
