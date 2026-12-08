
local P = game:GetService("Players")
local R = game:GetService("RunService")
local LP = P.LocalPlayer

local KEY = "GHOST2026"
local EXPIRA = DateTime.fromUniversalTime(
    2026, 12, 9, 1, 42, 0
).UnixTimestamp

local function Valido()
    return workspace:GetServerTimeNow() < EXPIRA
end

if not Valido() then return end

local ESP = false
local AIM = false
local Liberado = false
local Lines = {}

local G = Instance.new("ScreenGui")
G.Name = "GhostHub"
G.ResetOnSpawn = false
G.IgnoreGuiInset = true
G.Parent = LP:WaitForChild("PlayerGui")

local F = Instance.new("Frame", G)
F.Size = UDim2.fromOffset(280, 270)
F.Position = UDim2.new(0.5,-140,0.5,-135)
F.BackgroundColor3 = Color3.fromRGB(10,15,12)
F.Active = true
F.Draggable = true

Instance.new("UICorner", F)

local S = Instance.new("UIStroke", F)
S.Color = Color3.fromRGB(0,255,100)
S.Thickness = 2

local function Botao(txt,y)
    local B = Instance.new("TextButton", F)
    B.Size = UDim2.fromOffset(240,40)
    B.Position = UDim2.fromOffset(20,y)
    B.BackgroundColor3 = Color3.fromRGB(20,35,25)
    B.TextColor3 = Color3.fromRGB(0,255,100)
    B.Font = Enum.Font.GothamBold
    B.TextSize = 16
    B.Text = txt
    Instance.new("UICorner",B)
    return B
end

local T = Instance.new("TextLabel",F)
T.Size = UDim2.new(1,0,0,50)
T.BackgroundTransparency = 1
T.Text = "GHOST HUB V2"
T.TextColor3 = Color3.fromRGB(0,255,100)
T.Font = Enum.Font.GothamBold
T.TextSize = 24

local K = Instance.new("TextBox",F)
K.Size = UDim2.fromOffset(240,40)
K.Position = UDim2.fromOffset(20,70)
K.PlaceholderText = "Digite a senha"
K.Text = ""
K.BackgroundColor3 = Color3.fromRGB(30,30,30)
K.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner",K)

local Login = Botao("LIBERAR ACESSO",130)
local E = Botao("ESP LINE: OFF",65)
local A = Botao("AIMBOT: OFF",115)
local W = Botao("WALL CHECK: ON",165)

E.Visible = false
A.Visible = false
W.Visible = false

Login.Activated:Connect(function()
    if K.Text == KEY and Valido() then
        Liberado = true
        K:Destroy()
        Login:Destroy()
        E.Visible = true
        A.Visible = true
        W.Visible = true
    else
        K.Text = ""
        K.PlaceholderText = "Senha inválida ou expirada"
    end
end)

E.Activated:Connect(function()
    ESP = not ESP
    E.Text = "ESP LINE: "..(ESP and "ON" or "OFF")
end)

A.Activated:Connect(function()
    AIM = not AIM
    A.Text = "AIMBOT: "..(AIM and "ON" or "OFF")
end)

local function Visible(char,head,cam)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances =
        LP.Character and {LP.Character} or {}

    local hit = workspace:Raycast(
        cam.CFrame.Position,
        head.Position-cam.CFrame.Position,
        params
    )

    return not hit or hit.Instance:IsDescendantOf(char)
end

P.PlayerRemoving:Connect(function(plr)
    if Lines[plr] then
        Lines[plr]:Destroy()
        Lines[plr] = nil
    end
end)

local Connection

Connection = R.RenderStepped:Connect(function()

    if not Valido() then
        ESP = false
        AIM = false
        Connection:Disconnect()
        G:Destroy()
        return
    end

    if not Liberado then return end

    local Cam = workspace.CurrentCamera
    if not Cam then return end

    local V = Cam.ViewportSize
    local Center = V/2
    local Target = nil
    local Best = 150

    for _,L in pairs(Lines) do
        L.Visible = false
    end

    for _,plr in ipairs(P:GetPlayers()) do
        if plr ~= LP and plr.Character then

            local H = plr.Character:FindFirstChild("Head")
            local Hum = plr.Character:FindFirstChildOfClass("Humanoid")

            if H and Hum and Hum.Health > 0 then

                local Pos,OnScreen =
                    Cam:WorldToViewportPoint(H.Position)

                if OnScreen then
                    local Point = Vector2.new(Pos.X,Pos.Y)

                    if ESP then
                        if not Lines[plr] then
                            local L = Instance.new("Frame",G)
                            L.AnchorPoint = Vector2.new(0.5,0.5)
                            L.BackgroundColor3 = Color3.fromRGB(0,255,100)
                            L.BorderSizePixel = 0
                            Lines[plr] = L
                        end

                        local L = Lines[plr]
                        local Start = Vector2.new(V.X/2,V.Y)
                        local Delta = Point-Start
                        local Mid = (Point+Start)/2

                        L.Size = UDim2.fromOffset(Delta.Magnitude,2)
                        L.Position = UDim2.fromOffset(Mid.X,Mid.Y)
                        L.Rotation = math.deg(math.atan2(Delta.Y,Delta.X))
                        L.Visible = true
                    end

                    local Dist = (Point-Center).Magnitude

                    if AIM and Dist < Best
                        and Visible(plr.Character,H,Cam) then
                        Best = Dist
                        Target = H
                    end
                end
            end
        end
    end

    if AIM and Target then
        Cam.CFrame = Cam.CFrame:Lerp(
            CFrame.lookAt(Cam.CFrame.Position,Target.Position),
            0.18
        )
    end
end)
