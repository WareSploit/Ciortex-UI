local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Commands = require(script.Parent.commands)

local FONT = Enum.Font.Code
local COLORS = {
	GREEN = Color3.fromRGB(0, 255, 128),
	WHITE = Color3.fromRGB(240, 240, 240),
	RED   = Color3.fromRGB(255, 80, 80),
	GRAY  = Color3.fromRGB(150, 150, 150),
	DARK  = Color3.fromRGB(20, 20, 20),
}

local LOGO = [[
...::::------------::::..                                      
                                ..:------------------------------:..                                
                            .:----------------------------------------:.                            
                        ..:----------------------------------------------::.                        
                      .------------------------------------------------------.                      
                   .:----------------------------------------------------------:.                   
                 .----------------------------------------------------------------.                 
               .--------------------------------------------------------------------.               
             .------------------------------------------------------------------------.             
            :-----------------------------------::-------------------------------------:            
          .------------------------------------:    .------------------------------------.           
         :-------------------------------------      ----: ...:---------------------------:          
        --------------------------------------:     :----.     ----------------------------:         
      .---------------------------: ..::------.     ----:     :------------------------------        
     .----------------------------        ....     :=---.     --------------------------------.      
     ----------------------------:                 ..:::     :=--------------------------------      
    :----------------------------::...                       :---------------------------------:      
   :-----------------------------------.                       ..:------------------------------:    
  .-----------------------------------=:          .                .:----------------------------.   
  :------------------------------------.         :---::..            .---------------------------:  
 .-------------------------------------          ---------:.           :--------------------------. 
 :------------------------------------.         :-----------:          .--------------------------:  
.-------------------------------------          ------------=.          ---------------------------.
.------------------------------------:         .=------------.          ---------------------------.
:------------------------------------          :------------.          .---------------------------:
------------------------------------:            ...::::::.            -----------------------------
------------------------------------.                                .------------------------------ 
-----------------------------------:                              .:--------------------------------
-----------------------------------.         :---::..             :-=------------------------------- 
----------------------------------:         .---------::.           .------------------------------- 
:---------------------------------.         :-------------.           -----------------------------: 
.-------------------------------=-          ---------------.          .----------------------------.
.--------------------------.:::-:.         :---------------:           ----------------------------. 
 :------------------------.                -=--------------.          :---------------------------:  
 .-----------------------.                 ::-------------.           :---------------------------.  
  :---------------------:                      .....:....             ---------------------------:   
  .-------------------------::...                                    ----------------------------.   
   :-------------------------------.                               .----------------------------:    
    :------------------------------     .-::.                    .:----------------------------:     
     -----------------------------.     -=-=-     .:..........::-------------------------------      
     .----------------------------     .----.     :=------------------------------------------.      
       --------------------------.     :----     .-------------------------------------------.       
        :------------------------::.. .----:     :------------------------------------------         
         :---------------------------------.    .-----------------------------------------:          
          .------------------------------------:-----------------------------------------.           
            :--------------------------------------------------------------------------:             
             .------------------------------------------------------------------------.              
               .--------------------------------------------------------------------.                
                 .----------------------------------------------------------------.                  
                   .:----------------------------------------------------------:.                    
                      :------------------------------------------------------.                       
                        .::----------------------------------------------::.                         
                            .:----------------------------------------:.                             
                                ..:------------------------------:..                                 
                                      ..:::-------------::::..
]]

local function new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	inst.Parent = parent
	return inst
end

local module = {}
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

