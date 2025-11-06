local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local PlayersService = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = PlayersService.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- CONFIG
local FOLLOW_DISTANCE = 5
local VERTICAL_OFFSET = 0
local FOLLOW_SPEED = 18
local RETURN_TWEEN_TIME = 0.25
local RETURN_DISTANCE = 500
local HEALTH_LOW = 0.2
local HEALTH_RECOVER = 0.6
local SAFE_TELE_DIST = 500
local SAFE_PART_HEIGHT = 200
local SAFE_PART_SIZE = Vector3.new(50,1,50)

-- GUI helper
local function Create(ClassName, Props)
	local o=Instance.new(ClassName)
	for k,v in pairs(Props or {}) do o[k]=v end
	return o
end

-- GUI
local ScreenGui=Create("ScreenGui",{Name="TP_GUI",ResetOnSpawn=false,Parent=PlayerGui})
local MainFrame=Create("Frame",{Size=UDim2.new(0,300,0,300),Position=UDim2.new(0.5,0,0.5,0),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.fromRGB(25,25,45),Visible=false,Parent=ScreenGui})
Create("UICorner",{CornerRadius=UDim.new(0,10),Parent=MainFrame})
Create("UIStroke",{Color=Color3.fromRGB(255,255,255),Thickness=2,Transparency=0.5,Parent=MainFrame})

local Scroll=Create("ScrollingFrame",{Position=UDim2.new(0,5,0,5),Size=UDim2.new(1,-10,1,-10),BackgroundTransparency=1,ScrollBarThickness=8,Parent=MainFrame})
local List=Create("UIListLayout",{Padding=UDim.new(0,5),Parent=Scroll})
List:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	Scroll.CanvasSize=UDim2.new(0,0,0,List.AbsoluteContentSize.Y)
end)

-- Buttons
local TeleportButton=Create("TextButton",{Size=UDim2.new(1,-10,0,40),Text="Teleport Player",Font=Enum.Font.Fantasy,TextColor3=Color3.new(1,1,1),TextScaled=true,BackgroundColor3=Color3.fromRGB(0,100,150),Parent=Scroll})
local SpeedButton=Create("TextButton",{Size=UDim2.new(1,-10,0,40),Text="Speed",Font=Enum.Font.Fantasy,TextColor3=Color3.new(1,1,1),TextScaled=true,BackgroundColor3=Color3.fromRGB(50,80,120),Parent=Scroll})
local SpeedFrame=Create("Frame",{Size=UDim2.new(1,-10,0,60),BackgroundColor3=Color3.fromRGB(40,40,80),Visible=false,Parent=Scroll})
Create("UICorner",{CornerRadius=UDim.new(0,6),Parent=SpeedFrame})
local SpeedBox=Create("TextBox",{Size=UDim2.new(0.65,-5,1,-10),Position=UDim2.new(0,5,0,5),Text="16",PlaceholderText="Enter speed...",Font=Enum.Font.Fantasy,TextColor3=Color3.new(1,1,1),TextScaled=true,BackgroundColor3=Color3.fromRGB(30,30,60),Parent=SpeedFrame})
Create("UICorner",{CornerRadius=UDim.new(0,6),Parent=SpeedBox})
local ConfirmSpeed=Create("TextButton",{Size=UDim2.new(0.3,-5,1,-10),Position=UDim2.new(0.7,0,0,5),Text="Confirm",Font=Enum.Font.Fantasy,TextColor3=Color3.new(1,1,1),TextScaled=true,BackgroundColor3=Color3.fromRGB(0,150,150),Parent=SpeedFrame})
Create("UICorner",{CornerRadius=UDim.new(0,6),Parent=ConfirmSpeed})

SpeedButton.MouseButton1Click:Connect(function() SpeedFrame.Visible=not SpeedFrame.Visible end)
SpeedBox.Focused:Connect(function() SpeedBox.Text="" end)
ConfirmSpeed.MouseButton1Click:Connect(function()
	local char=LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
	local hum=char:FindFirstChildOfClass("Humanoid")
	if hum then
		local val=tonumber(SpeedBox.Text)
		if val and val>=1 and val<=300 then
			hum.WalkSpeed=val
			SpeedButton.Text="Speed: "..val
			SpeedButton.BackgroundColor3=Color3.fromRGB(0,180,80)
			SpeedFrame.Visible=false
		else
			SpeedBox.Text="⚠ Enter speed..."
		end
	end
end)

