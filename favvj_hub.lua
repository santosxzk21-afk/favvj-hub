local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "favvj hub",
   Icon = 0,
   LoadingTitle = "Carregando favvj hub para vc gulosiar",
   LoadingSubtitle = "by favvj",
   ShowText = "abrindo favvj hub",
   Theme = "AmberGlow",

   ToggleUIKeybind = "T",

   DisableRayfieldPrompts = false,
   DisableBuildWarnings = false,
   DisableScriptSearch = false,

   ConfigurationSaving = {
      Enabled = true,
      FolderName = nil,
      FileName = "favvj hub"
   },

   Discord = {
      Enabled = false,
      Invite = "noinvitelink",
      RememberJoins = true
   },

   KeySystem = true,
   KeySettings = {
      Title = "Favvj hub",
      Subtitle = "Favvj hub Key System",
      Note = "O nome do dono do script",
      FileName = "key gulosona",
      SaveKey = true,
      GrabKeyFromSite = false,
      Key = {"Davi"}
   }
})

local MainTab = Window:CreateTab("Principal", 4483362458)

-- ==================== VELOCIDADE ====================
local walkspeed = 16 -- valor padrão do Roblox

local SpeedSlider = MainTab:CreateSlider({
   Name = "Velocidade (1 - 10000)",
   Range = {1, 10000},
   Increment = 1,
   Suffix = "Speed",
   CurrentValue = 16,
   Flag = "SpeedSlider",
   Callback = function(value)
      walkspeed = value
      local char = game.Players.LocalPlayer.Character
      if char and char:FindFirstChildOfClass("Humanoid") then
         char.Humanoid.WalkSpeed = value
      end
   end,
})

-- Mantém a velocidade após respawn
game.Players.LocalPlayer.CharacterAdded:Connect(function(char)
   char:WaitForChild("Humanoid").WalkSpeed = walkspeed
end)

-- ==================== FLY ====================
local flying = false
local flySpeed = 50
local Connections = {}

local function startFly()
   local player = game.Players.LocalPlayer
   local char = player.Character
   if not char or not char:FindFirstChild("HumanoidRootPart") or not char:FindFirstChildOfClass("Humanoid") then return end

   local hrp = char.HumanoidRootPart
   local hum = char.Humanoid

   local bodyVelocity = Instance.new("BodyVelocity")
   bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
   bodyVelocity.Velocity = Vector3.zero
   bodyVelocity.Parent = hrp

   local bodyGyro = Instance.new("BodyGyro")
   bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
   bodyGyro.P = 10000
   bodyGyro.D = 50
   bodyGyro.Parent = hrp

   Connections.render = game:GetService("RunService").RenderStepped:Connect(function()
      local cam = workspace.CurrentCamera
      local moveVec = Vector3.zero

      if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.W) then
         moveVec = moveVec + cam.CFrame.LookVector
      end
      if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.S) then
         moveVec = moveVec - cam.CFrame.LookVector
      end
      if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.A) then
         moveVec = moveVec - cam.CFrame.RightVector
      end
      if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.D) then
         moveVec = moveVec + cam.CFrame.RightVector
      end
      if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.Space) then
         moveVec = moveVec + Vector3.new(0, 1, 0)
      end
      if game:GetService("UserInputService"):IsKeyDown(Enum.KeyCode.LeftControl) then
         moveVec = moveVec - Vector3.new(0, 1, 0)
      end

      bodyVelocity.Velocity = moveVec.Magnitude > 0 and moveVec.Unit * flySpeed or Vector3.zero
      bodyGyro.CFrame = cam.CFrame

      hum.PlatformStand = true
   end)
end

local function stopFly()
   local char = game.Players.LocalPlayer.Character
   if char and char:FindFirstChild("HumanoidRootPart") then
      for _, v in pairs(char.HumanoidRootPart:GetChildren()) do
         if v:IsA("BodyVelocity") or v:IsA("BodyGyro") then
            v:Destroy()
         end
      end
   end
   if Connections.render then
      Connections.render:Disconnect()
      Connections.render = nil
   end
   local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
   if hum then hum.PlatformStand = false end
end

local FlyToggle = MainTab:CreateToggle({
   Name = "Fly (WASD + Space/Ctrl)",
   CurrentValue = false,
   Flag = "FlyToggle",
   Callback = function(value)
      flying = value
      if flying then
         startFly()
      else
         stopFly()
      end
   end,
})

-- Slider de velocidade do fly
local FlySpeedSlider = MainTab:CreateSlider({
   Name = "Velocidade do Fly",
   Range = {1, 1000},
   Increment = 1,
   Suffix = "FlySpeed",
   CurrentValue = 50,
   Flag = "FlySpeedSlider",
   Callback = function(value)
      flySpeed = value
   end,
})

-- Desliga o fly automaticamente ao morrer/respawnar
game.Players.LocalPlayer.CharacterAdded:Connect(function()
   if flying then
      flying = false
      -- Re-sincroniza o toggle com o estado real
      FlyToggle:Set(false)
   end
end)

-- ==================== SHIFT LOCK AO PULAR (PC + CELULAR) ====================
local UIS = game:GetService("UserInputService")
local shiftNoPulo = false
local TEMPO_SHIFT = 0.11 -- quanto tempo o Shift fica apertado (se não ligar, aumenta; se atrasar, diminui)

-- vira o boneco pra onde a câmera olha (é isso que resolveu o VBL)
local function virarParaCamera()
   local char = game.Players.LocalPlayer.Character
   local hrp = char and char:FindFirstChild("HumanoidRootPart")
   local cam = workspace.CurrentCamera
   if hrp and cam then
      local olhar = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
      if olhar.Magnitude > 0 then
         hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + olhar)
      end
   end
end

-- só no PC: aperta o Shift de verdade (celular não tem Shift)
local function ligarShiftLock()
   -- celular puro (sem teclado): não tem Shift pra apertar
   if UIS.TouchEnabled and not UIS.KeyboardEnabled then return end
   -- já tá travado no centro, não faz nada
   if UIS.MouseBehavior == Enum.MouseBehavior.LockCenter then return end

   local ok, err = pcall(function()
      local VIM = game:GetService("VirtualInputManager")
      VIM:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game)
      task.wait(TEMPO_SHIFT)
      VIM:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
   end)
   if not ok then warn("[favvj hub] erro no shift lock: " .. tostring(err)) end
end

-- PC: tecla Espaço
game:GetService("ContextActionService"):BindActionAtPriority("ShiftAntesDoPulo", function(_, estado)
   if shiftNoPulo and estado == Enum.UserInputState.Begin then
      virarParaCamera()
      task.spawn(ligarShiftLock)
   end
   return Enum.ContextActionResult.Pass -- o pulo continua normal
end, false, 3000, Enum.KeyCode.Space)

-- Celular: botão de pulo da tela
UIS.JumpRequest:Connect(function()
   if shiftNoPulo and UIS.TouchEnabled then
      virarParaCamera()
   end
end)

MainTab:CreateToggle({
   Name = "Shift Lock ao pular",
   CurrentValue = false,
   Flag = "ShiftLockPulo",
   Callback = function(value)
      shiftNoPulo = value
   end,
})

Rayfield:Notify({
   Title = "favvj hub",
   Content = "Carregado com sucesso!",
   Duration = 4,
})
