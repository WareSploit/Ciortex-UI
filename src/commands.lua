local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Commands = {}

Commands.help = {
	usage = "help",
	desc = "List all commands",
	run = function(args, ctx)
		ctx.print("available commands:", "GREEN")
		for name, cmd in pairs(Commands) do
			if type(cmd) == "table" and cmd.run then
				ctx.print(("  %-14s - %s"):format(cmd.usage, cmd.desc), "WHITE")
			end
		end
	end
}

Commands.speed = {
	usage = "speed <n>",
	desc = "Set walk speed",
	run = function(args, ctx)
		local n = tonumber(args[1])
		if not n then
			ctx.print("[ ERR ] usage: speed <n>", "RED")
			return ctx.shake()
		end
		local hum = ctx.getHumanoid()
		if not hum then
			ctx.print("[ ERR ] humanoid not found", "RED")
			return ctx.shake()
		end
		hum.WalkSpeed = n
		ctx.print(("[ OK ] WalkSpeed = %s"):format(n), "GREEN")
	end
}

Commands.jump = {
	usage = "jump <n>",
	desc = "Set jump power",
	run = function(args, ctx)
		local n = tonumber(args[1])
		if not n then
			ctx.print("[ ERR ] usage: jump <n>", "RED")
			return ctx.shake()
		end
		local hum = ctx.getHumanoid()
		if not hum then
			ctx.print("[ ERR ] humanoid not found", "RED")
			return ctx.shake()
		end
		hum.JumpPower = n
		hum.UseJumpPower = true
		ctx.print(("[ OK ] JumpPower = %s"):format(n), "GREEN")
	end
}

Commands.fly = {
	usage = "fly [n]",
	desc = "Toggle flight / set speed",
	run = function(args, ctx)
		local char = ctx.player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			ctx.print("[ ERR ] character not found", "RED")
			return ctx.shake()
		end

		local n = tonumber(args[1])
		if n then ctx.state.flySpeed = n end

		ctx.state.isFlying = not ctx.state.isFlying

		if ctx.state.isFlying then
			ctx.print(("[ OK ] Flight enabled (Speed: %s)"):format(ctx.state.flySpeed), "GREEN")
			local bv = Instance.new("BodyVelocity")
			bv.Name = "FlyVelocity"
			bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
			bv.Velocity = Vector3.zero
			bv.Parent = hrp

			local bg = Instance.new("BodyGyro")
			bg.Name = "FlyGyro"
			bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
			bg.P = 1000
			bg.Parent = hrp

			ctx.state.flyConn = RunService.RenderStepped:Connect(function()
				local cam = workspace.CurrentCamera
				local dir = Vector3.zero
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
				if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end

				bv.Velocity = dir.Magnitude > 0 and (dir.Unit * ctx.state.flySpeed) or Vector3.zero
				bg.CFrame = cam.CFrame
			end)
		else
			ctx.print("[ OK ] Flight disabled", "GREEN")
			if ctx.state.flyConn then ctx.state.flyConn:Disconnect() end
			local bv = hrp:FindFirstChild("FlyVelocity")
			local bg = hrp:FindFirstChild("FlyGyro")
			if bv then bv:Destroy() end
			if bg then bg:Destroy() end
		end
	end
}

Commands.spin = {
	usage = "spin",
	desc = "Toggle character spin",
	run = function(args, ctx)
		local char = ctx.player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			ctx.print("[ ERR ] character not found", "RED")
			return ctx.shake()
		end

		ctx.state.isSpinning = not ctx.state.isSpinning

		if ctx.state.isSpinning then
			ctx.print("[ OK ] Spin enabled", "GREEN")
			ctx.state.spinConn = RunService.RenderStepped:Connect(function(dt)
				if hrp and hrp.Parent then
					hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(360) * dt, 0)
				end
			end)
		else
			ctx.print("[ OK ] Spin disabled", "GREEN")
			if ctx.state.spinConn then ctx.state.spinConn:Disconnect() end
		end
	end
}

Commands.goto = {
	usage = "goto <x,y,z> | random",
	desc = "Teleport to coords or random",
	run = function(args, ctx)
		local char = ctx.player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			ctx.print("[ ERR ] character not found", "RED")
			return ctx.shake()
		end

		if args[1] == "random" then
			local rx, ry, rz = math.random(-500, 500), math.random(50, 200), math.random(-500, 500)
			hrp.CFrame = CFrame.new(Vector3.new(rx, ry, rz))
			ctx.print(("[ OK ] Teleported to random: %d, %d, %d"):format(rx, ry, rz), "GREEN")
			return
		end

		local x, y, z = args[1], args[2], args[3]
		if not x or not y or not z then
			local str = table.concat(args, " ")
			x, y, z = str:match("([^,]+),([^,]+),([^,]+)")
		end

		if x and y and z then
			local pos = Vector3.new(tonumber(x), tonumber(y), tonumber(z))
			hrp.CFrame = CFrame.new(pos)
			ctx.print(("[ OK ] Teleported to %s"):format(tostring(pos)), "GREEN")
		else
			ctx.print("[ ERR ] usage: goto x,y,z or goto random", "RED")
			ctx.shake()
		end
	end
}

Commands.view = {
	usage = "view <player>",
	desc = "Spectate a player",
	run = function(args, ctx)
		if not args[1] then
			workspace.CurrentCamera.CameraSubject = ctx.getHumanoid()
			ctx.print("[ OK ] Now viewing yourself", "GREEN")
			return
		end
		local target = Players:FindFirstChild(args[1])
		if target and target.Character and target.Character:FindFirstChild("Humanoid") then
			workspace.CurrentCamera.CameraSubject = target.Character.Humanoid
			ctx.print(("[ OK ] Now viewing %s"):format(args[1]), "GREEN")
		else
			ctx.print(("[ ERR ] player '%s' not found"):format(args[1]), "RED")
			ctx.shake()
		end
	end
}

Commands.reset = {
	usage = "reset",
	desc = "Reset player stats",
	run = function(args, ctx)
		local hum = ctx.getHumanoid()
		if hum then
			hum.WalkSpeed = 16
			hum.JumpPower = 50
			ctx.state.flySpeed = 50
			ctx.print("[ OK ] stats reset (Walk: 16, Jump: 50, Fly: 50)", "GREEN")
		else
			ctx.print("[ ERR ] humanoid not found", "RED")
			ctx.shake()
		end
	end
}

Commands.clear = {
	usage = "clear",
	desc = "Clear terminal",
	run = function(args, ctx)
		ctx.clear()
	end
}

Commands.close = {
	usage = "close",
	desc = "Close window",
	run = function(args, ctx)
		ctx.print("[ OK ] closing...", "GREEN")
		task.delay(0.2, function()
			local TweenService = game:GetService("TweenService")
			local t = TweenService:Create(ctx.ui.mainWindow, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
				Size = UDim2.fromScale(0, 0),
			})
			t:Play()
			t.Completed:Wait()
			ctx.ui.mainWindow.Visible = false
		end)
	end
}

Commands.destroy = {
	usage = "destroy",
	desc = "Destroy entire UI",
	run = function(args, ctx)
		ctx.print("[ OK ] destroying UI...", "GREEN")
		task.delay(0.2, function()
			ctx.ui.gui:Destroy()
		end)
	end
}

return Commands