-- Teleport frame
local TeleFrame=Create("Frame",{Size=UDim2.new(0,200,0,200),BackgroundColor3=Color3.fromRGB(8,8,70),Position=UDim2.new(1,10,0,0),Visible=false,Parent=MainFrame})
Create("UICorner",{CornerRadius=UDim.new(0,8),Parent=TeleFrame})
local RefreshButton=Create("TextButton",{Text="Refresh",Size=UDim2.new(1,0,0,30),BackgroundColor3=Color3.new(1,1,1),TextScaled=true,Font=Enum.Font.DenkOne,Parent=TeleFrame})
Create("UICorner",{CornerRadius=UDim.new(0,5),Parent=RefreshButton})
local PlayerScroll=Create("ScrollingFrame",{Size=UDim2.new(1,0,1,-70),Position=UDim2.new(0,0,0,30),BackgroundTransparency=1,ScrollBarThickness=8,Parent=TeleFrame})
local PlayerListLayout=Create("UIListLayout",{Padding=UDim.new(0,5),Parent=PlayerScroll})
PlayerListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	PlayerScroll.CanvasSize=UDim2.new(0,0,0,PlayerListLayout.AbsoluteContentSize.Y)
end)
local SelectedLabel=Create("TextLabel",{Size=UDim2.new(1,-10,0,30),Position=UDim2.new(0,5,0,0),Text="Selected: None",Font=Enum.Font.Fantasy,TextScaled=true,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(60,60,60),Parent=TeleFrame})
Create("UICorner",{CornerRadius=UDim.new(0,6),Parent=SelectedLabel})
local LockButton=Create("TextButton",{Size=UDim2.new(0,90,0,40),Position=UDim2.new(0,5,1,-65),Text="Lock: OFF",Font=Enum.Font.Fantasy,TextScaled=true,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(80,80,80),Parent=TeleFrame})
Create("UICorner",{CornerRadius=UDim.new(0,6),Parent=LockButton})
local TPButton=Create("TextButton",{Size=UDim2.new(0,90,0,40),Position=UDim2.new(0,105,1,-65),Text="TP",Font=Enum.Font.Fantasy,TextScaled=true,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(0,150,150),Parent=TeleFrame})
Create("UICorner",{CornerRadius=UDim.new(0,6),Parent=TPButton})

-- State
local IsLocked=false
local LockedPlayer=nil
local PrevCFrame=nil
local IsRetreating=false
local SafePart=nil

-- compute behind
local function computeBehindPosition(root)
	local cf=root.CFrame
	local vel=root.AssemblyLinearVelocity
	local forward=cf.LookVector
	local velMag=vel.Magnitude
	if velMag>1 then
		local moveDir=vel.Unit
		if moveDir:Dot(forward)<-0.5 then forward=-forward end
	end
	return Vector3.new(root.Position.X, root.Position.Y+VERTICAL_OFFSET, root.Position.Z) - forward*FOLLOW_DISTANCE
end

-- Lock toggle
LockButton.MouseButton1Click:Connect(function()
	if not LockedPlayer then return end
	IsLocked=not IsLocked
	LockButton.Text="Lock"..(IsLocked and ": ON" or ": OFF")
	if not IsLocked and SafePart then
		SafePart:Destroy()
		SafePart=nil
	end
end)

-- TP Button
TPButton.MouseButton1Click:Connect(function()
	if LockedPlayer and LockedPlayer.Character then
		local t=LockedPlayer.Character
		local myChar=LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
		local myRoot=myChar and myChar:FindFirstChild("HumanoidRootPart")
		if t and myRoot then
			local head=t:FindFirstChild("Head")
			local pos=head and (head.Position+Vector3.new(0,2.2,0)) or (t:FindFirstChild("HumanoidRootPart") and t.HumanoidRootPart.Position+Vector3.new(0,3.5,0))
			if pos then myRoot.CFrame=CFrame.new(pos) end
		end
	end
end)

