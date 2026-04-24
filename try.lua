-- [[ 🍌 BANANA UNIVERSAL COMBAT GUI 🍌 ]] --
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "🍌 Banana Universal Combat",
   LoadingTitle = "Bypassing PVP Systems...",
   LoadingSubtitle = "by Banana Hub",
   ConfigurationSaving = { Enabled = false }
})

-- [[ ZMIENNE ]] --
local LPlayer = game.Players.LocalPlayer
local Mouse = LPlayer:GetMouse()
local Camera = game.Workspace.CurrentCamera

_G.SilentAim = false
_G.FOV = 150
_G.SpeedEnabled = false
_G.SpeedValue = 16
_G.AutoDead = false

-- [[ FOV CIRCLE ]] --
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.Color = Color3.fromRGB(255, 215, 0)
FOVCircle.Visible = false

-- [[ TABS ]] --
local MainTab = Window:CreateTab("Combat", 4483362458)
local MiscTab = Window:CreateTab("Movement/Misc", 4483362458)

-- [[ COMBAT TAB ]] --
MainTab:CreateToggle({
   Name = "Silent Aim",
   CurrentValue = false,
   Callback = function(Value) _G.SilentAim = Value end,
})

MainTab:CreateSlider({
   Name = "FOV Size",
   Range = {10, 600},
   Increment = 5,
   CurrentValue = 150,
   Callback = function(Value) 
      _G.FOV = Value 
      FOVCircle.Radius = Value
   end,
})

MainTab:CreateToggle({
   Name = "Show FOV",
   CurrentValue = false,
   Callback = function(Value) FOVCircle.Visible = Value end,
})

-- [[ MOVEMENT TAB ]] --
MiscTab:CreateToggle({
   Name = "Stealth Speed (Bypass)",
   CurrentValue = false,
   Callback = function(Value) _G.SpeedEnabled = Value end,
})

MiscTab:CreateSlider({
   Name = "Speed Value",
   Range = {16, 200},
   Increment = 1,
   CurrentValue = 16,
   Callback = function(Value) _G.SpeedValue = Value end,
})

MiscTab:CreateToggle({
   Name = "Anti-Stomp (Auto Dead < 5HP)",
   CurrentValue = false,
   Callback = function(Value) _G.AutoDead = Value end,
})

-- [[ LOGIKA SILENT AIM ]] --
local function GetClosest()
    local target = nil
    local dist = _G.FOV
    for _, v in pairs(game.Players:GetPlayers()) do
        if v ~= LPlayer and v.Character and v.Character:FindFirstChild("HumanoidRootPart") and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
            local pos, vis = Camera:WorldToViewportPoint(v.Character.HumanoidRootPart.Position)
            if vis then
                local mDist = (Vector2.new(pos.X, pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                if mDist < dist then
                    target = v
                    dist = mDist
                end
            end
        end
    end
    return target
end

-- [[ HOOKS ]] --
local oldNC
oldNC = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    if _G.SilentAim and method == "FindPartOnRayWithIgnoreList" and not checkcaller() then
        local t = GetClosest()
        if t then
            return t.Character.HumanoidRootPart, t.Character.HumanoidRootPart.Position, Vector3.new(0,1,0), t.Character.HumanoidRootPart.Material
        end
    end
    return oldNC(self, ...)
end)

local oldIdx
oldIdx = hookmetamethod(game, "__index", function(self, index)
    if not checkcaller() and self:IsA("Humanoid") and index == "WalkSpeed" then
        return 16 -- Serwer widzi zawsze 16 (Bypass)
    end
    return oldIdx(self, index)
end)

-- [[ MAIN LOOP ]] --
task.spawn(function()
    while task.wait() do
        -- FOV Pos
        FOVCircle.Position = Vector2.new(Mouse.X, Mouse.Y + 36)
        
        -- Speed logic
        if LPlayer.Character and LPlayer.Character:FindFirstChild("Humanoid") then
            if _G.SpeedEnabled then
                LPlayer.Character.Humanoid.WalkSpeed = _G.SpeedValue
            end
            
            -- Anti Stomp
            if _G.AutoDead and LPlayer.Character.Humanoid.Health > 0 and LPlayer.Character.Humanoid.Health < 5 then
                LPlayer.Character:BreakJoints()
            end
        end
    end
end)

Rayfield:Notify({
    Title = "Banana Universal Loaded",
    Content = "Bypasses and GUI are ready! 🍌",
    Duration = 5
})