function module.start()
	local gui = new("ScreenGui", {
		Name = "CiortexUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, playerGui)

	-- LOADING WINDOW
	local loadingWindow = new("Frame", {
		Name = "LoadingWindow",
		Size = UDim2.fromScale(0.92, 0.6),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		ZIndex = 100,
	}, gui)
	new("UIStroke", {Color = Color3.fromRGB(60, 60, 60), Thickness = 1}, loadingWindow)

	local loadTopBar = new("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = COLORS.DARK,
		BorderSizePixel = 0,
		ZIndex = 101,
	}, loadingWindow)

	new("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.fromOffset(10, 0),
		BackgroundTransparency = 1,
		TextColor3 = COLORS.WHITE,
		Font = FONT,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "Ciortex UI - loading",
		ZIndex = 101,
	}, loadTopBar)

	local logoLabel = new("TextLabel", {
		Size = UDim2.new(1, -20, 1, -60),
		Position = UDim2.new(0.5, 0, 0.45, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		TextColor3 = COLORS.WHITE,
		Font = FONT,
		TextSize = 6,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = LOGO,
		TextWrapped = false,
		ZIndex = 101,
	}, loadingWindow)

	local loadingStatus = new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20),
		Position = UDim2.new(0.5, 0, 1, -20),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		TextColor3 = COLORS.GREEN,
		Font = FONT,
		TextSize = 14,
		Text = "Initializing Ciortex...",
		ZIndex = 101,
	}, loadingWindow)

	-- MAIN WINDOW
	local mainWindow = new("Frame", {
		Name = "MainWindow",
		Size = UDim2.fromScale(0.92, 0.6),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 1,
	}, gui)
	new("UIStroke", {Color = Color3.fromRGB(60, 60, 60), Thickness = 1}, mainWindow)

	local topBar = new("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = COLORS.DARK,
		BorderSizePixel = 0,
	}, mainWindow)

	new("TextLabel", {
		Size = UDim2.new(1, -44, 1, 0),
		Position = UDim2.fromOffset(10, 0),
		BackgroundTransparency = 1,
		TextColor3 = COLORS.WHITE,
		Font = FONT,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "Ciortex UI - terminal",
	}, topBar)

	local closeBtn = new("TextButton", {
		Size = UDim2.fromOffset(34, 22),
		Position = UDim2.new(1, -38, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(170, 40, 40),
		BorderSizePixel = 0,
		TextColor3 = COLORS.WHITE,
		Font = FONT,
		TextSize = 13,
		Text = "X",
		AutoButtonColor = false,
	}, topBar)

	local output = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, -65),
		Position = UDim2.fromOffset(0, 30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = Color3.fromRGB(60, 60, 60),
		CanvasSize = UDim2.new(0, 0, 0, 0),
	}, mainWindow)

	local listLayout = new("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		Padding = UDim.new(0, 2),
	}, output)

	new("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -35),
		BackgroundColor3 = Color3.fromRGB(45, 45, 45),
		BorderSizePixel = 0,
	}, mainWindow)

	local inputBar = new("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		Position = UDim2.new(0, 0, 1, -34),
		BackgroundTransparency = 1,
	}, mainWindow)

	new("TextLabel", {
		Size = UDim2.new(0.32, 0, 1, 0),
		Position = UDim2.fromOffset(10, 0),
		BackgroundTransparency = 1,
		TextColor3 = COLORS.GREEN,
		Font = FONT,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "ciortex:~$",
	}, inputBar)

	local inputBox = new("TextBox", {
		Size = UDim2.new(0.68, -24, 1, 0),
		Position = UDim2.new(0.32, 10, 0, 0),
		BackgroundTransparency = 1,
		TextColor3 = COLORS.WHITE,
		PlaceholderColor3 = COLORS.GRAY,
		Font = FONT,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		PlaceholderText = "enter command...",
		Text = "",
	}, inputBar)

	local caret = new("TextLabel", {
		Size = UDim2.fromOffset(8, 18),
		Position = UDim2.new(0.32, 10, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		TextColor3 = COLORS.GREEN,
		Font = FONT,
		TextSize = 14,
		Text = "▌",
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = false,
	}, inputBar)

	local lineOrder = 0
	local printQueue = {}
	local queueBusy = false

	local function refreshCanvas()
		local h = listLayout.AbsoluteContentSize.Y
		output.CanvasSize = UDim2.new(0, 0, 0, h)
		output.CanvasPosition = Vector2.new(0, math.max(0, h - output.AbsoluteSize.Y))
	end
	listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(refreshCanvas)

	local function print(text, color)
		table.insert(printQueue, { text = text, color = color or "GREEN" })
		if queueBusy then return end
		queueBusy = true

		while #printQueue > 0 do
			local item = table.remove(printQueue, 1)
			lineOrder += 1
			local label = new("TextLabel", {
				LayoutOrder = lineOrder,
				Size = UDim2.new(1, -10, 0, 18),
				BackgroundTransparency = 1,
				TextColor3 = COLORS[item.color] or COLORS.GREEN,
				Font = FONT,
				TextSize = 14,
				TextXAlignment = Enum.TextXAlignment.Left,
				Text = "",
			}, output)

			for i = 1, #item.text do
				label.Text = string.sub(item.text, 1, i)
				refreshCanvas()
				task.wait(0.01)
			end
			refreshCanvas()
		end
		queueBusy = false
	end

	local function clear()
		printQueue = {}
		for _, child in ipairs(output:GetChildren()) do
			if child:IsA("TextLabel") then child:Destroy() end
		end
		refreshCanvas()
	end

	local function shake()
		local orig = inputBar.Position
		for i = 1, 6 do
			inputBar.Position = UDim2.new(orig.X.Scale, orig.X.Offset + ((i % 2 == 0) and -5 or 5), orig.Y.Scale, orig.Y.Offset)
			task.wait(0.03)
		end
		inputBar.Position = orig
	end

	task.spawn(function()
		while caret.Parent do
			caret.TextTransparency = 0
			task.wait(0.5)
			caret.TextTransparency = 1
			task.wait(0.5)
		end
	end)

	inputBox:GetPropertyChangedSignal("Text"):Connect(function()
		caret.Visible = (inputBox.Text == "")
	end)

	-- DRAG
	local dragging, dragInput, dragStart, startPos = false, nil, Vector2.zero, UDim2.new()
	topBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, input.Position, mainWindow.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	topBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			mainWindow.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	-- COMMAND EXECUTION
	local function getHumanoid()
		local char = player.Character
		return char and char:FindFirstChildOfClass("Humanoid")
	end

	local ctx = {
		player = player,
		ui = { gui = gui, mainWindow = mainWindow },
		state = { flySpeed = 50, isFlying = false, isSpinning = false, flyConn = nil, spinConn = nil },
		getHumanoid = getHumanoid,
		print = print,
		clear = clear,
		shake = shake,
	}

	local function execute(raw)
		local cmdName, argStr = raw:match("^%s*(%S*)%s*(.-)%s*$")
		cmdName = string.lower(cmdName)
		if cmdName == "" then return end

		print("ciortex:~$ " .. raw, "WHITE")

		local cmd = Commands[cmdName]
		if not cmd then
			print(("[ ERR ] unknown command: %s"):format(cmdName), "RED")
			return shake()
		end

		local args = {}
		for word in argStr:gmatch("%S+") do table.insert(args, word) end

		local ok, err = pcall(cmd.run, args, ctx)
		if not ok then
			print(("[ ERR ] %s"):format(tostring(err)), "RED")
			shake()
		end
	end

	inputBox.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			execute(inputBox.Text)
			inputBox.Text = ""
			if UserInputService.MouseEnabled then inputBox:CaptureFocus() end
		end
	end)

	closeBtn.MouseButton1Click:Connect(function()
		execute("close")
	end)

	-- BOOT SEQUENCE
	task.spawn(function()
		loadingStatus.Text = "Initializing Ciortex..."
		task.wait(0.6)
		loadingStatus.Text = "Loading modules..."
		task.wait(0.6)
		loadingStatus.Text = "Starting UI..."
		task.wait(0.6)

		local fadeInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		TweenService:Create(loadingWindow, fadeInfo, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(loadTopBar, fadeInfo, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(logoLabel, fadeInfo, { TextTransparency = 1 }):Play()
		TweenService:Create(loadingStatus, fadeInfo, { TextTransparency = 1 }):Play()

		task.wait(0.4)
		loadingWindow:Destroy()

		mainWindow.Visible = true
		mainWindow.Size = UDim2.fromScale(0, 0)
		TweenService:Create(mainWindow, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = UDim2.fromScale(0.92, 0.6),
		}):Play()

		task.wait(0.3)
		print("Ciortex UI v1.5 - terminal ready", "WHITE")
		print("[ OK ] core initialized", "GREEN")
		print("type 'help' to list commands", "GRAY")

		if UserInputService.MouseEnabled then
			inputBox:CaptureFocus()
		end
	end)
end

return module