-- FOLLOW
RunService.RenderStepped:Connect(function(dt)
	if IsLocked and LockedPlayer and LockedPlayer.Character and not IsRetreating then
		local targetRoot=LockedPlayer.Character:FindFirstChild("HumanoidRootPart")
		local myChar=LocalPlayer.Character
		if targetRoot and myChar and myChar:FindFirstChild("HumanoidRootPart") then
			local myRoot=myChar.HumanoidRootPart
			local desiredPos=computeBehindPosition(targetRoot)
			local alpha=math.clamp(FOLLOW_SPEED*dt,0,1)
			local newPos=myRoot.Position:Lerp(desiredPos,alpha)
			myRoot.CFrame=CFrame.lookAt(newPos,targetRoot.Position)
			myRoot.AssemblyLinearVelocity=Vector3.zero
			myRoot.AssemblyAngularVelocity=Vector3.zero
			local h=myChar:FindFirstChildOfClass("Humanoid")
			if h then h.PlatformStand = false end -- fix: vẫn di chuyển
		end
	end
end)

-- Retreat / safe teleport
RunService.Heartbeat:Connect(function()
	local myChar = LocalPlayer.Character
	if not myChar then return end
	local myHum = myChar:FindFirstChildOfClass("Humanoid")
	local myRoot = myChar:FindFirstChild("HumanoidRootPart")
	if myHum and myRoot and LockedPlayer and LockedPlayer.Character and IsLocked then
		local hpRatio = myHum.Health / myHum.MaxHealth
		local targetRoot = LockedPlayer.Character:FindFirstChild("HumanoidRootPart")

		if hpRatio <= HEALTH_LOW and not IsRetreating then
			IsRetreating = true
			PrevCFrame = myRoot.CFrame
			local dir = (myRoot.Position - targetRoot.Position).Unit
			local safePos = myRoot.Position + dir * SAFE_TELE_DIST + Vector3.new(0, SAFE_PART_HEIGHT, 0)
			myRoot.CFrame = CFrame.new(safePos)

			if SafePart then SafePart:Destroy() end
			SafePart = Instance.new("Part")
			SafePart.Size = SAFE_PART_SIZE
			SafePart.Anchored = true
			SafePart.Position = safePos - Vector3.new(0,0.5,0)
			SafePart.Parent = workspace
			myHum.PlatformStand=false

		elseif IsRetreating and targetRoot then
			local dist = (myRoot.Position - targetRoot.Position).Magnitude
			if dist < FOLLOW_DISTANCE + 5 then
				local randomOffset = Vector3.new(math.random(-SAFE_TELE_DIST, SAFE_TELE_DIST),0,math.random(-SAFE_TELE_DIST, SAFE_TELE_DIST))
				local newPos = myRoot.Position + randomOffset
				myRoot.CFrame=CFrame.new(newPos)
				if SafePart then SafePart.Position = newPos - Vector3.new(0,0.5,0) end
			end

		elseif IsRetreating and hpRatio >= HEALTH_RECOVER then
			IsRetreating=false
			if PrevCFrame then myRoot.CFrame=PrevCFrame PrevCFrame=nil end
			if SafePart then SafePart:Destroy() SafePart=nil end
			myHum.PlatformStand=false
		end
	end
end)

-- Player list
local function UpdatePlayerList()
	for _,c in ipairs(PlayerScroll:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	local players=PlayersService:GetPlayers()
	if #players<=1 then
		Create("TextButton",{Size=UDim2.new(1,-10,0,40),Text="No other players online",TextScaled=true,BackgroundColor3=Color3.fromRGB(50,50,50),Parent=PlayerScroll})
		return
	end
	for _,p in ipairs(players) do
		if p~=LocalPlayer then
			local b=Create("TextButton",{Size=UDim2.new(1,-10,0,40),Text=p.DisplayName or p.Name,TextScaled=true,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(60,60,60),Parent=PlayerScroll})
			Create("UICorner",{CornerRadius=UDim.new(0,6),Parent=b})
			b.MouseButton1Click:Connect(function()
				LockedPlayer=p
				SelectedLabel.Text="Selected: "..(p.DisplayName or p.Name)
			end)
		end
	end
end
RefreshButton.MouseButton1Click:Connect(UpdatePlayerList)
UpdatePlayerList()

TeleportButton.MouseButton1Click:Connect(function()
	TeleFrame.Visible=not TeleFrame.Visible
	SpeedFrame.Visible=false
end)

local ToggleButton=Create("ImageButton",{Size=UDim2.new(0,50,0,50),Position=UDim2.new(0.285,0,0.918,0),AnchorPoint=Vector2.new(0.5,0.5),Image="rbxassetid://12040292231",Transparency=1,Parent=ScreenGui})
ToggleButton.MouseButton1Click:Connect(function()
	MainFrame.Visible=not MainFrame.Visible
end)
