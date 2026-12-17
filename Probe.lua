local Players = game:GetService("Players")
local report = {}
local function check(name, value)
	report[#report + 1] = name .. "=" .. tostring(value)
end
check("loadstring", type(loadstring) == "function")
check("HttpGet", type(game.HttpGet) == "function")
check("buffer", type(buffer) == "table" or type(buffer) == "userdata")
check("EncodingService", pcall(function()
	return game:GetService("EncodingService")
end))
check("CoreGui", pcall(function()
	return game:GetService("CoreGui")
end))
check("LocalPlayer", Players.LocalPlayer ~= nil)
local ok, err = pcall(function()
	local gui = Instance.new("ScreenGui")
	gui.Name = "PhobiaProbe"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 999999
	local parented = false
	local okCore = pcall(function()
		gui.Parent = game:GetService("CoreGui")
	end)
	if okCore and gui.Parent ~= nil then
		parented = true
	end
	if not parented then
		local player = Players.LocalPlayer
		if player == nil then
			error("Нет LocalPlayer: скрипт запущен как серверный Script. Нужен LocalScript", 0)
		end
		gui.Parent = player:WaitForChild("PlayerGui", 5)
	end
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(620, 44)
	frame.Position = UDim2.new(0.5, -310, 0, 10)
	frame.BackgroundColor3 = Color3.fromRGB(16, 60, 20)
	frame.BorderSizePixel = 0
	frame.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -16, 1, -8)
	label.Position = UDim2.fromOffset(8, 4)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(150, 255, 160)
	label.TextSize = 13
	label.Font = Enum.Font.Code
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = "PHOBIA PROBE OK | " .. table.concat(report, " | ")
	label.Parent = frame
	return gui
end)
if not ok then
	print("[Probe] FAIL: " .. tostring(err))
	error("[Probe] " .. tostring(err), 0)
end
print("[Probe] OK: " .. table.concat(report, " | "))
while true do
	task.wait(2)
end
