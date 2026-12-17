local OK, RESULT = pcall(function()
local Phobia = (function()
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Http = game:GetService("HttpService")

local Phobia = {}
local Window, Category, Module, Control = {}, {}, {}, {}
for _, class in { Window, Category, Module, Control } do
	class.__index = class
end

local rgb, px = Color3.fromRGB, UDim2.fromOffset
local white, black = rgb(255, 255, 255), rgb(13, 13, 13)
local textColor, gray, line = rgb(236, 236, 239), rgb(172, 172, 176), rgb(27, 27, 29)
local muted, track = rgb(103, 120, 128), rgb(20, 20, 23)
local full = UDim2.fromScale(1, 1)
local function safeFont(weight)
	local ok, font = pcall(function()
		return Font.new("rbxasset://fonts/families/Montserrat.json", weight)
	end)
	if ok and font then
		return font
	end
	return Enum.Font.GothamBold
end
local bold = safeFont(Enum.FontWeight.Bold)
local mouse, touch = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch
local function new(kind, parent, props)
	local obj = Instance.new(kind)
	for k, v in props do
		obj[k] = v
	end
	obj.Parent = parent
	return obj
end
local function round(obj, r)
	if r and r > 0 then
		new("UICorner", obj, { CornerRadius = UDim.new(0, r) })
	end
	return obj
end
local function border(obj, color, t)
	return new(
		"UIStroke",
		obj,
		{ Color = color or line, Thickness = t or 1.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
	)
end
local function panel(parent, name, x, y, w, h, color, r)
	return round(
		new("Frame", parent, {
			Name = name,
			Position = px(x, y),
			Size = px(w, h),
			BackgroundColor3 = color or white,
			BackgroundTransparency = if color then 0 else 1,
			BorderSizePixel = 0,
		}),
		r
	)
end
local function button(parent, name, x, y, w, h)
	return new("TextButton", parent, {
		Name = name,
		Text = "",
		Position = px(x, y),
		Size = px(w, h),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
	})
end
local function label(parent, str, x, y, w, h, size, color, align, font)
	return new("TextLabel", parent, {
		Name = "Label",
		Position = px(x, y),
		Size = px(w, h),
		BackgroundTransparency = 1,
		Text = str,
		TextSize = size * 1.14,
		TextColor3 = color or textColor,
		FontFace = font or bold,
		TextXAlignment = align or Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
end
local function field(parent, name, x, y, w, h, size, placeholder)
	return new("TextBox", parent, {
		Name = name,
		Position = px(x, y),
		Size = px(w, h),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = placeholder or "",
		PlaceholderColor3 = textColor,
		TextSize = size * 1.12,
		FontFace = bold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = textColor,
		ClearTextOnFocus = false,
		ClipsDescendants = true,
	})
end
local function tween(obj, props, duration, easing)
	local ok, anim = pcall(function()
		return TweenService:Create(
			obj,
			TweenInfo.new(duration or 0.15, easing or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			props
		)
	end)
	if ok and anim then
		pcall(function()
			anim:Play()
		end)
	end
	return anim
end
local function glow(obj, color, radius)
	local edges = {}
	for i = 1, 4 do
		local outline = panel(obj, "Light", -i, -i, 0, 0, nil, radius + i)
		outline.Size = UDim2.new(1, i * 2, 1, i * 2)
		local stroke = border(outline, color, 2 * i)
		stroke.Transparency = 0.93 + i * 0.012
		table.insert(edges, stroke)
	end
	return edges
end
local function shadow(parent, w, h, r)
	local layer = panel(parent, "Shadow", 0, 0, w, h)
	layer.ZIndex = 0
	layer.Size = full
	for i = 1, 5 do
		local edge = panel(layer, "Edge", -i * 2, 3 - i * 2, w + i * 4, h + i * 4, rgb(0, 0, 0), r + i * 2)
		edge.Size = UDim2.new(1, i * 4, 1, i * 4)
		edge.BackgroundTransparency = 0.92 + i * 0.012
	end
	return layer
end
local function hover(btn, obj, prop, rest, over)
	btn.MouseEnter:Connect(function()
		tween(obj, { [prop] = over })
	end)
	btn.MouseLeave:Connect(function()
		tween(obj, { [prop] = rest })
	end)
end
local function call(fn, ...)
	if fn then
		local ok, err = pcall(fn, ...)
		if not ok then
			warn("[Phobia] " .. tostring(err))
		end
	end
end
local function lower(s)
	local a = {}
	for _, c in utf8.codes(s) do
		if c >= 1040 and c <= 1071 then
			c += 32
		elseif c == 1025 then
			c = 1105
		end
		table.insert(a, utf8.char(c))
	end
	return string.lower(table.concat(a))
end

local MathRound = math.round or function(n)
	return math.floor(n + 0.5)
end

local Freeze = table.freeze or function(t)
	return t
end

local TableFind = table.find or function(list, value, init)
	for i = init or 1, #list do
		if list[i] == value then
			return i
		end
	end
	return nil
end

local TableClear = table.clear or function(list)
	local keys = {}
	for k in pairs(list) do
		keys[#keys + 1] = k
	end
	for _, k in keys do
		list[k] = nil
	end
	return list
end

local TableCreate = table.create or function(count, value)
	local list = {}
	for i = 1, count do
		list[i] = value
	end
	return list
end

local TableClone = table.clone or function(list)
	local copy = {}
	for k, v in pairs(list) do
		copy[k] = v
	end
	return setmetatable(copy, getmetatable(list))
end

local TableUnpack = table.unpack or unpack

local function isColor3(value)
	local kind = type(value)
	if kind ~= "userdata" and kind ~= "table" then
		return false
	end
	local ok, res = pcall(function()
		return value.R ~= nil and value.G ~= nil and value.B ~= nil
	end)
	return ok and res == true
end

local function hasName(value)
	local kind = type(value)
	if kind ~= "userdata" and kind ~= "table" then
		return false
	end
	local ok, res = pcall(function()
		return value.Name ~= nil
	end)
	return ok and res == true
end

local Base64Decode = (function()
	local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/="
	local lookup = {}
	for i = 1, #chars do
		lookup[string.sub(chars, i, i)] = i - 1
	end
	return function(data)
		data = string.gsub(data, "[^" .. chars .. "]", "")
		local out = {}
		local n = #data
		local i = 1
		while i <= n do
			local a = lookup[string.sub(data, i, i)] or 0
			local b = lookup[string.sub(data, i + 1, i + 1)] or 0
			local c = lookup[string.sub(data, i + 2, i + 2)] or 0
			local d = lookup[string.sub(data, i + 3, i + 3)] or 0
			local v = a * 262144 + b * 4096 + c * 64 + d
			out[#out + 1] = string.char(math.floor(v / 65536) % 256, math.floor(v / 256) % 256, v % 256)
			i += 4
		end
		local result = table.concat(out)
		local trim = 0
		if string.sub(data, -2, -2) == "=" then
			trim = 2
		elseif string.sub(data, -1, -1) == "=" then
			trim = 1
		end
		return string.sub(result, 1, #result - trim)
	end
end)()

local function safeTextWidth(text, size)
	local ok, w = pcall(function()
		return game:GetService("TextService"):GetTextSize(text, size, Enum.Font.GothamBold, Vector2.new(4096, 96)).X
	end)
	if ok and type(w) == "number" and w > 0 then
		return math.ceil(w)
	end
	return math.ceil(#tostring(text) * size * 0.62 + 8)
end

local function safeDate(fmt)
	local ok, res = pcall(function()
		return os.date(fmt)
	end)
	if ok and type(res) == "string" and #res > 0 then
		return res
	end
	local epoch
	local ok2, value = pcall(function()
		return os.time()
	end)
	if ok2 and type(value) == "number" and value > 0 then
		epoch = value
	else
		ok2, value = pcall(function()
			return math.floor(tick())
		end)
		if ok2 and type(value) == "number" and value > 0 then
			epoch = value
		end
	end
	local clock = string.find(fmt, "%%I") ~= nil
	if not epoch then
		if clock then
			return "12:00 AM"
		end
		return "01.01 00:00"
	end
	local rest = epoch % 86400
	local hh24 = math.floor(rest / 3600)
	local mm = math.floor(rest / 60) % 60
	if clock then
		local hh12 = hh24 % 12
		if hh12 == 0 then
			hh12 = 12
		end
		return string.format("%02d:%02d %s", hh12, mm, hh24 < 12 and "AM" or "PM")
	end
	local day = math.floor(epoch / 86400) % 28 + 1
	local month = math.floor(epoch / 86400 / 28) % 12 + 1
	return string.format("%02d.%02d %02d:%02d", day, month, hh24, mm)
end

local spriteRects = {
	Hue = { 2, 2, 500, 71 },
	Triangle = { 2, 76, 240, 240 },
	Logo = { 246, 76, 64, 64 },
	Close = { 312, 76, 64, 64 },
	Exit = { 378, 76, 64, 64 },
	Folder = { 444, 76, 64, 64 },
	Combat = { 246, 142, 48, 48 },
	Movement = { 296, 142, 48, 48 },
	Render = { 346, 142, 48, 48 },
	Player = { 396, 142, 48, 48 },
	Util = { 446, 142, 48, 48 },
	Configs = { 246, 192, 48, 48 },
	Themes = { 296, 192, 48, 48 },
	Visual = { 346, 192, 48, 48 },
	Save = { 396, 192, 48, 48 },
	Trash = { 446, 192, 48, 48 },
	Bind = { 246, 242, 32, 32 },
	Gear = { 280, 242, 32, 30 },
	Search = { 314, 242, 32, 32 },
	Load = { 348, 242, 32, 32 },
	Plus = { 382, 242, 32, 32 },
	Play = { 416, 242, 32, 32 },
	Error = { 450, 242, 32, 32 },
	Success = { 246, 276, 32, 32 },
	Discord = { 280, 276, 32, 32 },
	Info = { 314, 276, 28, 28 },
}
local sheetEncoded
local alphaEncoded
local alphaRawEncoded
local sheetWidth, sheetHeight = 512, 384
local spriteContent, sheetImage, pixels
local windows = 0
local hues = {}
local function measureSpectrum()
	local x, y, w, h = TableUnpack(spriteRects.Hue)
	if not pixels then
		for i = 1, w - 2 do
			hues[i + 1] = Color3.fromHSV((i - 1) / (w - 2), 1, 1)
		end
		return
	end
	local base = ((y + math.floor(h / 2)) * sheetWidth + x) * 4
	hues[1] = 0
	for i = 1, w - 2 do
		local p = base + i * 4
		local hue =
			rgb(buffer.readu8(pixels, p), buffer.readu8(pixels, p + 1), buffer.readu8(pixels, p + 2)):ToHSV()
		if i > w / 2 and hue == 0 then
			hue = 1
		end
		hues[i + 1] = math.max(hues[i], hue)
	end
	hues[w] = 1
end
local function hueAt(x)
	local p = x * (#hues - 1)
	local i = math.min(math.floor(p) + 1, #hues - 1)
	return hues[i] + (hues[i + 1] - hues[i]) * (p - i + 1)
end
local function huePosition(hue)
	local left, right = 1, #hues
	while left + 1 < right do
		local middle = math.floor((left + right) / 2)
		if hues[middle] < hue then
			left = middle
		else
			right = middle
		end
	end
	local delta = hues[right] - hues[left]
	local part = if delta > 0 then (hue - hues[left]) / delta else 0
	return (left - 1 + part) / (#hues - 1)
end

local alphaBuffer

local function alphaFromEmbedded()
	local plane = buffer.create(sheetWidth * sheetHeight)
	local src = buffer.fromstring(Base64Decode(alphaRawEncoded))
	for i = 0, sheetWidth * sheetHeight - 1 do
		buffer.writeu8(plane, i, buffer.readu8(src, i))
	end
	return plane
end

local function ensureAlpha()
	if alphaBuffer then
		return
	end
	local ok = pcall(function()
		local enc = game:GetService("EncodingService")
		alphaBuffer = enc:DecompressBuffer(enc:Base64Decode(buffer.fromstring(alphaEncoded)), Enum.CompressionAlgorithm.Zstd)
		assert(buffer.len(alphaBuffer) == sheetWidth * sheetHeight, "Invalid Phobia UI alpha data")
	end)
	if ok and alphaBuffer then
		return
	end
	alphaBuffer = alphaFromEmbedded()
end

local function prepareSheet()
	if pixels or sheetImage or alphaBuffer then
		return
	end
	local ok = pcall(function()
		local enc = game:GetService("EncodingService")
		local compressed = enc:Base64Decode(buffer.fromstring(sheetEncoded))
		pixels = enc:DecompressBuffer(compressed, Enum.CompressionAlgorithm.Zstd)
		assert(buffer.len(pixels) == sheetWidth * sheetHeight * 4, "Invalid Phobia UI image data")
	end)
	if ok and pixels then
		if #hues == 0 then
			measureSpectrum()
		end
		local image
		local okContent, content = pcall(function()
			local size = Vector2.new(sheetWidth, sheetHeight)
			image = game:GetService("AssetService"):CreateEditableImage({ Size = size })
			if not image then
				return nil
			end
			image:WritePixelsBuffer(Vector2.zero, size, pixels)
			local ramp = buffer.create(256 * 32 * 4)
			for i = 0, 255 do
				buffer.writeu32(ramp, i * 4, 0xFFFFFF + i * 0x1000000)
			end
			for row = 1, 31 do
				buffer.copy(ramp, row * 1024, ramp, 0, 1024)
			end
			image:WritePixelsBuffer(Vector2.new(4, 328), Vector2.new(256, 32), ramp)
			return Content.fromObject(image)
		end)
		pixels = nil
		if okContent and content then
			sheetImage, spriteContent = image, content
		elseif image then
			pcall(function()
				image:Destroy()
			end)
		end
		if not spriteContent then
			ensureAlpha()
		end
		return
	end
	pixels = nil
	if #hues == 0 then
		measureSpectrum()
	end
	ensureAlpha()
end

local rowsCache = {}
local function mask(name, rect, n)
	local key = name .. "/" .. n
	if rowsCache[key] then
		return rowsCache[key]
	end
	ensureAlpha()
	local rows = {}
	local x0, y0, w, h = TableUnpack(rect)
	for row = 0, n - 1 do
		local y1, y2 =
			math.floor(row * h / n), math.max(math.floor(row * h / n), math.floor((row + 1) * h / n) - 1)
		local alpha = {}
		for col = 0, n - 1 do
			local x1, x2 =
				math.floor(col * w / n), math.max(math.floor(col * w / n), math.floor((col + 1) * w / n) - 1)
			local total = 0
			for y = y1, y2 do
				local base = (y + y0) * sheetWidth + x0
				for x = x1, x2 do
					total += buffer.readu8(alphaBuffer, base + x)
				end
			end
			alpha[col + 1] = 1 - total / (255 * (x2 - x1 + 1) * (y2 - y1 + 1))
		end
		for start = 1, n, 18 do
			local stop = math.min(n, start + 17)
			local span = stop - start + 1
			local points = { NumberSequenceKeypoint.new(0, alpha[start]) }
			local used = false
			for i = start, stop do
				used = used or alpha[i] < 0.995
				table.insert(points, NumberSequenceKeypoint.new((i - start + 0.5) / span, alpha[i]))
			end
			if used then
				table.insert(points, NumberSequenceKeypoint.new(1, alpha[stop]))
				table.insert(rows, {
					Position = UDim2.fromScale((start - 1) / n, row / n),
					Size = UDim2.fromScale(span / n, 1 / n),
					Sequence = NumberSequence.new(points),
				})
			end
		end
	end
	rowsCache[key] = rows
	return rows
end

local function releaseSheet()
	if windows ~= 0 then
		return
	end
	if sheetImage then
		pcall(function()
			sheetImage:Destroy()
		end)
	end
	pixels, sheetImage, spriteContent, alphaBuffer = nil, nil, nil, nil
	TableClear(rowsCache)
end

local colored =
	{ Discord = rgb(92, 107, 192), Error = rgb(215, 40, 40), Success = rgb(62, 173, 73), Hue = white }
local function icon(parent, name, x, y, size, color)
	local rect = spriteRects[name]
	if rect then
		prepareSheet()
		local w, h = size, size
		if name == "Gear" then
			h = size * 30 / 32
		end
		if name == "Hue" then
			h = size * 71 / 500
		end
		if spriteContent then
			return new("ImageLabel", parent, {
				Name = name,
				Position = px(x, y + (if name == "Gear" then (size - h) / 2 else 0)),
				Size = px(w, h),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ImageContent = spriteContent,
				ImageColor3 = color or (if colored[name] then white else gray),
				ImageRectOffset = Vector2.new(rect[1], rect[2]),
				ImageRectSize = Vector2.new(rect[3], rect[4]),
			})
		end
		local root = panel(parent, name, x, y, w, h)
		if name == "Hue" then
			local stops = {}
			for i = 0, 16 do
				table.insert(stops, ColorSequenceKeypoint.new(i / 16, Color3.fromHSV(hueAt(i / 16), 1, 1)))
			end
			root.BackgroundTransparency = 0
			new("UIGradient", root, { Color = ColorSequence.new(stops) })
		else
			local ink = colored[name] or color or gray
			for _, r in mask(name, rect, math.clamp(MathRound(size), 10, 54)) do
				local strip = new("Frame", root, {
					Name = "Strip",
					BorderSizePixel = 0,
					Position = r.Position,
					Size = r.Size,
					BackgroundColor3 = ink,
				})
				new("UIGradient", strip, { Transparency = r.Sequence })
			end
		end
		return root
	end
	local root = panel(parent, name, x, y, size, size)
	local k, c = size / 24, color or gray
	if name == "Items" then
		panel(root, "Paper", 3 * k, 1 * k, 17 * k, 22 * k, c, 1.8 * k)
		for i = 1, 3 do
			panel(root, "Mark", 5 * k, (2 + 5 * i) * k, 2 * k, 2 * k, black, 0.5 * k)
			panel(root, "Line", 9 * k, (2 + 5 * i) * k, 9 * k, 1.7 * k, black, 0.5 * k)
		end
	elseif name == "Down" then
		for i = 0, 4 do
			panel(root, "Line", i * 2 * k, (7 + i * 2) * k, (24 - i * 4) * k, 2.6 * k, c)
		end
	else
		label(
			root,
			utf8.char(utf8.codepoint(name ~= "" and name or "?")),
			0,
			0,
			size,
			size,
			size * 0.8,
			c,
			Enum.TextXAlignment.Center
		)
	end
	return root
end
Phobia.IconNames = Freeze((function()
	local names = { "Items", "Down" }
	for name in spriteRects do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end)())
function Window:Icon(parent, name, x, y, size, color)
	return icon(parent, name, x, y, size, color)
end

local modes = { "Theme", "Fade", "Rainbow", "Astolfo", "Static" }
function Window:_sample(offset)
	local mode = self.ColorMode
	if mode == "Static" then
		return self.Fixed
	end
	local p = (self._phase + offset) % 1
	local triangle = 1 - math.abs(2 * p - 1)
	if mode == "Rainbow" then
		return Color3.fromHSV(p, 0.82, 1)
	end
	if mode == "Astolfo" then
		return Color3.fromHSV(0.5 + triangle * 0.5, 0.5, 1)
	end
	local a, b = self.From, self.To
	if mode == "Fade" then
		a, b = self.FadeFrom, self.FadeTo
	end
	return a:Lerp(b, triangle)
end

function Window:_updateInk(ink)
	local palette = ink.Palette
	if palette.Generation ~= self._generation then
		local p, span = palette.Phase, palette.Span
		if span then
			local points = palette.Points
			for i = 0, 8 do
				points[i + 1] = ColorSequenceKeypoint.new(i / 8, self:_sample(p + i * span / 8))
			end
			palette.Left = ColorSequence.new(points)
		elseif ink.Right then
			palette.Left = ColorSequence.new(self:_sample(p), self:_sample(p + 0.25))
			palette.Right = ColorSequence.new(self:_sample(p + 0.75), self:_sample(p + 0.5))
		else
			palette.Left = ColorSequence.new(self:_sample(p), self:_sample(p + 0.5))
		end
		palette.Glow = self:_sample(p + 0.125)
		palette.Generation = self._generation
	end
	if ink.Glow then
		local color = if ink.Control and not ink.Control.Value then muted else palette.Glow
		if ink.LastGlow ~= color then
			for _, edge in ink.Glow do
				edge.Color = color
			end
			ink.LastGlow = color
		end
	end
	ink.Left.Color = palette.Left
	if ink.Right then
		ink.Right.Color = palette.Right
	end
end

function Window:_paint(obj, phase, radius, ctrl, span)
	phase = phase or 0
	local key = tostring(phase) .. "/" .. (if span then tostring(span) elseif radius then "panel" else "linear")
	local palette = self._palettes[key]
	if not palette then
		palette = { Phase = phase, Span = span, Points = if span then TableCreate(9) else nil }
		self._palettes[key] = palette
	end
	local ink = { Palette = palette }
	local blend = spriteContent and radius ~= nil
	ink.Left = new("UIGradient", obj, { Rotation = if blend then 90 else 0 })
	if blend then
		local layer = round(
			new("ImageLabel", obj, {
				Name = "Blend",
				Size = full,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ImageContent = spriteContent,
				ImageRectOffset = Vector2.new(4, 328),
				ImageRectSize = Vector2.new(256, 32),
				ImageTransparency = obj.BackgroundTransparency,
			}),
			radius
		)
		ink.Right = new("UIGradient", layer, { Rotation = 90 })
		obj:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
			layer.ImageTransparency = obj.BackgroundTransparency
		end)
		if obj.Name == "TitleBar" then
			local corner = layer:FindFirstChildOfClass("UICorner")
			pcall(function()
				corner.BottomLeftRadius = UDim.new()
				corner.BottomRightRadius = UDim.new()
			end)
		end
	end
	if ctrl then
		ink.Control = ctrl
		local mod = ctrl.Module
		mod._ink = mod._ink or {}
		table.insert(mod._ink, ink)
		if mod.IsOpen then
			self._live[ink] = true
		end
	end
	self:_updateInk(ink)
	return ink
end

function Window:_refreshInk()
	self._generation += 1
	for ink in self._live do
		local ctrl = ink.Control
		if not ctrl or ctrl.Visible then
			self:_updateInk(ink)
		end
	end
	if self._hud then
		self._hud:_paint()
	end
	if self._reopenInk and self.Reopen.Visible then
		self:_updateInk(self._reopenInk)
	end
end

function Window:_accents()
	TableClear(self._live)
	if self.Visible then
		if self.Main.Visible then
			if self._brandGradient then
				self._live[self._brandGradient] = true
			end
			if self.Create and self.Create.Visible then
				self._live[self._createInk] = true
			end
			for _, entry in self._tiles do
				if entry.Frame.Visible and entry.Inks then
					for _, ink in entry.Inks do
						self._live[ink] = true
					end
				end
			end
			for _, cat in self.Categories do
				if cat.Active.Visible or cat.Hovered then
					self._live[cat.Gradient] = true
				end
				for _, mod in cat.Modules do
					if mod.Enabled and mod.Card.Visible then
						self._live[mod.Gradient] = true
					end
				end
			end
		end
		for _, page in self._openPanels do
			self._live[page.Ink] = true
			for _, ink in page._ink or {} do
				self._live[ink] = true
			end
		end
	end
	self:_refreshInk()
end

function Window:_advance(dt)
	if self._dead then
		return
	end
	if self._hud then
		self._hud:_step(dt)
	end
	if self._dropdown and self.Visible and not self._dead then
		self._dropdown:_positionList(true)
	end
	if self.Visible then
		for picker in self._pickers do
			picker:_placePicker()
		end
	end
	if
		not self.Animations
		or self.ColorMode == "Static"
		or (not self.Visible and not (self._hud and self._hud.Root.Visible))
	then
		return
	end
	self._elapsed += dt
	if self._elapsed < 1 / 45 then
		return
	end
	self._phase = (self._phase + self._elapsed * self.ColorSpeed / 4) % 1
	self._elapsed = 0
	self:_refreshInk()
end

function Window:SetColorMode(mode)
	if not TableFind(modes, mode) then
		return
	end
	self.ColorMode = mode
	if self._mode then
		self._mode:Set(mode, true)
	end
	self:_refreshInk()
end
function Window:SetColorSpeed(speed)
	if type(speed) ~= "number" or speed ~= speed then
		return
	end
	self.ColorSpeed = math.clamp(speed, 0.1, 3)
	if self._speed then
		self._speed:Set(self.ColorSpeed, true)
	end
end

function Window:SetAnimations(enabled)
	self.Animations = enabled == true
	if self._motionOption then
		self._motionOption:Set(self.Animations, true)
	end
	self:_accents()
end
function Window:SetShadows(enabled)
	self.MainShadow.Visible = enabled == true
	for _, page in self._panels do
		page.Shadow.Visible = enabled == true
	end
	if self._shadowOption then
		self._shadowOption:Set(enabled == true, true)
	end
end
function Window:SetTheme(first, last)
	self.From, self.To = first, last
	self.Colors = ColorSequence.new(first, last)
	self:_refreshInk()
	for _, entry in self.Themes or {} do
		local selected = entry.First == first and entry.Last == last
		if entry.Selected ~= selected then
			entry.Selected = selected
			local duration = if self.Animations then 0.19 else 0
			tween(entry.Stroke, { Transparency = if selected then 0 else 1 }, duration)
		end
	end
end
function Window:_listen(event, fn)
	table.insert(self._connections, event:Connect(fn))
end
local function drag(win, target, onStart, suspendScroll)
	target.InputBegan:Connect(function(input)
		if input.UserInputType == mouse or input.UserInputType == touch then
			win:_stopDrag()
			local move = onStart(input.Position)
			if move then
				local scroll
				if input.UserInputType == touch and suspendScroll ~= false then
					scroll = if suspendScroll
						then suspendScroll
						elseif win.Current then win.Current.Scroll
						else nil
				end
				if scroll then
					scroll.ScrollingEnabled = false
				end
				win._drag = { input = input, move = move, scroll = scroll }
			end
		end
	end)
end
function Window:_stopDrag()
	local d = self._drag
	if d and d.scroll then
		d.scroll.ScrollingEnabled = true
	end
	self._drag = nil
end
local function fraction(point, bar)
	return math.clamp((point.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
end
local function scroller(win, parent, x, y, w, h, trackX, pad)
	local scroll = new("ScrollingFrame", parent, {
		Name = "Scroll",
		Position = px(x, y),
		Size = px(w, h),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollBarImageTransparency = 1,
		CanvasSize = UDim2.new(),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ElasticBehavior = Enum.ElasticBehavior.Never,
		Active = true,
	})
	local height = h - pad * 2
	table.insert(win._scrolls, scroll)
	local rail = round(button(parent, "Track", trackX, y + pad, 10, height), 4)
	rail.BackgroundTransparency = 0
	rail.BackgroundColor3 = track
	local knob = panel(rail, "Thumb", 0, 0, 10, 40, muted, 4)
	hover(rail, knob, "BackgroundColor3", muted, rgb(150, 165, 175))
	local function range()
		return math.max(0, scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteWindowSize.Y)
	end
	local function update()
		local limit = range()
		rail.Visible = limit > 1
		if limit < 1 then
			return
		end
		local ratio =
			math.clamp(scroll.AbsoluteWindowSize.Y / math.max(1, scroll.AbsoluteCanvasSize.Y), 0.065, 1)
		knob.Size = UDim2.fromScale(1, ratio)
		knob.Position = UDim2.fromScale(0, math.clamp(scroll.CanvasPosition.Y / limit, 0, 1) * (1 - ratio))
	end
	for _, prop in { "AbsoluteCanvasSize", "AbsoluteWindowSize", "CanvasPosition" } do
		scroll:GetPropertyChangedSignal(prop):Connect(update)
	end
	drag(win, rail, function(p)
		local start = p.Y - knob.AbsolutePosition.Y
		if start < 0 or start > knob.AbsoluteSize.Y then
			start = knob.AbsoluteSize.Y / 2
		end
		local function set(v)
			local pos = (v.Y - rail.AbsolutePosition.Y - start)
				/ math.max(rail.AbsoluteSize.Y - knob.AbsoluteSize.Y, 1)
			scroll.CanvasPosition = Vector2.new(0, math.clamp(pos, 0, 1) * range())
		end
		set(p)
		return set
	end, scroll)
	for _, top in { true, false } do
		local inset = if x == 0 then 11 else 0
		local depth = if x == 0 then 24 elseif top then 12 else 47
		local fade = panel(
			parent,
			if top then "FadeTop" else "FadeBottom",
			x + inset,
			if top then y else y + h - depth,
			w - inset,
			depth,
			black
		)
		fade.ZIndex = 4
		new("UIGradient", fade, { Rotation = if top then 90 else -90, Transparency = NumberSequence.new(0, 1) })
	end
	update()
	return scroll
end

local function placeDetail(self, page)
	page = page or self.Current
	if not page then
		return
	end
	local scale = self.Scale.Scale
	local w, h = page.Frame.Size.X.Offset, page.Frame.Size.Y.Offset
	local screen = self.Root.AbsoluteSize
	local left = 382 - (screen.X / 2 + self.Stage.Position.X.Offset) / scale
	local top = 315 - (screen.Y / 2 + self.Stage.Position.Y.Offset) / scale
	local right, bottom = left + screen.X / scale, top + screen.Y / scale
	local slot = page.Slot or 0
	local x, y = -w - 18 + (slot % 4) * 24, (math.floor(slot / 2) % 6) * 30
	if slot % 2 == 1 and right > 780 + w + 5 then
		x = 780 + (math.floor(slot / 2) % 4) * 24
	end
	if page.Position then
		x, y = page.Position.X, page.Position.Y
	elseif self.Mobile then
		x, y = 382 - w / 2, 315 - h / 2
	elseif x < left + 6 and right > 764 + w + 22 then
		x = 780
	end
	x = math.clamp(x, left + 5, math.max(left + 5, right - w - 5))
	y = math.clamp(y, top + 5, math.max(top + 5, bottom - h - 5))
	page.Frame.Position = px(x + w / 2, y + h / 2)
	page.Origin = Vector2.new(x, y)
end

local function fit(self, dragging)
	local screen = self.Root.AbsoluteSize
	if screen.X <= 0 or screen.Y <= 0 then
		return
	end
	local mobile = screen.X / screen.Y < 1.18
	self.Mobile = mobile
	local open = self.Current ~= nil
	self.Main.Visible = not (mobile and open)
	local reference = math.max(0.82, math.min(screen.X / 2008, screen.Y / 1056))
	local scale = math.min(
		reference * self.Zoom,
		screen.X / 1440 * self.Zoom,
		screen.Y / 720 * self.Zoom,
		screen.X / 784,
		(screen.Y - 45) / 630
	)
	if self._hud and not dragging then
		self._hud:_fit()
	end
	if mobile then
		scale = if open
			then math.min(screen.X / 338, (screen.Y - 72) / 432, 1.55 * self.Zoom)
			else math.min(screen.X / 784, (screen.Y - 72) / 630, 1.55 * self.Zoom)
	end
	scale = math.max(scale, 0.05)
	local previous = self.Scale.Scale
	if math.abs(scale - previous) > 0.0001 then
		local offsets = {}
		for _, scroll in self._scrolls do
			offsets[scroll] = scroll.CanvasPosition.Y / previous
		end
		self.Scale.Scale = scale
		for scroll, offset in offsets do
			if offset > 0 then
				scroll.CanvasPosition = Vector2.new(0, offset * scale)
			end
		end
	end
	local maxX = math.max(0, screen.X / 2 - 382 * scale - 5)
	local maxY = math.max(0, screen.Y / 2 - 315 * scale - 5)
	local dx = math.clamp(self.Offset.X, -maxX, maxX)
	local dy = math.clamp(self.Offset.Y, -maxY, maxY)
	if mobile and open then
		dx, dy = 0, 0
	end
	self.Stage.Position = UDim2.new(0.5, dx, 0.5, dy)
	for _, page in self._openPanels do
		placeDetail(self, page)
	end
	if not dragging then
		self:_accents()
	end
end

local function bounce(win, target, scale, show, instant)
	win._pops = win._pops or {}
	local token = (win._pops[target] or 0) + 1
	win._pops[target] = token
	local duration = if instant or not win.Animations then 0 elseif show then 0.31 else 0.23
	if show and not target.Visible then
		scale.Scale = if duration > 0 then 0.06 else 1
	end
	if show then
		target.Visible = true
	end
	local dir = if show then Enum.EasingDirection.Out else Enum.EasingDirection.In
	pcall(function()
		TweenService
			:Create(
				scale,
				TweenInfo.new(duration, Enum.EasingStyle.Back, dir),
				{ Scale = if show then 1 else 0.06 }
			)
			:Play()
	end)
	if show and duration > 0 then
		task.delay(duration + 0.06, function()
			if not win._dead and win._pops[target] == token then
				scale.Scale = 1
			end
		end)
	end
	if not show then
		local function hide()
			if not win._dead and win._pops[target] == token then
				target.Visible = false
			end
		end
		if duration > 0 then
			task.delay(duration, hide)
		else
			hide()
		end
	end
end

function Window:SetScale(zoom)
	self.Zoom = math.clamp(zoom, 0.6, 1.6)
	if self._zoom then
		self._zoom:Set(self.Zoom, true)
	end
	fit(self)
end
function Window:_endBind(key)
	local item = self._binding
	if not item then
		return
	end
	self._binding = nil
	if key == Enum.KeyCode.Escape or not key or key == self.ToggleKey then
		key = item.Key
	end
	if key == Enum.KeyCode.Backspace or key == Enum.KeyCode.Delete then
		key = Enum.KeyCode.Unknown
	end
	item:SetKey(key)
end
function Window:_beginBind(item)
	self:_endBind()
	self._binding = item
	item:_showKey(true)
end
local function releaseBlur(win)
	if win._blur then
		pcall(function()
			win._blur:Destroy()
		end)
		win._blur = nil
	end
end

function Window:_backdrop(instant)
	local intensity = if self.Visible then self.Blur else 0
	local duration = if instant or not self.Animations then 0 elseif intensity > 0 then 0.24 else 0.19
	if not self._blur and intensity > 0 then
		local okBlur, effect = pcall(function()
			local b = new("BlurEffect", game:GetService("Lighting"), { Name = "PhobiaMenuBlur", Size = 0 })
			b:GetPropertyChangedSignal("Size"):Connect(function()
				if b.Size == 0 and (not self.Visible or self.Blur == 0) then
					b.Enabled = false
				end
			end)
			return b
		end)
		if okBlur and effect then
			self._blur = effect
		end
	end
	pcall(function()
		if self._blurTween then
			self._blurTween:Cancel()
		end
	end)
	pcall(function()
		if self._dimTween then
			self._dimTween:Cancel()
		end
	end)
	local transparency = if intensity > 0 then 0.78 else 1
	if duration == 0 then
		if self._blur then
			pcall(function()
				self._blur.Enabled = intensity > 0
				self._blur.Size = intensity
			end)
		end
		self._dim.BackgroundTransparency = transparency
		return
	end
	if self._blur then
		pcall(function()
			self._blur.Enabled = intensity > 0 or self._blur.Size > 0
			self._blurTween = tween(self._blur, { Size = intensity }, duration, Enum.EasingStyle.Sine)
		end)
	end
	self._dimTween = tween(self._dim, { BackgroundTransparency = transparency }, duration)
	if duration > 0 then
		task.delay(duration + 0.06, function()
			if not self._dead then
				pcall(function()
					if self._blur then
						self._blur.Enabled = intensity > 0
						self._blur.Size = intensity
					end
					self._dim.BackgroundTransparency = transparency
				end)
			end
		end)
	end
end

function Window:SetBlur(amount)
	if type(amount) ~= "number" or amount ~= amount then
		return
	end
	self.Blur = math.clamp(amount, 0, 32)
	if self._blurOption then
		self._blurOption:Set(self.Blur, true)
	end
	self:_backdrop(true)
end

function Window:SetVisible(v)
	self:_endBind()
	self:_stopDrag()
	v = v == true
	if self.Visible == v then
		return
	end
	local initial = self.Visible == nil
	self.Visible = v
	self:_backdrop(initial and not v)
	if self._hud then
		self._hud:_sync()
	end
	if not v then
		local focused = UIS:GetFocusedTextBox()
		if focused and focused:IsDescendantOf(self.Gui) then
			focused:ReleaseFocus()
		end
		if self._dropdown then
			self._dropdown:Expand(false, true)
		end
		for picker in self._pickers do
			picker:Expand(false, true)
		end
	end
	self.Reopen.Visible = not v and (UIS.TouchEnabled or self.ShowReopen)
	if v then
		fit(self)
	else
		self:_accents()
	end
	bounce(self, self.Stage, self.Pop, v, initial and not v)
end
function Window:Toggle()
	self:SetVisible(not self.Visible)
end
function Window:Destroy()
	if self._dead then
		return
	end
	self._dead = true
	releaseBlur(self)
	for _, conn in self._connections do
		conn:Disconnect()
	end
	self.Gui:Destroy()
	self._drag = nil
end

function Window:_adopt(section)
	self.Current = section
	if not section then
		return
	end
	self.Detail = section.Frame
	self.DetailPop = section.Pop
	self.DetailShadow = section.Shadow
	self.DetailTitle = section.PanelTitle
	self._headerGradient = section.Ink
	self._gearIcon = section.GearIcon
	self._bindIcon = section.BindIcon
	if section.Bound then
		self.BindPanel, self.BindCaption = section, section.BindCaption
	end
end

function Window:_focus(section)
	if not section.IsOpen then
		return
	end
	local index = TableFind(self._openPanels, section)
	if index then
		table.remove(self._openPanels, index)
	end
	table.insert(self._openPanels, section)
	for i, page in self._openPanels do
		page.Frame.ZIndex = i
	end
	self:_adopt(section)
	self:_accents()
end

function Window:_ensurePanel(section)
	if section.Frame then
		return
	end
	local detail = panel(self._panelLayer, "Settings", 0, 0, 318, 432, black, 16)
	detail.Visible = false
	detail.Active = true
	detail.AnchorPoint = Vector2.new(0.5, 0.5)
	section.Frame = detail
	section.Pop = new("UIScale", detail, { Scale = 1 })
	section.Shadow = shadow(detail, 318, 432, 16)
	section.Shadow.Visible = self.MainShadow.Visible
	local top = panel(detail, "TitleBar", 0, 0, 318, 31, white, 9)
	top.ZIndex = 2
	local corner = top:FindFirstChildOfClass("UICorner")
	pcall(function()
		corner.BottomLeftRadius = UDim.new()
		corner.BottomRightRadius = UDim.new()
	end)
	section.Ink = self:_paint(top, 0, 9)
	section.Ink.Glow = glow(top, self.From, 9)
	section.GearIcon = icon(top, "Gear", 6, 5, 21, textColor)
	section.BindIcon = icon(top, "Bind", 6, 5, 21, textColor)
	section.GearIcon.Visible = not section.Bound
	section.BindIcon.Visible = section.Bound ~= nil
	section.PanelTitle = label(top, section.Name, 32, 0, 254, 31, 20, white, Enum.TextXAlignment.Center)
	section.Body.Parent = detail
	local grip = button(top, "Drag", 0, 0, 282, 31)
	drag(self, grip, function(start)
		self:_focus(section)
		local old = section.Origin
		return function(pos)
			local d = pos - start
			section.Position = old + Vector2.new(d.X, d.Y) / self.Scale.Scale
			placeDetail(self, section)
		end
	end, section.Scroll or false)
	local close = button(top, "Close", 285, 0, 33, 31)
	icon(close, "Close", 7, 6, 19, textColor)
	close.Activated:Connect(function()
		section:Close()
	end)
	table.insert(self._panels, section)
	section.Slot = #self._panels - 1
end

function Window:_display(section)
	if not section then
		if self.Current then
			self.Current:Close()
		end
		return
	end
	self:_endBind()
	self:_stopDrag()
	self:_ensurePanel(section)
	local wasOpen = section.IsOpen
	section.IsOpen = true
	section.Body.Visible = true
	self:_focus(section)
	if not section.Scroll then
		section.Frame.Size = px(298, 77)
		section.Body.Size = px(298, 46)
	end
	section:_layout()
	local width = section.Frame.Size.X.Offset
	local top = section.Frame.TitleBar
	top.Size = px(width, 31)
	top.Close.Position = px(width - 33, 0)
	top.Drag.Size = px(width - 36, 31)
	section.PanelTitle.Size = px(width - 64, 31)
	if not wasOpen then
		bounce(self, section.Frame, section.Pop, true)
	end
	fit(self)
end

function Module:Close()
	if not self.IsOpen then
		return
	end
	local win = self.Window
	if win._binding and (self.Bound == win._binding or win._binding.Module == self) then
		win:_endBind()
	end
	win:_stopDrag()
	if self._expanded then
		self._expanded:Expand(false, true)
	end
	self.IsOpen = false
	local index = TableFind(win._openPanels, self)
	if index then
		table.remove(win._openPanels, index)
	end
	bounce(win, self.Frame, self.Pop, false)
	if win.Current == self then
		win:_adopt(win._openPanels[#win._openPanels])
	end
	fit(win)
end

function Window:_bindPanel(mod)
	local page = mod._bindPanel
	if page and page.IsOpen then
		page:Close()
		return
	end
	if not page then
		page = self:Settings(mod.Name, mod.Id .. "@bind")
		page.Bound = mod
		mod._bindPanel = page
		label(page.Body, "Бинд", 12, 0, 162, 46, 15, gray)
		local bind = round(button(page.Body, "Capture", 233, 10, 54, 26), 6)
		bind.BackgroundColor3 = muted
		bind.BackgroundTransparency = 0
		glow(bind, muted, 6)
		page.BindCaption = label(bind, "None", 2, 0, 50, 26, 14, textColor, Enum.TextXAlignment.Center)
		page.BindCaption.TextScaled = true
		page.BindCaption.TextWrapped = false
		new("UITextSizeConstraint", page.BindCaption, { MinTextSize = 8, MaxTextSize = 16 })
		bind.Activated:Connect(function()
			self:_focus(page)
			self:_beginBind(mod)
		end)
	end
	self:_display(page)
	mod:_showKey(false)
end

local function positionCard(card, index)
	card.Position = px(14 + index % 2 * 259, 16 + math.floor(index / 2) * 77)
end

function Window:_layout(reset)
	local query = lower(self.SearchBox.Text):match("^%s*(.-)%s*$")
	local n = 0
	for _, cat in self.Categories do
		local selected = if self._page then self._page == cat.Name else cat == self.Selected and query == ""
		if cat.Selected ~= selected then
			cat.Selected = selected
			cat:_highlight()
		end
		for _, mod in cat.Modules do
			local match = not self._page
				and (if query == "" then cat == self.Selected else mod._index:find(query, 1, true) ~= nil)
			mod.Card.Visible = match
			if match then
				positionCard(mod.Card, n)
				n += 1
			end
		end
	end
	local profiles = self._page == "Configs"
	local themes = self._page == "Themes"
	if self.Create then
		self.Create.Visible = profiles
	end
	local searchWidth = if profiles then 343 else 454
	self.Main.Search.Size = px(searchWidth, 35)
	self.Main.Search.Clear.Position = px(searchWidth - 36, 0)
	self.SearchBox.Size = px(searchWidth - (if self.Main.Search.Clear.Visible then 73 else 45), 35)
	for _, tile in self._tiles do
		local match = self._page == tile.Page and (query == "" or tile.Index:find(query, 1, true) ~= nil)
		tile.Frame.Visible = match
		if match then
			tile.Frame.Position = if themes
				then px(12 + n % 3 * 174, 16 + math.floor(n / 3) * 79.5)
				else px(12, 16 + n * 66)
			n += 1
		end
	end
	self.Empty.Visible = n == 0 and (not profiles or query ~= "")
	if self.NavFade then
		self.NavFade.Visible = not (self.Selected and self.Selected.Name == "Items" and not self._page)
	end
	self.Grid.CanvasSize = px(
		0,
		if themes
			then math.ceil(n / 3) * 79.5 + 19
			elseif profiles then n * 66 + 19
			else math.ceil(n / 2) * 77 + 18
	)
	if reset then
		self.Grid.CanvasPosition = Vector2.zero
	end
	self:_accents()
end
function Window:Search(value)
	self.SearchBox.Text = value or ""
end
function Window:Select(cat)
	if type(cat) == "string" then
		cat = assert(self._cats[cat], "Unknown category")
	end
	assert(cat and cat.Window == self, "Expected a category of this window")
	if cat.Action then
		call(cat.Action, self)
		return
	end
	self._page = nil
	self.Selected = cat
	self:Search("")
	self:_layout(true)
	self:_enterGrid()
end

function Window:_enterGrid()
	if not self.Animations then
		return
	end
	self.Grid.Position = px(212, 84)
	tween(self.Grid, { Position = px(212, 74) }, 0.19, Enum.EasingStyle.Cubic)
end

local function containsPoint(obj, position)
	local origin, size = obj.AbsolutePosition, obj.AbsoluteSize
	return position.X >= origin.X
		and position.X <= origin.X + size.X
		and position.Y >= origin.Y
		and position.Y <= origin.Y + size.Y
end

local function mountGui(gui, parent)
	if parent then
		gui.Parent = parent
		return
	end
	if type(gethui) == "function" then
		local ok, container = pcall(gethui)
		if ok and container and pcall(function()
			gui.Parent = container
		end) then
			return
		end
	end
	local mounted = pcall(function()
		gui.Parent = game:GetService("CoreGui")
		assert(gui.Parent ~= nil, "CoreGui unavailable")
	end)
	if mounted then
		return
	end
	local player = Players.LocalPlayer
	local waited = 0
	while not player and waited < 8 do
		waited += 1
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		player = Players.LocalPlayer
	end
	if not player then
		error("[Phobia] Локальный игрок недоступен. Запускай скрипт как LocalScript в StarterPlayerScripts, а не как серверный Script", 0)
	end
	gui.Parent = player:WaitForChild("PlayerGui")
end

function Phobia.new(options)
	local o = options or {}
	local self = setmetatable({
		Categories = {},
		_cats = {},
		_connections = {},
		_live = {},
		_palettes = {},
		_panels = {},
		_openPanels = {},
		_pickers = {},
		_generation = 0,
		_phase = 0,
		_elapsed = 0,
		ColorMode = "Theme",
		ColorSpeed = 1,
		Fixed = o.From or rgb(84, 51, 255),
		FadeFrom = o.From or rgb(84, 51, 255),
		FadeTo = o.To or rgb(0, 255, 255),
		Animations = o.Animations ~= false,
		Blur = if o.Blur == false then 0 else math.clamp(o.Blur or 16, 0, 32),
		_bindings = {},
		_values = {},
		_tiles = {},
		_scrolls = {},
		_navY = 78,
		_group = false,
		Offset = Vector2.zero,
		Zoom = o.Scale or 1,
		ToggleKey = o.ToggleKey or Enum.KeyCode.RightShift,
		ShowReopen = o.ShowReopen == true,
		Author = o.Author or (Players.LocalPlayer and Players.LocalPlayer.Name) or "Player",
	}, Window)
	self:SetTheme(o.From or rgb(84, 51, 255), o.To or rgb(0, 255, 255))
	local gui = new("ScreenGui", nil, {
		Name = o.Name or "PhobiaUI",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = o.DisplayOrder or 50,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local ok, err = pcall(function()
		mountGui(gui, o.Parent)
		prepareSheet()
	end)
	if not ok then
		gui:Destroy()
		releaseSheet()
		error("[Phobia] Could not create client UI: " .. tostring(err), 2)
	end
	pcall(function()
		gui:SetAttribute("PhobiaUI", true)
	end)
	self.Gui = gui
	windows += 1
	self.IconMode = if spriteContent then "EditableImage" else "Scanlines"
	pcall(function()
		gui:SetAttribute("IconMode", self.IconMode)
	end)
	pcall(function()
	gui.Destroying:Connect(function()
		releaseBlur(self)
		TableClear(self._live)
		windows -= 1
		releaseSheet()
		for _, conn in self._connections do
			conn:Disconnect()
		end
		self._dead = true
		self._drag = nil
	end)
	end)
	if o.ReplaceExisting then
		for _, sibling in gui.Parent:GetChildren() do
			if sibling ~= gui and sibling.Name == gui.Name and sibling:IsA("ScreenGui") then
				sibling:Destroy()
			end
		end
	end
	local root = panel(gui, "Root", 0, 0, 0, 0)
	root.Size = full
	self.Root = root
	self._dim = panel(root, "Dim", 0, 0, 0, 0, rgb(5, 6, 9))
	self._dim.BackgroundTransparency = 1
	self._dim.Size = full
	local motion = panel(root, "Motion", 0, 0, 0, 0)
	motion.Size = full
	motion.AnchorPoint = Vector2.new(0.5, 0.5)
	motion.Position = UDim2.fromScale(0.5, 0.5)
	self.Pop = new("UIScale", motion, { Scale = 1 })
	self.Shift = panel(motion, "Shift", 0, 0, 0, 0)
	self.Shift.Size = full
	local stage = panel(self.Shift, "Workspace", 0, 0, 764, 630)
	stage.AnchorPoint = Vector2.new(0.5, 0.5)
	self.Stage = stage
	stage.Visible = false
	self.Scale = new("UIScale", stage, { Scale = 1 })
	local main = panel(stage, "Window", 0, 0, 764, 630, black, 16)
	main.Active = true
	self.Main = main
	self.MainShadow = shadow(main, 764, 630, 16)
	panel(main, "Divider", 211, 0, 1.4, 630, line)
	panel(main, "Divider", 212, 73, 551, 1.4, line)
	local brand = button(main, "Drag", 0, 0, 211, 74)
	local title = o.Title or "Phobia"
	if o.Logo ~= false then
		local logo = panel(brand, "Logo", 10, 9, 56, 56, white, 10)
		self._brandGradient = self:_paint(logo, 0.02, 10)
		self._brandGradient.Glow = glow(logo, self.From, 10)
		icon(logo, "Logo", 2, 2, 52, white)
		label(brand, title, 75, 0, 132, 72, 22)
	else
		label(brand, title, 10, 0, 191, 74, 22, textColor, Enum.TextXAlignment.Center)
	end
	local function move(p)
		local old = self.Offset
		return function(q)
			local d = q - p
			self.Offset = old + Vector2.new(d.X, d.Y)
			fit(self, true)
			self.Offset = Vector2.new(self.Stage.Position.X.Offset, self.Stage.Position.Y.Offset)
		end
	end
	drag(self, brand, move, false)
	local search = panel(main, "Search", 224, 19, 454, 35, black, 8)
	local outline = border(search)
	icon(search, "Search", 5, 5, 25, textColor)
	self.SearchBox = field(search, "Query", 34, 0, 409, 35, 15, o.Placeholder or "Поиск")
	local clear = button(search, "Clear", 418, 0, 35, 35)
	clear.Visible = false
	icon(clear, "Close", 10, 10, 15, gray)
	clear.Activated:Connect(function()
		self:Search("")
	end)
	self.SearchBox.Focused:Connect(function()
		tween(outline, { Color = self.From })
	end)
	self.SearchBox.FocusLost:Connect(function()
		tween(outline, { Color = line })
	end)
	self.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
		clear.Visible = self.SearchBox.Text ~= ""
		self:_layout(true)
	end)
	local folder = button(main, "Profiles", 683, 15, 34, 44)
	icon(folder, "Folder", 5, 10, 25)
	local gear = button(main, "Settings", 719, 15, 36, 44)
	icon(gear, "Visual", 2, 9, 25)
	self.Grid = scroller(self, main, 212, 74, 537, 555, 743, 16)
	self.Empty =
		label(main, "Ничего не найдено", 225, 297, 500, 40, 17, gray, Enum.TextXAlignment.Center)
	self.Nav = new("ScrollingFrame", main, {
		Name = "Categories",
		Position = px(0, 74),
		Size = px(211, 504),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		CanvasSize = UDim2.new(),
		ElasticBehavior = Enum.ElasticBehavior.Never,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	})
	table.insert(self._scrolls, self.Nav)
	local veil = panel(main, "NavFade", 10, 545, 191, 34, black)
	self.NavFade = veil
	veil.ZIndex = 2
	new("UIGradient", veil, { Rotation = 90, Transparency = NumberSequence.new(1, 0) })
	local exit = button(main, "Hide", 10, 581, 188, 43)
	icon(exit, "Exit", 2, 5, 33)
	local exitText = label(exit, o.ExitText or "Выйти", 40, 0, 140, 43, 16, gray)
	hover(exit, exitText, "TextColor3", gray, white)
	exit.Activated:Connect(function()
		self:SetVisible(false)
	end)
	local reopen = round(button(root, "Reopen", 12, 0, 42, 42), 10)
	reopen.Position = UDim2.new(0, 12, 0.5, -21)
	reopen.BackgroundTransparency = 0
	reopen.BackgroundColor3 = white
	self._reopenInk = self:_paint(reopen, 0, 10)
	icon(reopen, "Logo", 1, 1, 40, white)
	reopen.Activated:Connect(function()
		self:SetVisible(true)
	end)
	self.Reopen = reopen
	self._panelLayer = panel(stage, "MiniWindows", 0, 0, 764, 630)
	self._panelLayer.ZIndex = 4
	self.Detail = panel(self._panelLayer, "Inactive", 0, 0, 318, 432)
	self.Detail.Visible = false
	self:_listen(UIS.InputChanged, function(input)
		local d = self._drag
		if
			d
			and (
				input == d.input
				or (d.input.UserInputType == mouse and input.UserInputType == Enum.UserInputType.MouseMovement)
			)
		then
			d.move(input.Position)
		end
	end)
	self:_listen(UIS.InputEnded, function(input)
		local d = self._drag
		if d and (input == d.input or (d.input.UserInputType == mouse and input.UserInputType == mouse)) then
			self:_stopDrag()
		end
	end)
	self:_listen(UIS.InputBegan, function(input, processed)
		if self.Visible and (input.UserInputType == mouse or input.UserInputType == touch) then
			local palette
			for picker in self._pickers do
				if
					containsPoint(picker._content, input.Position)
					and (not palette or picker._content.ZIndex > palette._content.ZIndex)
				then
					palette = picker
				end
			end
			if palette then
				self:_focus(palette.Module)
			else
				for i = #self._openPanels, 1, -1 do
					local page = self._openPanels[i]
					if containsPoint(page.Frame, input.Position) then
						self:_focus(page)
						break
					end
				end
			end
		end
		local list = self._dropdown
		if
			list
			and (input.UserInputType == mouse or input.UserInputType == touch or input.UserInputType == Enum.UserInputType.MouseButton2)
			and not containsPoint(list._head, input.Position)
			and not containsPoint(list._content, input.Position)
		then
			list:Expand(false, true)
		end
		if UIS:GetFocusedTextBox() or input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		local key = input.KeyCode
		if key == Enum.KeyCode.Unknown then
			return
		end
		if self._binding then
			self:_endBind(key)
			return
		end
		if key == self.ToggleKey then
			self:Toggle()
			return
		end
		if self.Visible and key == Enum.KeyCode.Escape and self.Current then
			if self.Current._expanded then
				self.Current._expanded:Expand(false)
			else
				self:_display(nil)
			end
			return
		end
		if processed then
			return
		end
		if
			key == Enum.KeyCode.F
			and UIS:IsKeyDown(Enum.KeyCode.LeftControl)
			and stage.Visible
			and main.Visible
		then
			self.SearchBox:CaptureFocus()
			return
		end
		for _, item in self._bindings do
			if item.Key == key then
				item:_fire()
			end
		end
	end)
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		fit(self)
	end)
	self:SetVisible(o.Visible ~= false)
	self:_tools(folder, gear)
	self:_listen(game:GetService("RunService").RenderStepped, function(dt)
		self:_advance(dt)
	end)
	return self
end

function Window:Category(name, iconName, group, action)
	assert(not self._cats[name], "Duplicate category " .. name)
	local cat = setmetatable({ Window = self, Name = name, Modules = {}, Action = action }, Category)
	local y = self._navY - 74
	if group and group ~= self._group then
		self._group = group
		label(self.Nav, group, 12, y, 190, 28, 12, gray)
		y += 31
	end
	local btn = round(button(self.Nav, name, 10, y, 188, 45), 9)
	cat.Mask = panel(btn, "Reveal", 0, 0, 0, 45)
	cat.Mask.ClipsDescendants = true
	cat.Active = panel(cat.Mask, "Selected", 0, 0, 188, 45, white, 9)
	cat.Light = glow(btn, self.From, 9)
	cat.Gradient = self:_paint(cat.Active, 0.015, 9)
	cat.Gradient.Glow = cat.Light
	local veil = panel(cat.Active, "Veil", 0, 0, 188, 45, black, 9)
	cat.Sweep = new("UIGradient", veil, {
		Offset = Vector2.new(-0.63, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.37, 1),
			NumberSequenceKeypoint.new(0.44, 0.84),
			NumberSequenceKeypoint.new(0.56, 0.16),
			NumberSequenceKeypoint.new(0.63, 0),
			NumberSequenceKeypoint.new(1, 0),
		}),
	})
	cat.Active.Visible = false
	cat.Icon = icon(btn, iconName or name, 6, 8, 29, gray)
	if cat.Icon.ClassName ~= "ImageLabel" then
		cat.IconMask = panel(btn, "IconReveal", 6, 8, 0, 29)
		cat.IconMask.ClipsDescendants = true
		cat.SelectedIcon = icon(cat.IconMask, iconName or name, 0, 0, 29, textColor)
	end
	cat.Caption = label(btn, name, 44, 0, 140, 45, 16, gray)
	cat.Button = btn
	btn.Activated:Connect(function()
		self:Select(cat)
	end)
	btn.MouseEnter:Connect(function()
		cat.Hovered = true
		cat:_highlight()
	end)
	btn.MouseLeave:Connect(function()
		cat.Hovered = false
		cat:_highlight()
	end)
	self._navY = y + 74 + 52
	self.Nav.CanvasSize = px(0, y + 45)
	self._cats[name] = cat
	table.insert(self.Categories, cat)
	if not action then
		self.Selected = self.Selected or cat
	end
	self:_layout(false)
	return cat
end

function Category:_highlight()
	local lit = self.Selected or self.Hovered == true
	local state = if self.Selected then "selected" elseif lit then "hover" else "idle"
	if self._state == state then
		return
	end
	local initial = self._state == nil
	self._state = state
	local animate = self.Window.Animations and not initial
	local fade = if animate then 0.16 else 0
	local target = if lit then 0.63 else -0.63
	local distance = math.abs(target - self.Sweep.Offset.X) / 1.26
	local duration = if animate then (if lit then 0.29 else 0.21) * math.sqrt(distance) else 0
	self._serial = (self._serial or 0) + 1
	local stamp = self._serial
	if lit then
		self.Mask.Size = px(188, 45)
		self.Active.Visible = true
		local win = self.Window
		if win.Visible and win.Main.Visible and not win._live[self.Gradient] then
			win._live[self.Gradient] = true
			win:_updateInk(self.Gradient)
		end
	end
	tween(self.Sweep, { Offset = Vector2.new(target, 0) }, duration, Enum.EasingStyle.Sine)
	tween(self.Active, { BackgroundTransparency = if self.Selected then 0 elseif lit then 0.28 else 0.5 }, fade)
	local tint = if lit then textColor else gray
	tween(self.Caption, { TextColor3 = tint }, fade)
	if self.IconMask then
		tween(self.IconMask, { Size = px(if lit then 29 else 0, 29) }, fade)
	else
		tween(self.Icon, { ImageColor3 = tint }, fade)
	end
	for i, edge in self.Light do
		local strength = if self.Selected then 1 elseif lit then 0.45 else 0
		tween(edge, { Transparency = 1 - strength * (0.08 - i * 0.014) }, fade)
	end
	if not lit then
		local function hide()
			if not self.Window._dead and stamp == self._serial then
				self.Active.Visible = false
				self.Mask.Size = px(0, 45)
				self.Window._live[self.Gradient] = nil
			end
		end
		if duration > 0 then
			task.delay(duration, hide)
		else
			hide()
		end
	end
end

local function section(win, name, id)
	local s =
		setmetatable({ Window = win, Name = name, Id = id, Controls = {}, Key = Enum.KeyCode.Unknown }, Module)
	s.Body = panel(win._panelLayer, name, 0, 31, 318, 400)
	s.Body.Visible = false
	return s
end
function Module:_layout()
	if not self.Scroll or not self.IsOpen then
		return
	end
	local y = 14
	local first
	for _, ctrl in self.Controls do
		ctrl.Row.Visible = ctrl.Visible
		if ctrl.Visible then
			first = first or ctrl
			ctrl.Row.Position = px(0, y)
			y += ctrl.Row.Size.Y.Offset
		end
	end
	local compact = y + 18 <= 400
	local height = if compact then y - 10 else 400
	local width = if compact then 298 else 318
	self.Frame.Size = px(width, height + 31)
	self.Body.Size = px(width, height)
	self.Body.Position = px(0, 31)
	local startsWithList = first and (first.Kind == "Dropdown" or first.Kind == "Multi")
	local inset = if compact or startsWithList then 14 else 0
	self.Scroll.Position = px(0, -inset)
	self.Scroll.Size = px(292, height + inset)
	if compact then
		self.Scroll.CanvasSize = px(0, height + 14)
		self.Scroll.CanvasPosition = Vector2.zero
	else
		self.Scroll.CanvasSize = px(0, y + 18)
	end
	self.Body.Track.Visible = not compact
	self.Body.FadeTop.Visible = not compact and not startsWithList
	self.Body.FadeBottom.Visible = not compact
	local top = self.Frame.TitleBar
	top.Size = px(width, 31)
	top.Close.Position = px(width - 33, 0)
	top.Drag.Size = px(width - 36, 31)
	self.PanelTitle.Size = px(width - 64, 31)
	placeDetail(self.Window, self)
end
function Module:Open()
	self.Window:_display(self)
end
function Module:Get()
	return self.Enabled
end
function Module:Set(v, silent)
	v = v == true
	if self.Enabled == v then
		return
	end
	self.Enabled = v
	local win = self.Window
	if win._hud then
		win._hud._dirty = true
	end
	if v and win.Visible and win.Main.Visible and self.Card.Visible then
		win._live[self.Gradient] = true
		win:_updateInk(self.Gradient)
	else
		win._live[self.Gradient] = nil
	end
	tween(
		self.Highlight,
		{ BackgroundTransparency = if v then 0 else 1 },
		if self.Window.Animations then 0.16 else 0
	)
	self.Outline.Enabled = not v
	if not silent then
		call(self.Callback, v, self)
	end
end
function Module:Toggle()
	self:Set(not self.Enabled)
end
function Module:_fire()
	self:Toggle()
end
function Module:_showKey(waiting)
	local win = self.Window
	if self._bindPanel then
		self._bindPanel.BindCaption.Text = if waiting
			then "..."
			elseif self.Key == Enum.KeyCode.Unknown then "None"
			else self.Key.Name
	end
end
function Module:SetKey(key)
	if self.Window._hud then
		self.Window._hud._dirty = true
	end
	self.Key = key or Enum.KeyCode.Unknown
	self:_showKey(false)
end
function Module:_title()
	local x = 10 + math.min(self.Title.TextBounds.X / math.max(0.01, self.Window.Scale.Scale), 165) + 8
	local max = 245 - 8 - self.BindButton.Size.X.Offset - (if self.Gear.Visible then 21 else 0)
	x = math.min(x, max)
	self.Title.Size = px(math.min(165, max - 17), 24)
	self.Gear.Position = px(x, 3)
	self.BindButton.Position = px(x + (if self.Gear.Visible then 21 else 0), 3)
end

function Category:Module(o)
	local win = self.Window
	local mod = section(win, o.Name, o.Id or (self.Name .. "/" .. o.Name))
	assert(not win._values[mod.Id], "Duplicate id " .. mod.Id)
	mod.Callback = o.Callback
	mod.Enabled = o.Enabled == true
	mod._index = lower(o.Name .. " " .. (o.Description or "") .. " " .. self.Name)
	local card = panel(win.Grid, o.Name, 0, 0, 245, 62, black, 9)
	mod.Card = card
	mod.Outline = border(card)
	mod.Outline.Enabled = not mod.Enabled
	local hi = panel(card, "Highlight", 0, 0, 245, 62, white, 9)
	mod.Gradient = win:_paint(hi, #self.Modules * 0.085, 9)
	hi.BackgroundTransparency = if mod.Enabled then 0 else 1
	mod.Highlight = hi
	mod.Title = label(card, o.Name, 10, 3, 165, 24, 18)
	if utf8.len(o.Name) > 13 then
		mod.Title.TextTruncate = Enum.TextTruncate.None
		mod.Title.TextScaled = true
		mod.Title.TextWrapped = false
		new("UITextSizeConstraint", mod.Title, { MinTextSize = 10, MaxTextSize = 20 })
	end
	local desc = label(card, o.Description or "", 10, 27, 227, 32, 11.8)
	desc.TextWrapped = true
	desc.TextYAlignment = Enum.TextYAlignment.Top
	local click = button(card, "Switch", 0, 0, 245, 62)

	click.Activated:Connect(function()
		mod:Toggle()
	end)
	click.MouseButton2Click:Connect(function()
		if #mod.Controls > 0 then
			if mod.IsOpen then
				mod:Close()
			else
				mod:Open()
			end
		end
	end)
	click.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton3 then
			win:_bindPanel(mod)
		end
	end)
	mod.Gear = button(card, "Configure", 0, 3, 21, 23)
	icon(mod.Gear, "Gear", 1, 3, 17, textColor)
	mod.Gear.Visible = false
	mod.Gear.Activated:Connect(function()
		if mod.IsOpen then
			mod:Close()
		else
			mod:Open()
		end
	end)
	mod.BindButton = button(card, "BindKey", 0, 3, 21, 23)
	mod.Clip = icon(mod.BindButton, "Bind", 1, 3, 17, textColor)

	mod.BindButton.Activated:Connect(function()
		win:_bindPanel(mod)
	end)
	mod.Title:GetPropertyChangedSignal("TextBounds"):Connect(function()
		mod:_title()
	end)
	win.Scale:GetPropertyChangedSignal("Scale"):Connect(function()
		mod:_title()
	end)
	mod:SetKey(o.Key)
	mod:_title()
	table.insert(win._bindings, mod)
	win._values[mod.Id] = mod
	table.insert(self.Modules, mod)
	if win._page then
		card.Visible = false
	elseif win.SearchBox.Text ~= "" then
		win:_layout(false)
	elseif win.Selected == self then
		local count = #self.Modules
		positionCard(card, count - 1)
		win.Grid.CanvasSize = px(0, math.ceil(count / 2) * 77 + 18)
		win.Empty.Visible = false
		if mod.Enabled and win.Visible and win.Main.Visible then
			win._live[mod.Gradient] = true
		end
	else
		card.Visible = false
	end
	return mod
end

local function addRow(mod, kind, o, height)
	local win = mod.Window
	if not mod.Scroll then
		mod.Scroll = scroller(win, mod.Body, 0, 0, 292, 400, 297, 13)
		if mod.Gear then
			mod.Gear.Visible = true
			mod:_title()
		end
	end
	local row = panel(mod.Scroll, o.Name, 0, 0, 292, height)
	local ctrl = setmetatable({
		Kind = kind,
		Name = o.Name,
		Id = o.Id or (mod.Id .. "/" .. o.Name),
		Visible = true,
		Module = mod,
		Window = win,
		Row = row,
		Callback = o.Callback,
	}, Control)
	if kind ~= "Section" and kind ~= "Button" then
		assert(not win._values[ctrl.Id], "Duplicate id " .. ctrl.Id)
		win._values[ctrl.Id] = ctrl
	end
	table.insert(mod.Controls, ctrl)
	mod:_layout()
	return ctrl
end
function Control:SetVisible(v)
	if self.Visible == v then
		return self
	end
	if not v and self.Expanded then
		self:Expand(false, true)
	end
	self.Visible = v
	self.Row.Visible = v
	self.Module:_layout()
	return self
end
function Control:ShowWhen(source, expected)
	assert(source.Module == self.Module and source ~= self, "Expected a different control in this panel")
	local function update()
		local current = source:Get()
		if type(expected) == "function" then
			self:SetVisible(expected(current) == true)
		elseif source.Kind == "Multi" then
			self:SetVisible(TableFind(current, expected) ~= nil)
		else
			self:SetVisible(current == expected)
		end
	end
	source._watch = source._watch or {}
	table.insert(source._watch, update)
	update()
	return self
end
function Control:Expand(open, instant)
	assert(self._content, "Expected a dropdown or color picker")
	if open == self.Expanded or (open and not self.Visible) then
		return
	end
	local mod = self.Module
	if open and not mod.IsOpen then
		mod:Open()
	end
	if open and mod._expanded then
		mod._expanded:Expand(false, true)
	end
	if open and self._build then
		self._build()
		self._build = nil
		self._draw(self.Value)
	end
	self.Expanded = open
	mod._expanded = if open then self else nil
	self:_float(open, instant)
end
function Control:Get()
	if self.Kind == "Keybind" then
		return self.Key
	end
	if self.Kind == "Multi" then
		return TableClone(self.Value)
	end
	return self.Value
end
function Control:Set(v, silent)
	if self.Kind == "Keybind" then
		self:SetKey(v)
		return
	end
	if not self._draw then
		return
	end
	if self._normalize then
		v = self._normalize(v)
	end
	if v == nil or self.Value == v then
		return
	end
	self.Value = v
	local hud = self.Window._hud
	if hud and hud.Elements == self then
		hud._dirty = true
	end
	self._draw(v)
	if self._watch then
		for _, update in self._watch do
			update()
		end
	end
	if not silent then
		if self.Opacity ~= nil then
			call(self.Callback, self:Get(), self, self.Opacity)
		else
			call(self.Callback, self:Get(), self)
		end
	end
end
local center, right = Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local function pill(ctrl, win, x, y, w, h, caption)
	local parent = ctrl.Row
	local box = round(button(parent, "Action", x, y, w, h), 5)
	box.BackgroundColor3 = white
	box.BackgroundTransparency = 0
	win:_paint(box, 0, 5, ctrl)
	hover(box, box, "BackgroundColor3", white, rgb(214, 221, 243))
	return box, label(box, caption, 5, 0, w - 10, h, 14, textColor, center)
end
function Module:Section(name)
	local ctrl = addRow(self, "Section", { Name = name }, 38)
	panel(ctrl.Row, "Line", 12, 19, 272, 1, line)
	local box = panel(ctrl.Row, "Caption", 148, 19, 0, 30, black)
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.AutomaticSize = Enum.AutomaticSize.X
	local title = label(box, "  " .. name .. "  ", 0, 0, 0, 30, 15, white, center)
	title.TextTruncate = Enum.TextTruncate.None
	title.AutomaticSize = Enum.AutomaticSize.X
	self.Window:_paint(title, 0, nil, ctrl, math.clamp(utf8.len(name) * 0.043, 0.34, 0.9))
	return ctrl
end
function Module:Switch(o)
	local h = o.Height or 42
	local ctrl = addRow(self, "Switch", o, h)
	local caption = label(ctrl.Row, o.Name, 12, if h > 50 then -2 else 0, 223, h, 14, gray)
	caption.TextWrapped = true
	local surface = panel(ctrl.Row, "Track", 247, if h > 50 then h / 2 - 19 else h / 2 - 10, 39, 20, muted, 10)
	local on = panel(surface, "On", 0, 0, 39, 20, white, 10)
	local ink = self.Window:_paint(on, 0.5, 10, ctrl)
	local ball = panel(surface, "Knob", 2, 2, 16, 16, textColor, 8)
	local hit = button(ctrl.Row, "Toggle", 4, 0, 286, h)
	ink.Glow = glow(surface, muted, 10)
	ctrl._normalize = function(v)
		return v == true
	end
	ctrl._draw = function(value)
		self.Window:_updateInk(ink)
		local pos = px(if value then 21 else 2, 2)
		if ctrl._ready and self.Window.Animations then
			tween(ball, { Position = pos }, 0.2, Enum.EasingStyle.Back)
			tween(on, { BackgroundTransparency = if value then 0 else 1 })
		else
			ball.Position = pos
			on.BackgroundTransparency = if value then 0 else 1
		end
	end
	hit.Activated:Connect(function()
		ctrl:Set(not ctrl.Value)
	end)
	ctrl:Set(o.Default == true, true)
	ctrl._ready = true
	return ctrl
end
function Module:Slider(o)
	local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
	assert(max > min and step > 0, "Invalid slider bounds")
	local ctrl = addRow(self, "Slider", o, 69)
	label(ctrl.Row, o.Name, 12, 0, 274, 24, 14, gray)
	local bg = panel(ctrl.Row, "Track", 12, 29, 274, 8, muted, 4)
	local bar = panel(bg, "Fill", 0, 0, 0, 8, white, 4)
	self.Window:_paint(bar, 0, nil, ctrl, 0.5)
	local knob = panel(bg, "Thumb", 0, 4, 16, 16, white, 8)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	local hit = button(ctrl.Row, "Drag", 5, 18, 288, 30)
	hover(hit, knob, "Size", px(16, 16), px(19, 19))
	local digits = 0
	while digits < 6 and math.abs(step * 10 ^ digits - MathRound(step * 10 ^ digits)) > 0.000001 do
		digits += 1
	end
	local function format(value)
		return string.format("%." .. digits .. "f", value) .. (o.Suffix or "")
	end
	label(ctrl.Row, format(min), 12, 43, 78, 18, 12, gray)
	local output = label(ctrl.Row, "", 86, 43, 127, 18, 12, textColor, center)
	label(ctrl.Row, format(max), 207, 43, 79, 18, 12, gray, right)
	ctrl._normalize = function(v)
		if type(v) ~= "number" or v ~= v then
			return nil
		end
		return math.clamp(min + MathRound((v - min) / step) * step, min, max)
	end
	ctrl._draw = function(v)
		local ratio = (v - min) / (max - min)
		bar.Size = UDim2.fromScale(ratio, 1)
		knob.Position = UDim2.fromScale(ratio, 0.5)
		output.Text = format(v)
	end
	drag(self.Window, hit, function(p)
		local function set(v)
			ctrl:Set(min + (max - min) * fraction(v, bg))
		end
		set(p)
		return set
	end, self.Scroll)
	ctrl:Set(o.Default or min, true)
	return ctrl
end
local function dropdown(ctrl, o, options)
	local win = ctrl.Window
	local caption = label(ctrl.Row, o.Name, 12, 0, 120, 46, 15, gray)
	caption.TextScaled = true
	caption.TextWrapped = utf8.len(o.Name) > 17
	new("UITextSizeConstraint", caption, { MinTextSize = 10, MaxTextSize = 17 })
	local head = round(button(ctrl.Row, "Action", 286, 11, 0, 25), 5)
	head.AnchorPoint = Vector2.new(1, 0)
	head.BackgroundTransparency = 0
	head.BackgroundColor3 = muted
	glow(head, muted, 5)
	local clip = panel(head, "Value", 6, 0, 0, 25)
	clip.ClipsDescendants = true
	clip.Size = UDim2.new(1, -22, 1, 0)
	local text = label(clip, "", 0, 0, 320, 25, 15)
	text.TextTruncate = Enum.TextTruncate.None
	local arrow = panel(head, "Arrow", 0, 10, 9, 5)
	arrow.Position = UDim2.new(1, -15, 0, 10)
	local lines = {}
	for i = 1, 5 do
		lines[i] = panel(arrow, "Line", i - 1, i - 1, 11 - 2 * i, 1.2, textColor)
	end

	local popup = panel(ctrl.Module.Body, "Dropdown", 0, 0, 0, 0, muted, 5)
	popup.ZIndex = 8
	popup.Visible = false
	popup.Active = true
	ctrl._content = popup
	ctrl._head = head
	ctrl.Expanded = false
	local width
	local function resize()
		local scale = math.max(
			win.Scale.Scale * win.Pop.Scale * (if ctrl.Module.Pop then ctrl.Module.Pop.Scale else 1),
			0.01
		)
		local measured = text.TextBounds.X / scale
		if measured < 1 then
			measured = utf8.len(text.Text) * 9.5
		end
		local w = math.clamp(o.Width or math.ceil(measured + 27), 76, 182)
		if width == w then
			return
		end
		width = w
		head.Size = px(w, 25)
		caption.Size = px(267 - w, 46)
		if ctrl.Expanded then
			ctrl:_positionList(true)
		end
	end
	text:GetPropertyChangedSignal("TextBounds"):Connect(resize)
	local optionHeight = 21
	local fullHeight = #options * optionHeight + 4
	local above, height, animation
	function ctrl:_positionList(instant)
		local scroll = self.Module.Scroll
		local scale = math.max(
			win.Scale.Scale * win.Pop.Scale * (if ctrl.Module.Pop then ctrl.Module.Pop.Scale else 1),
			0.01
		)
		local y = self.Module.Body.Position.Y.Offset
			+ scroll.Position.Y.Offset
			+ self.Row.Position.Y.Offset
			+ 11
			- scroll.CanvasPosition.Y / scale
		if y + 12 < 31 or y + 12 > self.Module.Frame.Size.Y.Offset then
			self:Expand(false, true)
			return
		end
		local screenTop = self.Module.Frame.AbsolutePosition.Y
		local below = (win.Root.AbsoluteSize.Y - screenTop - 8) / scale - y - 25
		local over = screenTop / scale + y - 8
		local up = below < math.min(fullHeight, 214) and over > below
		local h = math.min(fullHeight, 214, math.max(25, math.floor(if up then over else below)))
		local pos = px(286, if up then y + 6 else y + 19)
		if popup.Position ~= pos then
			popup.Position = pos
		end
		if above == up and height == h and popup.Size.X.Offset == width then
			return
		end
		above, height = up, h
		popup.AnchorPoint = Vector2.new(1, if up then 1 else 0)
		self._options.Position = px(0, if up then 2 else 4)
		self._options.Size = UDim2.new(1, 0, 1, -6)
		self._options.ScrollBarThickness = if fullHeight > h then 3 else 0
		if animation then
			animation:Cancel()
			animation = nil
		end
		if instant or not win.Animations then
			popup.Size = px(width, h + 4)
		else
			popup.Size = px(width, 6)
			animation = tween(popup, { Size = px(width, h + 4) }, 0.15, Enum.EasingStyle.Cubic)
		end
	end
	function ctrl:_float(open, instant)
		for i, line in lines do
			line.Position = px(i - 1, if open then 5 - i else i - 1)
		end
		if open then
			win:_focus(self.Module)
			if win._dropdown and win._dropdown ~= self then
				win._dropdown:Expand(false, true)
			end
			popup.Parent = self.Module.Frame
			win._dropdown = self
			height = nil
			self._options.CanvasPosition = Vector2.zero
			popup.Visible = true
			self:_positionList(instant)
		else
			if win._dropdown == self then
				win._dropdown = nil
			end
			if animation then
				animation:Cancel()
				animation = nil
			end
			popup.Visible = false
			popup.Size = px(width, 0)
		end
	end
	head.Activated:Connect(function()
		ctrl:Expand(not ctrl.Expanded)
	end)
	local labels = {}
	local multi = o.Multi == true
	ctrl._draw = function(value)
		text.Text = if multi
			then (if #value == 0 then "Нет" elseif #value == 1 then value[1] else "Выбрано: " .. #value)
			else value
		resize()
		for i, item in labels do
			local checked = if multi then TableFind(value, options[i]) ~= nil else options[i] == value
			item.TextColor3 = if checked then white else textColor
			item.TextTransparency = if multi and not checked then 0.12 else 0
		end
	end
	ctrl._build = function()
		glow(popup, muted, 5)
		local list = new("ScrollingFrame", popup, {
			Name = "Options",
			ClipsDescendants = true,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = true,
			CanvasSize = px(0, fullHeight - 2),
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarImageColor3 = textColor,
			ElasticBehavior = Enum.ElasticBehavior.Never,
		})
		ctrl._options = list
		for i, name in options do
			local choice = button(list, name, 0, (i - 1) * optionHeight, 0, optionHeight)
			choice.Size = UDim2.new(1, 0, 0, optionHeight)
			choice.BackgroundColor3 = white
			hover(choice, choice, "BackgroundTransparency", 1, 0.91)
			local item = label(choice, name, 6, 0, 0, optionHeight, 15)
			item.Size = UDim2.new(1, -12, 1, 0)
			item.TextScaled = true
			item.TextWrapped = false
			new("UITextSizeConstraint", item, { MinTextSize = 9, MaxTextSize = 17 })
			labels[i] = item
			choice.Activated:Connect(function()
				if multi then
					local copy = ctrl:Get()
					local index = TableFind(copy, name)
					if index then
						table.remove(copy, index)
					else
						table.insert(copy, name)
					end
					ctrl:Set(copy)
				else
					ctrl:Expand(false)
					ctrl:Set(name)
				end
			end)
		end
	end
end

function Module:Dropdown(o)
	local options = o.Options
	assert(options and #options > 0, "Dropdown needs options")
	local multi = o.Multi == true
	local ctrl = addRow(self, if multi then "Multi" else "Dropdown", o, 46)
	dropdown(ctrl, o, options)
	ctrl._normalize = function(v)
		if multi then
			if type(v) ~= "table" then
				return nil
			end
			local selected = {}
			for _, name in options do
				if TableFind(v, name) then
					table.insert(selected, name)
				end
			end
			return selected
		end
		return if TableFind(options, v) then v else nil
	end
	ctrl:Set(o.Default or (if multi then {} else options[1]), true)
	assert(ctrl.Value ~= nil, "Invalid dropdown default")
	return ctrl
end
function Module:Input(o)
	local ctrl = addRow(self, "Input", o, 67)
	label(ctrl.Row, o.Name, 12, 0, 274, 25, 14, gray)
	local bg = panel(ctrl.Row, "Input", 12, 27, 274, 32, track, 6)
	border(bg)
	local box = field(bg, "Value", 8, 0, 256, 32, 13, o.Placeholder)
	ctrl.Box = box
	box.PlaceholderColor3 = gray
	ctrl._normalize = function(v)
		if type(v) == "string" then
			return v
		end
		return nil
	end
	ctrl._draw = function(v)
		box.Text = v
	end
	box.FocusLost:Connect(function()
		ctrl:Set(box.Text)
	end)
	ctrl:Set(o.Default or "", true)
	return ctrl
end
function Module:Button(o)
	local ctrl = addRow(self, "Button", o, 44)
	local btn, caption = pill(ctrl, self.Window, 12, 6, 274, 32, o.Name)
	if o.Icon then
		icon(btn, o.Icon, 9, 7, 18, white)
		caption.Position = px(31, 0)
		caption.Size = px(212, 32)
	end
	btn.Activated:Connect(function()
		call(ctrl.Callback, ctrl)
	end)
	return ctrl
end
function Control:_showKey(waiting)
	self.KeyText.Text = if waiting
		then "..."
		elseif self.Key == Enum.KeyCode.Unknown then "—"
		else self.Key.Name
end
function Control:SetKey(key)
	self.Key = key or Enum.KeyCode.Unknown
	self:_showKey(false)
end
function Control:_fire()
	call(self.Callback, self.Key, self)
end
function Module:Keybind(o)
	local ctrl = addRow(self, "Keybind", o, 46)
	label(ctrl.Row, o.Name, 12, 0, 153, 46, 14, gray)
	local key, text = pill(ctrl, self.Window, 170, 11, 116, 25, "")
	ctrl.KeyText = text
	ctrl:SetKey(o.Default)
	table.insert(self.Window._bindings, ctrl)
	key.Activated:Connect(function()
		self.Window:_beginBind(ctrl)
	end)
	return ctrl
end
local function checker(parent, w, h)
	local base = panel(parent, "Checker", 0, 0, w, h, rgb(71, 73, 81), 3)
	local step = h / 2
	for x = 0, math.ceil(w / step) - 1 do
		panel(base, "Square", x * step, x % 2 * step, math.min(w - x * step, step), step, rgb(141, 144, 157))
	end
	return base
end

function Control:GetOpacity()
	return self.Opacity
end
function Control:SetOpacity(value, silent)
	if not self.Opacity or type(value) ~= "number" or value ~= value then
		return
	end
	value = math.clamp(value, 0, 1)
	if self.Opacity == value then
		return
	end
	self.Opacity = value
	self._draw(self.Value)
	if not silent then
		call(self.Callback, self.Value, self, value)
	end
end
function Control:SetColor(col, opacity, silent)
	if self.Kind ~= "ColorPicker" or not isColor3(col) then
		return
	end
	local previous, alpha = self.Value, self.Opacity
	if self.Opacity and type(opacity) == "number" and opacity == opacity then
		self.Opacity = math.clamp(opacity, 0, 1)
	end
	self:Set(col, true)
	if previous == col then
		self._draw(col)
	end
	if not silent and (previous ~= col or alpha ~= self.Opacity) then
		call(self.Callback, self.Value, self, self.Opacity)
	end
end

local function floatingPicker(ctrl, chip, picker)
	local win = ctrl.Window
	ctrl._content = picker
	ctrl.Expanded = false
	picker.Visible = false
	picker.Active = true
	picker.ZIndex = 10
	picker.AnchorPoint = Vector2.new(0.5, 0.5)
	local pop = new("UIScale", picker, { Scale = 1 })
	function ctrl:_placePicker()
		local scale = math.max(win.Scale.Scale * win.Pop.Scale, 0.01)
		local origin = win.Stage.AbsolutePosition
		local point = chip.AbsolutePosition + chip.AbsoluteSize * 0.5
		local bounds = ctrl.Module.Scroll
		local delta = point.Y - bounds.AbsolutePosition.Y
		if delta < 0 or delta > bounds.AbsoluteSize.Y then
			self:Expand(false, true)
			return
		end
		local p = (point - origin) / scale
		local w, h = picker.Size.X.Offset, picker.Size.Y.Offset
		local left, top = (7 - origin.X) / scale, (7 - origin.Y) / scale
		local right = left + (win.Root.AbsoluteSize.X - 14) / scale
		local bottom = top + (win.Root.AbsoluteSize.Y - 14) / scale
		local forward = p.X + w + 50 <= right
		local x = if forward then p.X + 50 else p.X - 50 - w
		x = math.clamp(x, left, math.max(left, right - w))
		local y = math.clamp(p.Y - 7, top, math.max(top, bottom - h))
		local pos = px(x + w / 2, y + h / 2)
		if
			ctrl._linkPoint == p
			and ctrl._linkPosition == pos
			and ctrl._linkOwner == self
			and ctrl._linkHeight == h
		then
			return
		end
		ctrl._linkPoint, ctrl._linkPosition, ctrl._linkOwner, ctrl._linkHeight = p, pos, self, h
		picker.Position = pos
		local a = Vector2.new(p.X + (if forward then 12 else -12), p.Y)
		local b = Vector2.new(if forward then x else x + w, y + 54)
		local last = a
		for i, seg in ctrl._curve do
			local t = i / #ctrl._curve
			local nextPoint = Vector2.new(a.X + (b.X - a.X) * t, a.Y + (b.Y - a.Y) * t * t * (3 - 2 * t))
			local d = nextPoint - last
			seg.Position = px(last.X + d.X / 2, last.Y + d.Y / 2)
			seg.Size = px(d.Magnitude + 0.9, 1.8)
			seg.Rotation = math.deg(math.atan2(d.Y, d.X))
			last = nextPoint
		end
	end
	function ctrl:_float(open, instant)
		if open then
			win._picker = self
			win._pickers[self] = true
			win:_focus(self.Module)
			win._paletteZ = (win._paletteZ or 10) + 2
			picker.ZIndex = win._paletteZ
			if not ctrl._curve then
				ctrl._curve = {}
				for i = 1, 16 do
					local seg = panel(win.Stage, "Link", 0, 0, 1, 1, textColor)
					seg.AnchorPoint = Vector2.new(0.5, 0.5)
					seg.ZIndex = 9
					ctrl._curve[i] = seg
				end
			end
			win._curve = ctrl._curve
			self:_placePicker()
			if not self.Expanded then
				return
			end
		else
			win._pickers[self] = nil
			if win._picker == self then
				win._picker = next(win._pickers)
			end
		end
		for _, seg in ctrl._curve or {} do
			seg.Visible = open
			seg.ZIndex = picker.ZIndex - 1
		end
		bounce(win, picker, pop, open, instant)
	end
end

function Module:ColorPicker(o)
	local win = self.Window
	local ctrl = addRow(self, "ColorPicker", o, 42)
	local default = o.Default or win.From
	if o.Opacity ~= nil then
		ctrl.Opacity = math.clamp(o.Opacity, 0, 1)
	end
	local initialOpacity = ctrl.Opacity
	local caption = label(ctrl.Row, o.Name, 12, 0, 236, 42, 14, gray)
	caption.TextWrapped = true
	local chip = round(button(ctrl.Row, "Color", 261, 14, 25, 14), 3)
	chip.BackgroundTransparency = 0
	new("UIGradient", chip, { Color = ColorSequence.new(white, rgb(133, 133, 133)) })
	local aura = glow(chip, default, 3)
	local picker = panel(win.Stage, "Picker", 0, 0, 220, 216, black, 15)
	floatingPicker(ctrl, chip, picker)
	local function swatch(col)
		chip.BackgroundColor3 = col
		for _, edge in aura do
			edge.Color = col
		end
	end
	ctrl._normalize = function(col)
		return if isColor3(col) then col else nil
	end
	ctrl._draw = swatch
	local function show(advanced)
		if ctrl.Expanded and advanced == ctrl._advanced then
			ctrl:Expand(false)
			return
		end
		ctrl._advanced = advanced
		if not ctrl.Expanded then
			ctrl:Expand(true)
		end
		if not ctrl.Expanded then
			return
		end
		local extra = if initialOpacity then 24 else 0
		picker.Size = px(220, if advanced then 284 + extra else 216)
		picker.Advanced.Visible = advanced
		ctrl:_placePicker()
	end
	chip.Activated:Connect(function()
		show(false)
	end)
	chip.MouseButton2Click:Connect(function()
		show(true)
	end)
	ctrl._build = function()
		shadow(picker, 220, 216, 15)
		local surface = panel(picker, "SaturationValue", 11, 10, 198, 130, white, 9)
		local saturation = panel(surface, "White", 0, 0, 198, 130, white, 9)
		new("UIGradient", saturation, { Transparency = NumberSequence.new(0, 1) })
		local value = panel(surface, "Black", 0, 0, 198, 130, rgb(0, 0, 0), 9)
		new("UIGradient", value, { Transparency = NumberSequence.new(1, 0), Rotation = 90 })
		border(surface, line, 2)
		local cursor = panel(surface, "Cursor", 0, 0, 10, 10, textColor, 5)
		cursor.AnchorPoint = Vector2.new(0.5, 0.5)
		local rainbow = panel(picker, "Spectrum", 16, 156, 192, 8)
		local hue = icon(rainbow, "Hue", 0, 0, 192)
		hue.Size = full
		round(hue, 4)
		local function indicator(bar)
			local outer = panel(bar, "Thumb", 0, 0, 18, 18, textColor, 9)
			outer.AnchorPoint = Vector2.new(0.5, 0.5)
			return outer
		end
		local thumb = indicator(rainbow)
		local extra = if initialOpacity then 24 else 0
		local advanced = panel(picker, "Advanced", 0, 212, 220, 70 + extra)
		advanced.Visible = false
		local alphaBar, alphaColor, alphaThumb
		if initialOpacity then
			alphaBar = panel(advanced, "Opacity", 16, 3, 192, 12)
			checker(alphaBar, 192, 12)
			alphaColor = panel(alphaBar, "Tint", 0, 0, 192, 12, white, 3)
			new("UIGradient", alphaColor, { Transparency = NumberSequence.new(1, 0) })
			alphaThumb = indicator(alphaBar)
		end

		local inputs = {}
		local function channel(name, x, w, color)
			local box = panel(advanced, name, x, extra, w, 28, track, 5)
			local ring = border(box, line, 1)
			label(box, if name == "Hex" then "#" else name, 3, 0, 16, 28, 12, color, center)
			local input = field(box, "Value", 18, 0, w - 18, 28, 10, "")
			input.TextXAlignment = center
			input.Focused:Connect(function()
				tween(ring, { Color = win.From })
			end)
			input.FocusLost:Connect(function()
				tween(ring, { Color = line })
				local text = input.Text:match("^%s*(.-)%s*$")
				if name == "Hex" then
					text = text:gsub("^#", "")
					if #text == 3 then
						text = text:gsub(".", "%0%0")
					end
					if (#text == 6 or (#text == 8 and ctrl.Opacity)) and text:match("^%x+$") then
						local opacity = if #text == 8 then tonumber(text:sub(7), 16) / 255 else ctrl.Opacity
						ctrl:SetColor(Color3.fromHex(text:sub(1, 6)), opacity)
					end
				else
					local n = tonumber(text)
					if n and n == n then
						local c = ctrl.Value
						local ch = math.clamp(MathRound(n), 0, 255) / 255
						ctrl:Set(
							Color3.new(
								if name == "R" then ch else c.R,
								if name == "G" then ch else c.G,
								if name == "B" then ch else c.B
							)
						)
					end
				end
				ctrl._draw(ctrl.Value)
			end)
			inputs[name] = input
		end
		channel("Hex", 6, 84, gray)
		channel("R", 92, 40, rgb(255, 111, 125))
		channel("G", 134, 39, rgb(100, 236, 163))
		channel("B", 175, 40, rgb(116, 173, 255))
		local function action(parent, name, x, y, w, caption, fn)
			local btn = round(button(parent, name, x, y, w, 25), 9)
			btn.BackgroundTransparency = 0
			btn.BackgroundColor3 = line
			hover(btn, btn, "BackgroundColor3", line, rgb(40, 42, 49))
			label(btn, caption, 2, 0, w - 4, 25, 15, gray, center)
			btn.Activated:Connect(fn)
		end
		action(picker, "Copy", 11, 180, 94, "Copy", function()
			win._copied = { ctrl.Value, ctrl.Opacity }
		end)
		action(picker, "Paste", 115, 180, 94, "Paste", function()
			if win._copied then
				ctrl:SetColor(win._copied[1], win._copied[2])
			end
		end)
		action(advanced, "Reset", 11, 36 + extra, 198, "Сброс", function()
			ctrl:SetColor(default, initialOpacity)
		end)
		local h, s, v = 0, 1, 1
		local function refresh()
			cursor.Position = UDim2.fromScale(s, 1 - v)
			thumb.Position = UDim2.fromScale(huePosition(h), 0.5)
			surface.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		end
		ctrl._draw = function(col)
			local hueValue, sat, val = col:ToHSV()
			if sat > 0 and val > 0 then
				h = hueValue
			end
			if val > 0 then
				s = sat
			end
			v = val

			swatch(col)
			if ctrl.Opacity then
				alphaColor.BackgroundColor3 = col
				alphaThumb.Position = UDim2.fromScale(ctrl.Opacity, 0.5)
			end
			inputs.Hex.Text = col:ToHex():upper()
				.. (if ctrl.Opacity then string.format("%02X", MathRound(ctrl.Opacity * 255)) else "")
			for _, k in { "R", "G", "B" } do
				inputs[k].Text = tostring(MathRound(col[k] * 255))
			end
			refresh()
		end
		for _, bar in { rainbow, surface, alphaBar } do
			local pad = if bar == surface then 0 else 6
			drag(
				win,
				button(bar, "Choose", 0, -pad, bar.Size.X.Offset, bar.Size.Y.Offset + pad * 2),
				function(p)
					local function set(q)
						if bar == alphaBar then
							ctrl:SetOpacity(fraction(q, bar))
							return
						end
						if bar == rainbow then
							h = math.min(hueAt(fraction(q, bar)), 0.99999)
						else
							s = fraction(q, bar)
							v = 1
								- math.clamp(
									(q.Y - bar.AbsolutePosition.Y) / math.max(bar.AbsoluteSize.Y, 1),
									0,
									1
								)
						end
						ctrl:Set(Color3.fromHSV(h, s, v))
						refresh()
					end
					set(p)
					return set
				end,
				self.Scroll
			)
		end
	end
	ctrl:Set(default, true)
	return ctrl
end

local HUD = {}
HUD.__index = HUD
local function hudInk(hud, widget, object, corners, span)
	local ink = hud.Window:_paint(object, 0, corners, nil, span)
	hud._inks[ink] = widget
	return ink
end

local function textWidth(text, size)
	return safeTextWidth(text, size)
end

local function bindRow(hud, id)
	local box = panel(hud._list, "Binding", 0, 0, 0, 26)
	box.Size = UDim2.new(1, 0, 0, 26)
	box.ClipsDescendants = true
	local caption = label(box, "", 6, 0, 120, 26, 14)
	local key = label(box, "", 0, 0, 50, 26, 14, textColor, right)
	caption.AnchorPoint = Vector2.new(0, 1)
	caption.Position = UDim2.new(0, 6, 1, 0)
	key.AnchorPoint = Vector2.new(1, 1)
	key.Position = UDim2.new(1, -6, 1, 0)
	return { Box = box, Name = caption, Key = key, Progress = 0, Id = id }
end

function HUD:_bindings(allowed)
	local pending = {}
	for _, row in self._rows do
		pending[row.Id] = row
	end
	local width = self._minWidth
	local count = 0
	local function include(id, name, key)
		local row = pending[id]
		if not row then
			row = bindRow(self, id)
			table.insert(self._rows, row)
		end
		pending[id] = nil
		row.Active = true
		count += 1
		local shortcut = "[" .. (if hasName(key) then key.Name else tostring(key)) .. "]"
		if row.Name.Text ~= name or row.Key.Text ~= shortcut then
			row.Name.Text = name
			row.Key.Text = shortcut
			local keyWidth = textWidth(shortcut, 16) + 6
			row.Key.Size = px(keyWidth, 26)
			row.Name.Size = UDim2.new(1, -keyWidth - 20, 0, 26)
			row.Width = textWidth(name, 16) + keyWidth + 54
		end
		width = math.max(width, row.Width)
	end
	if allowed then
		if self._keys then
			for i, entry in self._keys do
				include(entry.Id or (entry.Name .. "#" .. i), entry.Name, entry.Key)
			end
		else
			for _, item in self.Window._bindings do
				if item.Enabled and item.Key ~= Enum.KeyCode.Unknown then
					include(item, item.Name, item.Key)
				end
			end
		end
	end
	if count > 0 then
		for _, row in pending do
			row.Active = false
		end
		self._widthGoal = math.min(width, 360)
		if self._progress == 0 then
			self._width = self._widthGoal
			for _, row in self._rows do
				row.Progress = if row.Active then 1 else 0
			end
		end
	elseif allowed and self.Window.Visible then
		for _, row in self._rows do
			row.Active = false
		end
		self._widthGoal = self._widthGoal or self._minWidth
		self._width = self._width or self._widthGoal
	end
	self._open = allowed and (count > 0 or self.Window.Visible)
	self._moving = true
	self:_animateKeys(0)
end

function HUD:_animateKeys(dt)
	local instant = not self.Window.Animations
	local goal = if self._open then 1 else 0
	local delta = if self._open then dt / 0.32 else -dt / 0.25
	local p = if instant then goal else math.clamp(self._progress + delta, 0, 1)
	self._progress = p
	self.Keybinds.Visible = self._open or p > 0
	self.Root.Visible = self._shown or self.Keybinds.Visible
	local moving = p ~= goal
	if not self.Keybinds.Visible then
		self._moving = false
		self._pop.Scale = 0.01
		return
	end
	local t = p - 1
	self._pop.Scale = math.max(0.01, 1 + 2.7 * t * t * t + 1.7 * t * t)
	if self._open then
		local width = self._width + (self._widthGoal - self._width) * (1 - math.exp(-dt * 18))
		self._width = if instant or math.abs(width - self._widthGoal) < 0.5 then self._widthGoal else width
		moving = moving or self._width ~= self._widthGoal
		for i = #self._rows, 1, -1 do
			local row = self._rows[i]
			local target = if row.Active then 1 else 0
			row.Progress = if instant
				then target
				else math.clamp(row.Progress + (if row.Active then dt / 0.19 else -dt / 0.15), 0, 1)
			moving = moving or row.Progress ~= target
			if not row.Active and row.Progress == 0 then
				row.Box:Destroy()
				table.remove(self._rows, i)
			end
		end
	end
	local y = 0
	for _, row in self._rows do
		local f = row.Progress
		local height = 26 * f * f * (3 - 2 * f)
		row.Box.Position = px(0, MathRound(y))
		row.Box.Size = UDim2.new(1, 0, 0, MathRound(height))
		row.Name.TextTransparency = 1 - f
		row.Key.TextTransparency = 1 - f
		y += height
	end
	local size = px(MathRound(self._width), 32 + MathRound(y))
	if self.Keybinds.Size ~= size then
		self.Keybinds.Size = size
		self:_fitKeys()
	end
	self._moving = moving
end

function HUD:_sync()
	self._dirty = false
	local show = self.Visible and (not self.Module or self.Module:Get())
	local gameplay = show and (not self.Window.Visible or self.ShowInMenu)
	local function selected(key)
		return not self.Elements or TableFind(self.Elements.Value, key) ~= nil
	end
	self._shown = show
	self.Watermark.Visible = show and not self._hidden.Watermark and selected("Ватермарк")
	local dimmed = self.Window.Visible and not self.ShowInMenu
	if self._dimmed ~= dimmed then
		self._dimmed = dimmed
		tween(
			self._title,
			{ TextTransparency = if dimmed then 0.62 else 0 },
			if self.Window.Animations then 0.18 else 0
		)
	end
	self:_bindings(gameplay and not self._hidden.Keybinds and selected("Кей-бинды"))
	local y = 0
	for i = #self._stats, 1, -1 do
		local row = self._stats[i]
		row.Frame.Visible = selected(row.Option) and not self._hidden[row.Id]
		if row.Frame.Visible then
			y += 18
			row.Frame.Position = UDim2.new(0, 0, 1, -y)
		end
	end
	self.Stats.Visible = gameplay and not self._hidden.Stats and y > 0
	if not self.Stats.Visible then
		self._frames, self._seconds = 0, 0
	end
	self:_paint()
end

local function escapeText(text)
	return (tostring(text):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

function HUD:_clampPosition(name)
	local viewport = self.Window.Root.AbsoluteSize
	if viewport.X <= 0 or viewport.Y <= 0 then
		return
	end
	local frame, scale = self[name], self._scales[name].Scale
	local pos, anchor = frame.Position, frame.AnchorPoint
	local width, height = frame.Size.X.Offset * scale, frame.Size.Y.Offset * scale
	local x, y = viewport.X * pos.X.Scale + pos.X.Offset, viewport.Y * pos.Y.Scale + pos.Y.Offset
	local minX, minY = 6 + width * anchor.X, 6 + height * anchor.Y
	local maxX = math.max(minX, viewport.X - 6 - width * (1 - anchor.X))
	local maxY = math.max(minY, viewport.Y - 6 - height * (1 - anchor.Y))
	local target = UDim2.new(
		pos.X.Scale,
		math.clamp(x, minX, maxX) - viewport.X * pos.X.Scale,
		pos.Y.Scale,
		math.clamp(y, minY, maxY) - viewport.Y * pos.Y.Scale
	)
	if target ~= pos then
		frame.Position = target
	end
end

function HUD:SetPosition(name, position)
	assert(self._scales[name], "Unknown HUD element")
	assert(position ~= nil and position.X ~= nil and position.Y ~= nil, "Expected a UDim2 position")
	self._placed[name] = true
	self[name].Position = position
	self:_clampPosition(name)
end

function HUD:_dragWidget(name, handle)
	local win, frame = self.Window, self[name]
	drag(win, handle, function(start)
		if not self.Root.Visible or not frame.Visible then
			return
		end
		local origin = frame.AbsolutePosition - self.Root.AbsolutePosition
		local size, anchor = frame.AbsoluteSize, frame.AnchorPoint
		origin += Vector2.new(size.X * anchor.X, size.Y * anchor.Y)
		return function(point)
			local viewport = win.Root.AbsoluteSize
			if viewport.X <= 0 or viewport.Y <= 0 then
				return
			end
			local delta = point - start
			self:SetPosition(
				name,
				UDim2.fromScale((origin.X + delta.X) / viewport.X, (origin.Y + delta.Y) / viewport.Y)
			)
		end
	end, false)
end

function HUD:_fitKeys()
	local viewport = self.Window.Root.AbsoluteSize
	local size = self.Keybinds.Size
	local maxScale = math.min((viewport.X - 12) / size.X.Offset, (viewport.Y - 12) / size.Y.Offset)
	self._scales.Keybinds.Scale = math.max(0.1, math.min(self._scale or 1, maxScale))
	self:_clampPosition("Keybinds")
end

function HUD:_fit()
	local viewport = self.Window.Root.AbsoluteSize
	if viewport.X <= 0 or viewport.Y <= 0 then
		return
	end
	local scale = math.clamp(math.min(viewport.X / 1920, viewport.Y / 1010), 0.82, 1.35)
	self._scale = scale
	for name, uiScale in self._scales do
		if name == "Keybinds" then
			continue
		end
		uiScale.Scale =
			math.max(0.1, math.min(scale, (viewport.X - 16) / math.max(self[name].Size.X.Offset, 1)))
	end
	self:_fitKeys()
	local top, inset
	pcall(function()
		local guiService = game:GetService("GuiService")
		top = guiService.TopbarInset
		inset = guiService:GetGuiInset()
	end)
	if type(top) ~= "table" then
		top = { Min = { X = 0 } }
	end
	if type(inset) ~= "table" then
		inset = { Y = 0 }
	end
	local width = self.Watermark.Size.X.Offset * self._scales.Watermark.Scale
	local safeX = if top then top.Min.X else 0
	local y = 7
	if inset.Y > 0 and (safeX <= 0 or safeX + width + 16 > viewport.X) then
		safeX, y = 0, inset.Y + 7
	end
	if
		not self._placed.Watermark and (not self._markPosition or self._markPosition == self.Watermark.Position)
	then
		self._markPosition = px(safeX + 8, y)
		self.Watermark.Position = self._markPosition
	end
	self:_clampPosition("Watermark")
	self:_clampPosition("Stats")
end

function HUD:_clock()
	local time = safeDate("%I:%M %p")
	if self._time == time then
		return
	end
	self._time = time
	local parts = self._parts
	parts[4] = time
	local plain = table.concat(parts, " » ")
	local rich = {}
	for i, value in parts do
		rich[i] = escapeText(value)
	end
	self._title.Text = table.concat(rich, ' <font color="#aaaaae">»</font> ')
	self.Watermark.Size = px(textWidth(plain, 16) + 18, 29)
	self:_fit()
end

function HUD:_paint()
	if not self.Root.Visible then
		return
	end
	for ink, widget in self._inks do
		if widget.Visible and (widget == self.Keybinds or widget == self.Watermark or self.Stats.Visible) then
			self.Window:_updateInk(ink)
		end
	end
end

function HUD:SetVisible(enabled)
	self.Visible = enabled == true
	self:_sync()
end
function HUD:SetElementVisible(name, enabled)
	assert(self._scales[name] or name == "Ping" or name == "FPS" or name == "Coords", "Unknown HUD element")
	self._hidden[name] = not enabled
	self:_sync()
end
function HUD:SetKeybinds(entries)
	self._keys = entries
	self:_sync()
end
function HUD:_step(dt)
	if self._dirty then
		self:_sync()
	end
	if self._moving then
		self:_animateKeys(dt)
	end
	if not self.Root.Visible then
		return
	end
	self._seconds += dt
	self._frames += 1
	if self._seconds < 0.5 then
		return
	end
	if self.Watermark.Visible then
		self:_clock()
	end
	if self.Stats.Visible then
		local player = Players.LocalPlayer
		local root = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local ping
		if self._stats[1].Frame.Visible and player and player.GetNetworkPing then
			local ok, result = pcall(player.GetNetworkPing, player)
			if ok then
				ping = MathRound(result * 1000)
			end
		end
		self._stats[1].Value.Text = tostring(ping or "—")
		self._stats[2].Value.Text = tostring(MathRound(self._frames / self._seconds))
		local p = root and root.Position
		self._stats[3].Value.Text = if p
			then string.format("%d %d %d", math.floor(p.X), math.floor(p.Y), math.floor(p.Z))
			else "—"
	end
	self._frames, self._seconds = 0, 0
end

local function hudBox(hud, name, position, width, height)
	local frame = panel(hud.Root, name, 0, 0, width, height)
	frame.Position = position
	hud[name] = frame
	hud._scales[name] = new("UIScale", frame, { Scale = 1 })
	local handle = button(frame, "Move", 0, 0, 0, 0)
	handle.Size = full
	handle.ZIndex = 5
	hud:_dragWidget(name, handle)
	return frame
end

function Window:HUD(options)
	if self._hud then
		return self._hud
	end
	local o = options or {}
	local hud = setmetatable({
		Window = self,
		Visible = o.Visible ~= false,
		ShowInMenu = o.ShowInMenu ~= false,
		Module = o.Module,
		Elements = o.Elements,
		_hidden = {},
		_placed = {},
		_scales = {},
		_inks = {},
		_stats = {},
		_rows = {},
		_seconds = 0,
		_frames = 0,
		_keys = o.Keybinds,
		_progress = 0,
	}, HUD)
	self._hud = hud
	local root = panel(self.Root, "HUD", 0, 0, 0, 0)
	root.Size = full
	root.ZIndex = 2
	hud.Root = root

	local mark = hudBox(hud, "Watermark", px(8, 7), 320, 29)
	shadow(mark, 320, 29, 13)
	local rim = panel(mark, "Rim", 0, 0, 320, 29, white, 13)
	rim.Size = full
	hudInk(hud, mark, rim, 13)
	local inset = panel(rim, "Inset", 2, 2, 0, 25, rgb(12, 12, 15), 11)
	inset.Size = UDim2.new(1, -4, 1, -4)
	hud._parts = {
		string.upper(o.Title or "Phobia"),
		tostring(o.Name or self.Author),
		"UID: " .. tostring(o.UID or (Players.LocalPlayer and Players.LocalPlayer.UserId) or 0),
	}
	local title = label(inset, "", 0, 0, 0, 25, 14, textColor, center)
	title.Size = full
	title.RichText = true
	title.TextScaled = true
	title.TextWrapped = false
	new("UITextSizeConstraint", title, { MinTextSize = 10, MaxTextSize = 16 })
	hud._title = title

	local keys = hudBox(hud, "Keybinds", UDim2.fromScale(0.208, 0.465), 176, 58)
	hud._minWidth = math.max(132, textWidth("Keybinds", 24) + 24)
	keys.Visible = false
	local surface = panel(keys, "Surface", 0, 0, 176, 58)
	surface.AnchorPoint = Vector2.new(0.5, 0.5)
	surface.Position = UDim2.fromScale(0.5, 0.5)
	surface.Size = full
	hud._pop = new("UIScale", surface, { Scale = 0.01 })
	shadow(surface, 176, 58, 9)
	local fill = panel(surface, "Fill", 0, 0, 176, 58, white, 9)
	fill.Size = full
	hudInk(hud, keys, fill, 9)
	local header = label(fill, "Keybinds", 0, 0, 176, 30, 21, textColor, center)
	header.Size = UDim2.new(1, 0, 0, 30)
	local body = panel(fill, "Body", 2, 30, 172, 26, black, 7)
	body.ClipsDescendants = true
	body.Size = UDim2.new(1, -4, 1, -32)
	panel(body, "Join", 0, 0, 172, 7, black).Size = UDim2.new(1, 0, 0, 7)
	local list = panel(body, "Rows", 0, 0, 172, 26)
	list.Size = full
	list.ClipsDescendants = true
	hud._list = list

	local stats = hudBox(hud, "Stats", UDim2.new(0, 4, 1, -28), 220, 54)
	stats.AnchorPoint = Vector2.new(0, 1)
	for i, def in { { "Ping", "Пинг" }, { "FPS", "Фпс" }, { "Coords", "Координаты" } } do
		local lineBox = panel(stats, def[1], 0, 18 * (i - 1), 220, 18)
		local prefix = def[1] .. ":"
		local w = textWidth(prefix, 16) + 4
		local name = label(lineBox, prefix, 0, 0, w, 18, 14, white)
		local value = label(lineBox, "—", w, 0, 220 - w, 18, 14, rgb(200, 200, 204))
		name.TextStrokeTransparency = 0.72
		value.TextStrokeTransparency = 0.6
		local ink = self:_paint(name, (i - 1) * 0.065, nil, nil, 0.055)
		hud._inks[ink] = lineBox
		hud._stats[i] = { Frame = lineBox, Value = value, Option = def[2], Id = def[1] }
	end
	hud:_clock()
	for name, position in self._hudPositions or {} do
		hud:SetPosition(name, position)
	end
	hud:_sync()
	return hud
end

function Window:Export()
	local state = {
		version = 1,
		values = {},
		keys = {},
		opacity = {},
		from = self.From:ToHex(),
		to = self.To:ToHex(),
		scale = self.Zoom,
		blur = self.Blur,
		animations = self.Animations,
		mode = self.ColorMode,
		speed = self.ColorSpeed,
		fadeFrom = self.FadeFrom:ToHex(),
		fadeTo = self.FadeTo:ToHex(),
		fixed = self.Fixed:ToHex(),
		shadows = self.MainShadow.Visible,
	}
	local positions = self._hudPositions or {}
	if self._hud then
		positions = {}
		for name in self._hud._placed do
			positions[name] = self._hud[name].Position
		end
	end
	state.hudPositions = {}
	for name, position in positions do
		state.hudPositions[name] = {
			position.X.Scale,
			position.X.Offset,
			position.Y.Scale,
			position.Y.Offset,
		}
	end
	for id, item in self._values do
		if id:sub(1, 1) == "@" then
			continue
		end
		local v = item:Get()
		if item.Key then
			state.keys[id] = item.Key.Name
		end
		if item.Kind == "ColorPicker" then
			v = v:ToHex()
			state.opacity[id] = item.Opacity
		end
		if item.Kind ~= "Keybind" then
			state.values[id] = v
		end
	end
	return Http:JSONEncode(state)
end
local function hex(s)
	if type(s) == "string" and s:match("^%x%x%x%x%x%x$") then
		return Color3.fromHex(s)
	end
end
function Window:Import(str, silent)
	local ok, state = pcall(function()
		return Http:JSONDecode(str)
	end)
	if
		not ok
		or type(state) ~= "table"
		or state.version ~= 1
		or type(state.values) ~= "table"
		or type(state.keys) ~= "table"
	then
		return false, "Некорректный профиль"
	end
	self:_endBind()
	if type(state.animations) == "boolean" then
		self:SetAnimations(state.animations)
	end
	if type(state.blur) == "number" then
		self:SetBlur(state.blur)
	end
	if type(state.shadows) == "boolean" then
		self:SetShadows(state.shadows)
	end
	for id, value in state.values do
		local item = self._values[id]
		if not item or id:sub(1, 1) == "@" or item.Kind == "Keybind" then
			continue
		end
		if item.Kind == "ColorPicker" then
			local opacity = if type(state.opacity) == "table" then state.opacity[id] else nil
			item:SetColor(hex(value), opacity, silent)
			continue
		end
		if item.Kind or type(value) == "boolean" then
			item:Set(value, silent)
		end
	end
	for id, name in state.keys do
		local item = self._values[id]
		if item and item.Key and type(name) == "string" then
			local valid, k = pcall(function()
				return Enum.KeyCode[name]
			end)
			if valid and k then
				item:SetKey(k)
			end
		end
	end
	local a, b = hex(state.from), hex(state.to)
	self:SetColorSpeed(state.speed or 1)
	self._start:Set(hex(state.fadeFrom) or a or self.From)
	self._finish:Set(hex(state.fadeTo) or b or self.To)
	self._fixed:Set(hex(state.fixed) or a or self.From)
	self:SetColorMode(if TableFind(modes, state.mode) then state.mode else "Theme")
	if a and b then
		self:SetTheme(a, b)
	end
	if type(state.scale) == "number" and state.scale == state.scale then
		self:SetScale(state.scale)
	end
	if type(state.hudPositions) == "table" then
		self._hudPositions = {}
		for _, name in { "Watermark", "Keybinds", "Stats" } do
			local position = state.hudPositions[name]
			if type(position) ~= "table" then
				continue
			end
			local valid = true
			for i = 1, 4 do
				local value = position[i]
				if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then
					valid = false
					break
				end
			end
			if valid then
				local value = UDim2.new(position[1], position[2], position[3], position[4])
				self._hudPositions[name] = value
				if self._hud then
					self._hud:SetPosition(name, value)
				end
			end
		end
	end
	return true
end
function Window:Settings(name, id)
	return section(self, name, id or name)
end
local function tile(win, page, name, subtitle, activate)
	local box = panel(win.Grid, name, 0, 0, 245, 62, black, 9)
	box.Visible = false
	local stroke = border(box)
	local hit = button(box, "Select", 0, 0, 245, 62)
	hit.Activated:Connect(activate)

	local title = label(box, name, 12, 6, 216, 25, 17)
	local desc = label(box, subtitle, 12, 32, 220, 22, 12, gray)
	local row = {
		Page = page,
		Index = lower(name .. " " .. subtitle),
		Frame = box,
		Stroke = stroke,
		Title = title,
		Desc = desc,
	}
	table.insert(win._tiles, row)
	return row
end

function Window:Notify(message, kind)
	if self._dead then
		return
	end
	local toast = self._toast
	self._serial = (self._serial or 0) + 1
	local seq = self._serial
	self._message.Text = message
	for name, glyph in self._indicators do
		glyph.Visible = name == (kind or "Info")
	end
	toast.Visible = true
	toast.Position = UDim2.new(1, if self.Animations then 292 else -16, 1, -12)
	tween(toast, { Position = UDim2.new(1, -16, 1, -12) }, 0.24, Enum.EasingStyle.Quart)
	task.delay(2.2, function()
		if not self._dead and self._serial == seq then
			local duration = if self.Animations then 0.18 else 0
			tween(toast, { Position = UDim2.new(1, 292, 1, -12) }, duration)
			task.delay(duration, function()
				if not self._dead and self._serial == seq then
					toast.Visible = false
				end
			end)
		end
	end)
end

function Window:_choosePage(page)
	self._page = page
	self:Search("")
	self:_layout(true)
	self:_enterGrid()
end
function Window:OpenProfiles()
	self:_choosePage("Configs")
end
function Window:OpenThemes()
	self:_choosePage("Themes")
end
function Window:OpenSettings()
	self._zoom:Set(self.Zoom, true)
	self._start:Set(self.FadeFrom, true)
	self._finish:Set(self.FadeTo, true)
	self.SettingsPanel:Open()
end

local presets = {
	{ "Фиолетово-голубой", "5433ff", "00ffff" },
	{ "Конфетный", "fc00ff", "00dbde" },
	{ "Сиреневый", "c8a2c8", "b93b8f" },
	{ "Мятно-малиновый", "0abfbc", "fc354c" },
	{ "Супермен", "0099f7", "f11712" },
	{ "Рубиновый", "e0115f", "9b111e" },
	{ "Космос", "c33764", "1d2671" },
	{ "Аметисто-желтый", "8e43ed", "f0ec8b" },
	{ "Персиковый", "ffcba4", "f47c64" },
	{ "Лавандовый", "b57edc", "7f50c0" },
	{ "Лунада", "5433ff", "a5fecb" },
	{ "Пурпурно-морской", "8360c3", "2ebf91" },
	{ "Солнечный закат", "ff4500", "ffa500" },
	{ "Оранжево-розовый", "ff6347", "ff69b4" },
	{ "Черника", "29293d", "5a5a7a" },
	{ "Эвкалиптовый", "44d7a8", "006442" },
	{ "Мятный шоколад", "98fb98", "006400" },
	{ "Малиновый смузи", "ffb6c1", "ff1493" },
	{ "Обморожение", "00ffff", "003333" },
	{ "Холодная ягода", "d5ccea", "491f7a" },
	{ "Грозовое море", "4158d0", "151515" },
	{ "Лаймовый", "51982d", "c2d544" },
	{ "Рассвет", "eb759b", "fabb85" },
	{ "Лиловый", "725acb", "ac9aee" },
	{ "Сумерки", "3638a9", "913bd4" },
	{ "Небесный", "3575dc", "58b8ff" },
	{ "Вишнёвый", "951040", "ed4755" },
}
local function themeCards(win)
	win.Themes = {}
	for i, preset in presets do
		local name = preset[1]
		local first, last = Color3.fromHex(preset[2]), Color3.fromHex(preset[3])
		local codes = "#ff" .. preset[2] .. "\n#ff" .. preset[3]
		local entry = tile(win, "Themes", name, codes, function()
			win:SetTheme(first, last)
			win:SetColorMode("Theme")
		end)
		entry.First, entry.Last = first, last
		entry.Index = entry.Index .. " " .. i
		local box = entry.Frame
		box.Size = px(161, 67)
		box.Select.Size = full
		box.BackgroundColor3 = white
		box:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 14)
		local fill = ColorSequence.new(first, last)
		new("UIGradient", box, { Color = fill, Rotation = 90 })
		entry.Title.Size = px(140, 20)
		entry.Title.Position = px(12, 4)
		entry.Title.TextSize = 14
		entry.Title.TextColor3 = textColor
		entry.Title.TextScaled = true
		entry.Title.TextWrapped = false
		new("UITextSizeConstraint", entry.Title, { MinTextSize = 9, MaxTextSize = 14 })
		entry.Desc.Position = px(12, 31)
		entry.Desc.Size = px(110, 31)
		entry.Desc.TextSize = 12.2
		entry.Desc.TextColor3 = textColor
		local badge = panel(box, "Number", 128, 36, 27, 25, textColor, 7)
		label(badge, tostring(i), 0, 0, 27, 25, 13, black, center)
		entry.Stroke.Enabled = false
		local ring = panel(box, "Ring", -3, -3, 167, 73, nil, 17)
		entry.Stroke = border(ring, white, 2)
		entry.Stroke.Transparency = 1
		new("UIGradient", entry.Stroke, { Color = fill, Rotation = 25 })
		hover(box.Select, box, "BackgroundColor3", white, rgb(236, 236, 236))
		table.insert(win.Themes, entry)
	end
end

local function appearance(win)
	local settings = win:Settings("Интерфейс", "@ui")
	win.SettingsPanel = settings
	local a, b, animate, blur = win.From, win.To, win.Animations, win.Blur
	settings:Section("Цвета")
	win._mode = settings:Dropdown({
		Name = "Режим цвета",
		Options = modes,
		Default = win.ColorMode,
		Callback = function(v)
			win:SetColorMode(v)
		end,
	})
	local function palette(name, property, mode)
		local ctrl = settings:ColorPicker({
			Name = name,
			Default = win[property],
			Callback = function(v)
				win[property] = v
				win:_refreshInk()
			end,
		})
		return ctrl:ShowWhen(win._mode, mode)
	end
	win._start = palette("Первый цвет", "FadeFrom", "Fade")
	win._finish = palette("Второй цвет", "FadeTo", "Fade")
	win._fixed = palette("Цвет", "Fixed", "Static")
	win._speed = settings
		:Slider({
			Name = "Скорость переливания",
			Min = 0.1,
			Max = 3,
			Step = 0.1,
			Default = win.ColorSpeed,
			Callback = function(v)
				win:SetColorSpeed(v)
			end,
		})
		:ShowWhen(win._mode, function(v)
			return v ~= "Static"
		end)
	settings:Section("Интерфейс")

	win._motionOption = settings:Switch({
		Name = "Анимации",
		Default = win.Animations,
		Callback = function(v)
			win:SetAnimations(v)
		end,
	})
	win._shadowOption = settings:Switch({
		Name = "Тени",
		Default = true,
		Callback = function(v)
			win:SetShadows(v)
		end,
	})
	win._blurOption = settings:Slider({
		Name = "Размытие фона",
		Min = 0,
		Max = 32,
		Step = 1,
		Default = blur,
		Callback = function(value)
			win:SetBlur(value)
		end,
	})
	win._zoom = settings:Slider({
		Name = "Масштаб",
		Min = 0.6,
		Max = 1.6,
		Step = 0.05,
		Default = win.Zoom,
		Callback = function(v)
			win:SetScale(v)
		end,
	})
	settings:Button({
		Name = "Сбросить оформление",
		Icon = "Visual",
		Callback = function()
			win.Offset = Vector2.zero
			for _, page in win._panels do
				page.Position = nil
			end
			win:SetTheme(a, b)
			win._start:Set(a)
			win._finish:Set(b)
			win._fixed:Set(a)
			win:SetColorMode("Theme")
			win:SetColorSpeed(1)
			win:SetShadows(true)
			win:SetAnimations(animate)
			win:SetBlur(blur)
			win:SetScale(1)
		end,
	})
	settings:Button({
		Name = "Скрыть меню",
		Icon = "Exit",
		Callback = function()
			win:SetVisible(false)
		end,
	})
	themeCards(win)
	win:SetTheme(a, b)
end

local function profiles(win)
	local configs = win:Settings("Configs", "@profiles")
	win.Profiles = configs
	local saved = {}
	configs:Section("Профиль")
	local name = configs:Input({ Name = "Название", Default = "NewConfig1" })
	local function loadProfile(id)
		if not saved[id] then
			win:Notify("Профиль не найден", "Error")
			return
		end
		name:Set(id, true)
		if win:Import(saved[id].data) then
			win:Notify("Загружен профиль " .. id, "Success")
		end
	end
	local function removeProfile(id)
		local item = saved[id]
		if not item then
			win:Notify("Профиль не найден", "Error")
			return
		end
		table.remove(win._tiles, TableFind(win._tiles, item.view))
		item.view.Frame:Destroy()
		saved[id] = nil
		win:_layout(false)
		win:Notify("Удалён профиль " .. id, "Info")
	end
	local function tool(parent, key, x, width, iconName, caption)
		local b = round(button(parent, key, x, 7, width, 29), 10)
		local ink = nil
		if caption then
			b.BackgroundColor3 = white
			b.BackgroundTransparency = 0
			ink = win:_paint(b, 0, 10)
			ink.Glow = glow(b, win.From, 10)
			label(b, caption, 30, 0, width - 32, 29, 15, white)
		end
		icon(b, iconName, if caption then 9 else 6, 6, 17, textColor)
		return b, ink
	end
	local function saveProfile(id)
		id = id:match("^%s*(.-)%s*$")
		if id == "" or utf8.len(id) > 32 then
			win:Notify("Введите от 1 до 32 символов", "Error")
			return
		end
		name:Set(id, true)
		if not saved[id] then
			local item = tile(win, "Configs", id, "", function()
				name:Set(id, true)
				configs:Open()
			end)
			local box = item.Frame
			box.Size = px(520, 54)
			box.Select.Size = px(360, 54)
			item.Title.Size = px(345, 24)
			item.Title.Position = px(10, 4)
			item.Title.TextSize = 16
			item.Desc.Text = "Created:"
			item.Desc.TextColor3 = muted
			item.Desc.TextSize = 14
			item.Desc.Size = px(64, 20)
			item.Desc.Position = px(10, 29)
			local stamp = safeDate("%d.%m %H:%M")
			local author = win.Author
			item.Index = lower(id .. " " .. stamp .. " " .. author)
			label(box, "Author:", 151, 29, 58, 20, 12.4, muted)
			local date = label(box, stamp, 74, 29, 78, 20, 12.4, white)
			local by = label(box, author, 210, 29, 150, 20, 12.4, white)
			local apply, ink = tool(box, "Load", 423, 89, "Load", "Load")
			apply.Position = px(423, 12)
			item.Inks = { ink, win:_paint(date, 0, nil, nil, 0.35), win:_paint(by, 0, nil, nil, 0.35) }
			local del = tool(box, "Delete", 363, 30, "Trash")
			local save = tool(box, "Save", 393, 30, "Save")
			del.Position = px(363, 12)
			save.Position = px(393, 12)
			apply.Activated:Connect(function()
				loadProfile(id)
			end)
			del.Activated:Connect(function()
				removeProfile(id)
			end)
			save.Activated:Connect(function()
				saveProfile(id)
			end)
			saved[id] = { view = item }
		end
		saved[id].data = win:Export()
		win:_layout(false)
		win:Notify("Сохранён профиль " .. id, "Success")
	end
	local create, ink = tool(win.Main, "Create", 576, 103, "Plus", "Create")
	create.Position = px(576, 21)
	win.Create, win._createInk = create, ink
	create.Visible = false
	create.Activated:Connect(function()
		local i = 1
		while saved["NewConfig" .. i] do
			i += 1
		end
		win:Search("")
		saveProfile("NewConfig" .. i)
		win.Grid.CanvasPosition =
			Vector2.new(0, math.max(0, win.Grid.AbsoluteCanvasSize.Y - win.Grid.AbsoluteWindowSize.Y))
	end)
	configs:Button({
		Name = "Сохранить",
		Icon = "Save",
		Callback = function()
			saveProfile(name:Get())
		end,
	})

	configs:Button({
		Name = "Загрузить",
		Icon = "Load",
		Callback = function()
			loadProfile(name:Get())
		end,
	})
	configs:Button({
		Name = "Удалить",
		Icon = "Trash",
		Callback = function()
			removeProfile(name:Get())
		end,
	})
	configs:Section("Перенос настроек")
	local json =
		configs:Input({ Name = "JSON", Placeholder = "Скопируйте или вставьте JSON" })
	configs:Button({
		Name = "Экспорт",
		Icon = "Save",
		Callback = function()
			json:Set(win:Export())
			json.Box:CaptureFocus()
			json.Box.CursorPosition = utf8.len(json:Get()) + 1
			json.Box.SelectionStart = 1
			win:Notify("JSON выделен для копирования", "Info")
		end,
	})
	configs:Button({
		Name = "Импорт",
		Icon = "Load",
		Callback = function()
			local ok = win:Import(json:Get())
			win:Notify(
				if ok then "Профиль загружен" else "Ошибка JSON",
				if ok then "Success" else "Error"
			)
		end,
	})
end

function Window:_tools(folder, gear)
	local toast = panel(self.Root, "Notification", 0, 0, 282, 48, black, 9)
	toast.AnchorPoint = Vector2.new(1, 1)
	toast.ZIndex = 10
	toast.Visible = false
	border(toast)
	local caption = label(toast, "", 45, 0, 226, 48, 13)
	caption.Name = "Caption"
	self._message = caption
	caption.TextWrapped = true
	self._toast = toast
	self._indicators = {}
	for _, kind in { "Success", "Error", "Info" } do
		self._indicators[kind] = icon(toast, kind, 11, 12, 24)
	end
	appearance(self)
	profiles(self)
	folder.Activated:Connect(function()
		self.Profiles:Open()
	end)
	gear.Activated:Connect(function()
		self:OpenSettings()
	end)
end

sheetEncoded =
	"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"

alphaEncoded = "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"
alphaRawEncoded = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAD//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACeSzdi2XgQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABF+22M2SJgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABo+v//////xxcAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABfI///////6ZwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAcf//////////2RoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAX1P//////////eQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHL/////////////2RoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAF9T/////////////eQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABs////////////////1xgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABjX////////////////awAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQ8cqHE4u7++e7ewptzNwQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMvz/////////////////1xgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAY1//////////////////7MgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACFSs8v//////////////////8a1QBgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQEBAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACo////////////////////1xgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGNf///////////////////+nAAAAAAAAAAAAAAAAAAAAAAAAAAAAFobr///////////////////////////sgxQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgMAAAAAAAAAAAAAAAAAAAAAAAAAAAADAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOn/////////////////////1xgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABjX/////////////////////+cAAAAAAAAAAAAAAAAAAAAAAAAAB3Xw////////////////////////////////9IYLAAAAAAAAAAAAAAAAAAAAAAAAAAAAABJJfIiIiIiIiIiIiIiIiIiIiIiIiIiIfBQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIAAAsSERIOEBIRERERERERERERERERAgAAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAA+f//////////////////////1xgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAY1///////////////////////+AAAAAAAAAAAAAAAAAAAAAAAAE7c/////////////////////////////////////+FPAAAAAAAAAAAAAAAAAAAAAAAAAAFr9f//////////////////////////////yAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABACOo5O7t7unr7u3u7u7u7u7u7u7u7e3WplEAAAMAAAAAAAAAAAAAAAAAAAAAAAAAAADc////////////////////////1xgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGNf////////////////////////aAAAAAAAAAAAAAAAAAAAAAAuc//////////////////////////////////////////+WCAAAAAAAAAAAAAAAAAAAAAAAkP//////////////////////////////////qAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgEj5f///////////////////////////////8c2AAMAAAAAAAAAAAAAAAAAAAAAAAAAAIz/////////////////////////1xgAAAAAAAAAAAAAAAAAAAAAAAAAABjX/////////////////////////4wAAAAAAAAAAAAAAAAAAAAdz//////////////////////////////////////////////OGgAAAAAAAAAAAAAAAAAAAED+////////////////////////////////////gQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADAKv/+P7+/v7+/v7+/v7+/v7+/v7+/v7+/fz8//hYAAMAAAAAAAAAAAAAAAAAAAAAAAAAF+n/////////////////////////1xgAAAAAAAAAAAAAAAAAAAAAAAAY1//////////////////////////pFwAAAAAAAAAAAAAAAAAAJeX////////////////////////////////////////////////fJwAAAAAAAAAAAAAAAAAAqv//////////////////////////////////////WQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAL6f7+///////////////////////////////7//w4AAMAAAAAAAAAAAAAAAAAAAAAAAAAOfL/////////////////////////1xgAAAAAAAAAAAAAAAAAAAAAGNf/////////////////////////8zoAAAAAAAAAAAAAAAAAAB/h//////////////////////+sGBis///////////////////////pJgAAAAAAAAAAAAAAAADd///////////////////////////////////////3OAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABABLu//7////////////////////////////////8/9cGAQEAAAAAAAAAAAAAAAAAAAAAAAAAOvL/////////////////////////2RoAAAAAAAAAAAAAAAAAABfU//////////////////////////RAAAAAAAAAAAAAAAAAAAAZ2////////////////////////xoAABr////////////////////////fGgAAAAAAAAAAAAAAAP/////////////////////////////////////////pLRgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgNAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEe7//v/////////////////////////////////7/2AABAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL/////////////////////////2RoAAAAAAAAAAAAAAAAX1P/////////////////////////0QAAAAAAAAAAAAAAAAAAACc//////////////////////////AAAAAP/////////////////////////NBwAAAAAAAAAAAAAA//////////////////////////////////////////////////////////////////////////////7ZlxMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAR7v/+//////////////////////////////////z+wAACAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL/////////////////////////2RoAAAAAAAAAAAAAF9T/////////////////////////9EAAAAAAAAAAAAAAAAAAAACd//////////////////////////8AAAAA//////////////////////////+VAAAAAAAAAAAAAAD/////////////////////////////////////////////////////////////////////////////////5zwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABABHu//7///////////////7+/v7+/////////////v/rDwABAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL/////////////////////////2RoAAAAAAAAAABfU//////////////////////////RAAAAAAAAAAAAAAAAAAAAATv///////////////////////////wAAAAD///////////////////////////9NAAAAAAAAAAAAAP//////////////////////////////////////////////////////////////////////////////////5A8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAgICAgICAgICAgICAgICAgICAgICAgEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEe7//v////////////z////////8///////////+//0mAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL/////////////////////////2RoAAAAAAAAX1P/////////////////////////0QAAAAAAAAAAAAAAAAAAAAA3l////////////////////////////AAAAAP///////////////////////////+AKAAAAAAAAAAAA////////////////////////////////////////////////////////////////////////////////////igAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgEBAQEBAQEBAQEBAQEBAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAR7v/+///////////9///t7u7t/f/+//////////7//icAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL/////////////////////////2RoAAAAAF9T/////////////////////////9EAAAAAAAAAAAAAAAAAAAAAAhP//////////////////95+e9/////8AAAAA//////edn/f//////////////////4QAAAAAAAAAAAD////////////////////////////////////////////////////////////////////////////////////HAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQEBAQEBAQICAgICAgICAgICAgICAgICAgIDAwMDAwMDAwICAgICAgICAgICAgICAgICAgIBAQEBAQEBAQEBAQEBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABABHu//7//////////f+sMhMSEhIqmf/9/////////v/+JwACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL/////////////////////////2RoAABfU//////////////////////////RAAAAAAAAAAAAAAAAAAAAAABf1/////////////////+Q0AABW/////wAAAAD/////VQAANeT/////////////////8xMAAAAAAAAAAP////////////////////////////////////////////////////////////////////////////////////YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQEBAQICAgICAgICAgICAgICAgMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAgICAgICAgICAgICAgICAQEBAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEe7//v////////z/rgAAAAAAAAAAkv/8///////+//4nAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL/////////////////////////2RoX1P/////////////////////////0QAAAAAAAAAAAAAAAAAAAAAAAgv/////////////////RGQAAAAr/////AAAAAP////8IAAAAGtL/////////////////ggAAAAAAAAAA/////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAQEBAQEBAgICAgICAgICAgICAgMDAwMDAwMDAwMDAwMDBAQEBAQEBAQDAwMDAwMDAwMDAwMDAwICAgICAgICAgICAgIBAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAR7v/+///////+/v8vAQUBAQEBBAIU8f/+//////7//icAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL/////////////////////////3Nj/////////////////////////9EAAAAAAAAAAAAAAAAAAAAAAAAbr////////////////4hsAAAAAU/////8AAAAA/////1EAAAAAHOP////////////////rBgAAAAAAAAD/////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQEBAQECAgICAgICAgICAgMDAwMDAwMDAwMDBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEAwMDAwMDAwMDAwMCAgICAgICAgICAgEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABABHu//7///////7//iYAAgAAAAABAAHX//3//////v/+JwACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL///////////////////////////////////////////////////RAAAAAAAAAAAAAAAAAAAAAAAAAUv////////////////guAAAAAFH0/////xoAABr/////9FAAAAAAMPn///////////////9PAAAAAAAAAP////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQECAgICAgICAgIDAwMDAwMDAwMDBAQEBAQEBAQEBAUFBQUFBQUFBQUFBQUFBAQEBAQEBAQEBAMDAwMDAwMDAwMCAgICAgICAgIBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEe7//v///////v/+JwACAAAAAAEAAdb//f/////+//4nAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL////////////////////////////////////////////////0QAAAAAAAAAAAAAAAAAAAAAAAAACr////////////////fwAAAABv/v//////rhoarv///////m0AAAAAgv///////////////6oAAAAAAAAA/////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAQECAgICAgICAgMDAwMDAwMDAwQEBAQEBAQEBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUEBAQEBAQEBAMDAwMDAwMDAwICAgICAgICAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAR7v/+///////+/v4pAgQAAQEAAwMN7P/+//////7//icAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL/////////////////////////////////////////////9EAAAAAAAAAAAAAAAAAAAAAAAAAABfH//////////////9sHAAAAVv3//////////////////////VQAAAAI3v//////////////7wMAAAAAAAD/////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQEBAgICAgICAgMDAwMDAwMEBAQEBAQEBQUFBQUFBQUGBgYGBgYGBgYGBgYGBgYGBgYGBgUFBQUFBQUFBAQEBAQEBAMDAwMDAwMCAgICAgICAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABABHu//7////////8/5oAAAAAAAAAAH3//P///////v/+JwACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL///////////////////////////////////////////RAAAAAAAAAAAAAAAAAAAAAAAAAAAA7////////////////bQAAABvx////////////////////////7xkAAABw////////////////NQAAAAAAAP////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAgICAgICAgMDAwMDAwQEBAQEBAQFBQUFBQUGBgYGBgYGBwcHBwcHBwcHBwcHBwcHBwYGBgYGBgYFBQUFBQUEBAQEBAQEAwMDAwMDAgICAgICAgEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEe7//v/////////9/5AbAwEBAhV8/P3+///////+//4nAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL////////////////////////////////////////0QAAAAAAAAAAAAAAAAAAAAAAAAAAAAHL///////////////INAAAApf//////////////////////////oQAAAA7z//////////////9xAAAAAAAA/////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAQICAgICAgMDAwMDAwQEBAQEBAUFBQUFBQYGBgYGBwcHBwcHBwcICAgICAgICAgIBwcHBwcHBwcGBgYGBgUFBQUFBQQEBAQEBAMDAwMDAwICAgICAgEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAR7v/+///////////+//LX2NjX7f////////////7//icAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL/////////////////////////////////////9EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAov//////////////rgAAABz6///////////////////////////6GgAAALD//////////////5kAAAAAAAD/////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQECAgICAgIDAwMDAwQEBAQEBQUFBQUGBgYGBgYHBwcHBwgICAgICAgICQkJCQkJCAgICAgICAgHBwcHBwYGBgYGBgUFBQUFBAQEBAQDAwMDAwICAgICAgEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABABHu//7////////////8/////////P///////////v/+KAACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL///////////////////////////////////RAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADE//////////////9sAAAAdP////////////////////////////9xAAAAb///////////////wAAAAAAAAP////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAgICAgICAwMDAwQEBAQEBQUFBQUGBgYGBwcHBwcICAgICAkJCQkJCQkJCQkJCQkJCQkJCQkJCAgICAgHBwcHBwYGBgYFBQUFBQQEBAQEAwMDAwICAgICAgEBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEe7//v/////////////+/f39/f7////////////+/+4SAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL////////////////////////////////0QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOL//////////////zYAAAC2/////////////////////////////7MAAAA6///////////////eAAAAAAAA/////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQICAgICAwMDAwMEBAQEBQUFBQYGBgYGBwcHBwgICAgJCQkJCQoKCgoKCgoKCgoKCgoKCgoKCgkJCQkJCAgICAcHBwcGBgYGBgUFBQUEBAQEAwMDAwMCAgICAgEBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAR7v/+//////////////////////////////////z+xwACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL/////////////////////////////9EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8///////////////HAAAAOH/////////////////////////////3QAAAB///////////////+sAAAAAAAD/////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAgICAgMDAwMDBAQEBQUFBQYGBgYHBwcHCAgICAkJCQkKCgoKCwsLCwsLCwsLCwsLCwsLCwsLCgoKCgkJCQkICAgIBwcHBwYGBgYFBQUFBAQEAwMDAwMCAgICAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABABHu//7/////////////////////////////////+/9vAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvP///////////////////////////VAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD+//////////////8GAAAA+P/////////////////////////////1AAAACP//////////////+AAAAAAAAP////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQICAgICAwMDBAQEBAUFBQUGBgYHBwcHCAgICQkJCQoKCgoLCwsLDAwMDAwMDAwMDAwMDAwMDAsLCwsKCgoKCQkJCQgICAcHBwcGBgYFBQUFBAQEBAMDAwICAgICAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEe7//v////////////////////////////////3+5AwBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAX3v//////////////////////////4xoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPz//////////////wsAAAD1//////////////////////////////EAAAAO///////////////6AAAAAAAA/////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQECAgICAgMDAwQEBAQFBQUGBgYHBwcHCAgICQkJCgoKCwsLCwwMDAwNDQ0NDQ0NDQ0NDQ0NDQ0NDAwMDAsLCwsKCgoJCQkICAgHBwcHBgYGBQUFBAQEBAMDAwICAgICAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAR7v/+///////////////////////////////9/P9LAAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAF9T/////////////////////////////2RoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8///////////////GwAAAOT/////////////////////////////4QAAAB3///////////////AAAAAAAAD/////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAgICAgIDAwMEBAQEBQUFBgYGBwcHCAgICQkJCgoKCwsLDAwMDQ0NDQ4ODg4ODg4ODg4ODg4ODg4NDQ0NDAwMCwsLCgoKCQkJCAgIBwcHBgYGBQUFBAQEBAMDAwICAgICAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABABHu//7////////////+/v7+/v7+/v7+/v78+///cQADAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABfU////////////////////////////////2RoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADV//////////////83AAAAtP////////////////////////////+yAAAAOf//////////////3wAAAAAAAP////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQECAgICAwMDBAQEBAUFBgYGBwcHCAgICQkJCgoLCwsMDAwNDQ0ODg4ODw8PDw8PDw8PDw8PDw8PDw4ODg4NDQ0MDAwLCwsKCgkJCQgICAcHBwYGBgUFBAQEBAMDAwICAgIBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEe7//v//////////////////////////////308AAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAX1P//////////////////////////////////2RoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAALX//////////////3AAAAB1/////////////////////////////3UAAABx///////////////CAAAAAAAA/////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAgICAgMDAwMEBAQFBQYGBgcHBwgICQkJCgoLCwsMDAwNDQ4ODg8PDxAQEBAQEBAREREREBAQEBAQEA8PDw4ODg0NDAwMCwsLCgoJCQkICAcHBwYGBgUFBAQEAwMDAwICAgIBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAR7v/+///////////+/v7+/v7+/v7+/v7swm8NAAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAF9T/////////////////////////////////////2RoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAlf//////////////qwAAABv7///////////////////////////6GgAAAKv//////////////54AAAAAAAD/////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQICAgIDAwMDBAQEBQUGBgYHBwgICAkJCgoLCwsMDA0NDQ4ODw8PEBAQERERERESEhISEhISEhEREREREBAQDw8PDg4NDQ0MDAsLCwoKCQkICAgHBwYGBgUFBAQEAwMDAwICAgIBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABABHu//7///////7//kgnKScnJycnJycnJxMAAAADAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABfU////////////////////////////////////////2RoAAAAAAAAAAAAAAAAAAAAAAAAAAABw///////////////1DwAAAKX//////////////////////////6MAAAAQ9f//////////////bgAAAAAAAP////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAgICAgMDAwQEBAUFBgYGBwcICAkJCQoKCwsMDA0NDQ4ODw8QEBARERESEhISExMTExMTExMTExISEhIREREQEBAPDw4ODQ0NDAwLCwoKCQkJCAgHBwYGBgUFBAQEAwMDAgICAgEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEe7//v///////v/+HwAAAAAAAAAAAAAAAAEEAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAX1P//////////////////////////////////////////2RoAAAAAAAAAAAAAAAAAAAAAAAAAAC7///////////////9sAAAAG/L////////////////////////xGgAAAG3///////////////83AAAAAAAA/////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQICAgIDAwMEBAQFBQYGBgcHCAgJCQoKCwsMDAwNDQ4ODw8QEBEREhISExMTExQUFBQUFBQUFBQUFBMTExMSEhIRERAQDw8ODg0NDAwMCwsKCgkJCAgHBwYGBgUFBAQEAwMDAgICAgEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAR7v/+///////+//4pAgQCAgICAgICAgIBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAF9T/////////////////////////////////////////////2RoAAAAAAAAAAAAAAAAAAAAAAAAAAeb//////////////9wIAAAAVv7//////////////////////VQAAAAI3f//////////////7wQAAAAAAAD/////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAgICAwMDAwQEBQUFBgYHBwgICQkKCgsLDAwNDQ4ODw8QEBEREhITExMUFBQVFRUVFRUVFRUVFRUVFRQUFBMTExISEREQEA8PDg4NDQwMCwsKCgkJCAgHBwYGBQUFBAQDAwMDAgICAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABABHu//7///////7//icAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABfU////////////////////////////////////////////////2RoAAAAAAAAAAAAAAAAAAAAAAAAAof///////////////38AAAAAcf7///////////////////5uAAAAAID///////////////+lAAAAAAAAAP////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQICAgIDAwMEBAUFBQYGBwcICAkJCgoLDAwNDQ4ODw8QEBEREhITExQUFRUVFhYWFhcXFxcXFxcXFhYWFhUVFRQUExMSEhEREBAPDw4ODQ0MDAsKCgkJCAgHBwYGBQUFBAQDAwMCAgICAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEe7//v///////v/+JwACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAX1P//////////////////////////////////////////////////2RoAAAAAAAAAAAAAAAAAAAAAAABT////////////////9y8AAAAAV/L////////////////xVgAAAAAx9////////////////0MAAAAAAAAA/////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgICAwMDBAQEBQUGBgcHCAgJCQoLCwwMDQ0ODw8QEBEREhITFBQVFRYWFhcXFxgYGBgYGBgYGBgYGBcXFxYWFhUVFBQTEhIRERAQDw8ODQ0MDAsLCgkJCAgHBwYGBQUEBAQDAwMCAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAR7v/+///////+//4nAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAF9T/////////////////////////9vX/////////////////////////2RoAAAAAAAAAAAAAAAAAAAAAAATh////////////////4hkAAAAAG6X7///////////6oxoAAAAAGuP////////////////dAQAAAAAAAAD/////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQICAgMDAwQEBAUFBgYHBwgICQkKCwsMDA0ODg8PEBEREhITFBQVFRYWFxcYGBgZGRkZGRkZGRkZGRkZGRgYGBcXFhYVFRQUExISEREQDw8ODg0MDAsLCgkJCAgHBwYGBQUEBAQDAwMCAgIBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABABHu//7///////7//icAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABfU//////////////////////////RAOvL/////////////////////////2RoAAAAAAAAAAAAAAAAAAAAAAHT/////////////////0BoAAAAAABt2teL29uK0dRsAAAAAABvS/////////////////3sAAAAAAAAAAP////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgICAwMDBAQFBQYGBwcICAkJCgsLDAwNDg4PEBAREhITExQVFRYWFxgYGRkZGhoaGhsbGxsbGxsbGhoaGhkZGRgYFxYWFRUUExMSEhEQEA8ODg0MDAsLCgkJCAgHBwYGBQUEBAMDAwICAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEe7//v///////v/+JwACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAX1P/////////////////////////0QAAAOvL/////////////////////////2RoAAAAAAAAAAAAAAAAAAAAAEPP/////////////////4i4AAAAAAAAAAAAAAAAAAAAAAAAv4//////////////////uEwAAAAAAAAAA/////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDAwQEBAUFBgYHBwgJCQoLCwwNDQ4PDxARERITExQVFRYXFxgYGRkaGhsbGxwcHBwcHBwcHBwcHBsbGxoaGRkYGBcXFhUVFBMTEhEREA8PDg0NDAsLCgkJCAcHBgYFBQQEBAMDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAR7v/+///////+//4nAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAF9T/////////////////////////9EAAAAAAOvL/////////////////////////2RoAAAAAAAAAAAAAAAAAAAAAhf//////////////////938HAAAAAAAAAAAAAAAAAAAIgPj//////////////////3AAAAAAAAAAAAD/////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgICAwMDBAQFBQYGBwcICQkKCgsMDQ0ODw8QERESExQUFRYWFxgYGRoaGxscHB0dHR0dHh4eHh4eHR0dHR0cHBsbGhoZGBgXFhYVFBQTEhEREA8PDg0NDAsKCgkJCAcHBgYFBQQEAwMDAgICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABABHu//7///////7//icAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABfU//////////////////////////RAAAAAAAAAOvL/////////////////////////2RoAAAAAAAAAAAAAAAAAAAAM5f///////////////////9xtDgAAAAAAAAAAAAAPb93////////////////////ZBgAAAAAAAAAAAP////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDAwQEBQUGBgcHCAgJCgoLDAwNDg8PEBESEhMUFRUWFxgYGRoaGxwcHR0eHh4fHx8fHx8fHx8fHx8eHh4dHRwcGxoaGRgYFxYVFRQTEhIREA8PDg0MDAsKCgkICAcHBgYFBQQEAwMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEe7//v///////v/+JwACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAX1P/////////////////////////0QAAAAAAAAAAAOvL/////////////////////////2RoAAAAAAAAAAAAAAAAAAABO///////////////////////zrm85HgoKHjlwr/P//////////////////////kkAAAAAAAAAAAAA/////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgICAwMEBAQFBQYGBwgICQoKCwwMDQ4PDxAREhMTFBUWFxcYGRoaGxwcHR4eHx8fICAgISEhISEhISEgICAfHx8eHh0cHBsaGhkYFxcWFRQTExIREA8PDg0MDAsKCgkICAcGBgUFBAQEAwMCAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAR7v/+///////+//4nAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAF9T/////////////////////////9EAAAAAAAAAAAAAAOvL/////////////////////////2RoAAAAAAAAAAAAAAAAAAACc//////////////////////////////////////////////////////////+IAAAAAAAAAAAAAAD/////////////////////////////////////////////////////////////////////////////////////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDAwQEBQUGBgcHCAkJCgsMDA0ODw8QERITFBQVFhcYGRkaGxwcHR4eHyAgISEhIiIiIiIiIiIiIiIiISEhICAfHh4dHBwbGhkZGBcWFRQUExIREA8PDg0MDAsKCQkIBwcGBgUFBAQDAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABABHu//7///////7//icAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABfU//////////////////////////RAAAAAAAAAAAAAAAAAOvL/////////////////////////2RoAAAAAAAAAAAAAAAAAAAjK////////////////////////////////////////////////////////vgQAAAAAAAAAAAAAAP////////////////////////////////////////////////////////////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgICAwMEBAUFBgYHBwgICQoLCwwNDg8PEBESExQVFRYXGBkaGxscHR4fHyAhISIiIyMjJCUlJSUlJSUlJCMjIyIiISEgHx8eHRwbGxoZGBcWFRUUExIREA8PDg0MCwsKCQgIBwcGBgUFBAQDAwICAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEu7//v///////v/+KAACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAX1P/////////////////////////0PwAAAAAAAAAAAAAAAAAAOvL/////////////////////////2RoAAAAAAAAAAAAAAAAAAB3i/////////////////////////////////////////////////////+EVAAAAAAAAAAAAAAAA/////////////////////////////////////////////////////////////////////////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDAwQEBQUGBgcICAkKCgsMDQ4ODxAREhMUFRYWFxgZGhscHR4eHyAhISIjIyUlJygoKSorLCwrKikoKCclJSMjIiEhIB8eHh0cGxoZGBcWFhUUExIREA8ODg0MCwoKCQgIBwYGBQUEBAMDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAN6/7+///////+/vwiAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGNf/////////////////////////8jsAAAAAAAAAAAAAAAAAAAAAO/L/////////////////////////1xgAAAAAAAAAAAAAAAAAACnq///////////////////////////////////////////////////mJgAAAAAAAAAAAAAAAADd///////////////////////////////////////////////////////////////////////////////////dAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgICAwMEBAUFBgYHBwgJCQoLDA0NDg8QERITFBUWFxgZGRobHB0eHyAhISIjJCUnKCosLjAyNDU1NTU0MjAuLCooJyUkIyIhISAfHh0cGxoZGRgXFhUUExIREA8ODQ0MCwoJCQgHBwYGBQUEBAMDAgICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgC4//n+/v7+//r/1QQBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAjM//////////////////////////I7AAAAAAAAAAAAAAAAAAAAAAAAO/L/////////////////////////ywcAAAAAAAAAAAAAAAAAACni////////////////////////////////////////////////4CgAAAAAAAAAAAAAAAAAAKr//////////////////////////////////////////////////////////////////////////////////6oAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQEBQUGBwcICQkKCwsMDQ4PEBESExQVFhcYGRobHB0eHyAgISIjJCYnKSouMDU4O0BCREVFREJAOzg1MC4qKScmJCMiISAgHx4dHBsaGRgXFhUUExIREA8ODQwLCwoJCQgHBwYFBQQEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACATL0//////////9JAAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAcf/////////////////////////yOwAAAAAAAAAAAAAAAAAAAAAAAAAAO/L/////////////////////////cAAAAAAAAAAAAAAAAAAAAB3M/////////////////////////////////////////////8waAAAAAAAAAAAAAAAAAAAAQP7////////////////////////////////////////////////////////////////////////////////+QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgICAwMEBAUFBgYHCAgJCgoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmKCotMDY7QUZLUFRXWFhXVFBLRkE7NjAtKigmJSQjIiEgHx4dHBsaGRgXFhUUExIREA8ODQwLCgoJCAgHBgYFBQQEAwMCAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACADjE9v7+/vnPSwACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADO////////////////////////8jsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAO/L////////////////////////LAAAAAAAAAAAAAAAAAAAAAAmb//////////////////////////////////////////+XBwAAAAAAAAAAAAAAAAAAAAAAkP///////////////////////////////////////////////////////////////////////////////5AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQEBQYGBwcICQkKCwwNDg4PEBESExQWFxgZGhscHR4fICEiIyQlJykrLzM5QEhQWF9lam1ubm1qZV9YUEhAOTMvKyknJSQjIiEgHx4dHBsaGRgXFhQTEhEQDw4ODQwLCgkJCAcHBgYFBAQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAAAfKScoIgAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPb///////////////////////I7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAO/L///////////////////////QAAAAAAAAAAAAAAAAAAAAAAABN5P/////////////////////////////////////iSQAAAAAAAAAAAAAAAAAAAAAAAAABa/X///////////////////////////////////////////////////////////////////////////VrAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAgICAwMEBAUFBgYHCAgJCgsMDA0ODxAREhMUFRcYGRobHB0eICEiIyQlJicpLC80PEROWWNufI2ep7a2p56NfG5jWU5EPDQvLCknJiUkIyIhIB4dHBsaGRgXFRQTEhEQDw4NDAwLCgkICAcGBgUFBAQDAwICAgEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAQAAAAAAAAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8P/////////////////////yOwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAO/L/////////////////////7gAAAAAAAAAAAAAAAAAAAAAAAAALhPT////////////////////////////////zfwsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEkl8iIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiIiHxJEgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBQYGBwgICQoKCwwNDg8QERITFBUWFxkaGxwdHyAhIiMkJSYnKSwvNT1GUV5shLTb7vf5+/v59+7btIRsXlFGPTUvLCknJiUkIyIhIB8dHBsaGRcWFRQTEhEQDw4NDAsKCgkICAcGBgUFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgICAgIBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAC8////////////////////9D8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOvL///////////////////+5AAAAAAAAAAAAAAAAAAAAAAAAAAAAFIPp///////////////////////////qgBQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUFBgcHCAkJCgsMDQ4PEBESExQVFhcYGhscHR8gISIjJSYnKCkrLjQ8RlFhcp/f+v7///////////76359yYVFGPDQuKykoJyYlIyIhIB8dHBsaGBcWFRQTEhEQDw4NDAsKCQkIBwcGBQUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFL///////////////////I7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAO/L//////////////////1AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAZSnuX//////////////////++pUAYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBQYGBwgICQoLDAwNDg8QERIUFRYXGBkbHB0fICEiJCUmJygpLC4zOkJQX3Kn6f7////////////////+6adyX1BCOjMuLCkoJyYlJCIhIB8dHBsZGBcWFRQSERAPDg0MDAsKCQgIBwYGBQUEBAMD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AAAAAAAAAAAAAAAAAAGO//////////lmAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUFBgcICAkKCwwNDg8QERITFBUXGBkbHB4fISIkJicpKywuMDE0NjxFUmJ2jez//////////////////////////////////+yNdmJSRTw2NDEwLiwrKScmJCIhHx4cGxkYFxUUExIREA8ODQwLCgkICAcGBQUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOVJC+5v///////+a+j1QOAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEmv///////////////////////5wCAAAAAAAAAAAAAAAAAAAAACLJ////wTMAAAAAAAAAAAAAAAAAAAAAAAAAX/3/////////dwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQYGBwgJCgoLDA0ODxAREhQVFhcZGhwdHyAiIyUnKCosLS8xMjY5QEtaa4Gz/////////////////////////////////////7OBa1pLQDk2MjEvLSwqKCclIyIgHx0cGhkXFhUUEhEQDw4NDAsKCgkIBwYGBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAUf9P8////////////////+9N+EwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAG7//////////////////////////2wAAAAAAAAAAAAAAAAAAAAfyf//////6WEAAAAAAAAAAAAAAAAAAAAAAC7t/////////7kDAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUFBgcICAkKCwwNDg8QERITFBUXGBkbHB4fISIkJicpKy0uMDI0NzxFUWJ1i+b/////////////////////////////////////5ot1YlFFPDc0MjAuLSspJyYkIiEfHhwbGRgXFRQTEhEQDw4NDAsKCQgIBwYFBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJaeP////////////////////////iZwkAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAlBZV8xAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAk5f//////////////////////////4yQAAAAAAAAAAAAAAAAAAKH//////////5YTAAAAAAAAAAAAAAAAAAAAp///////////UwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQYGBwgJCgoLDA0ODxARExQVFhcZGhwdHiAiIyUnKCosLi8xMzU6QEtYa4Cr////////////////5c/Hx8/l////////////////q4BrWEtAOjUzMS8uLCooJyUjIiAeHRwaGRcWFRQTERAPDg0MCwoKCQgHBgYFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKrX/////////2MHy///ywdj/////////sykAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQ4yspnwuAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAaPQcAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIL/////////////////////////////ggAAAAAAAAAAAAAAAAAAuv///////////8YvAAAAAAAAAAAAAAAAACDi//////////sxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUFBgcHCAkKCwwNDg8QERITFBYXGBkbHB4fISIkJicpKy0uMDI1NzxEUWF1it3//////////////9apoJuboKnW///////////////dinVhUUQ8NzUyMC4tKyknJiQiIR8eHBsZGBcWFBMSERAPDg0MCwoJCAcHBgUFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEnh///////ihj4dKNn//9koHT6F4f//////30cAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADIz8/////+VlAAAAAAAAAAAAAAAAAAAAAAAAAAAABpbNcgAAAAAAAAAAAAAAAAQICgsJBQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAN5f/////////////////////////////kCwAAAAAAAAAAAAAAAABH+v///////////9AJAAAAAAAAAAAAAAAAav3//////////DUAAAAAAAAAAAAALRMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQYGBwgJCgoLDA0ODxARExQVFhcZGhsdHiAiIyUnKCosLi8xMzU5QUpYaX6i/v/////////////mppiNh4eNmKbm//////////////6ifmlYSkE5NTMxLy4sKignJSMiIB4dGxoZFxYVFBMREA8ODQwLCgoJCAcGBgUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABR7//////kdw4AAAAa2f//2RoAAAAOd+D/////7k8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACN//////////5YAAAAAAAAAAAAAAAAAAAAAAAAAABf////ggAAAAAAAAYvUYWqxdbf4NfIqnxLLgEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEb9//////////////////////////////xCAAAAAAAAAAAAAAAAAACB////////////6AoAAAAAAAAAAAAAAACU////////////bAAAAAAAAAAAAHv6oAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUFBgcHCAkKCwwNDg8QERITFBYXGBkbHB4fISIkJicpKy0uMDI1NzxFUGBzitb//////////////7+Xh3x3d3yHl7///////////////9aKc2BQRTw3NTIwLi0rKScmJCIhHx4cGxkYFxYUExIREA8ODQwLCgkIBwcGBQUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARu7/////oisAAAAAAB/a///aHwAAAAAAI6H/////7UMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPf///////////9sSAAAAAAAAAAAAAAAAAAAAAAAAAE7/////gAAAAAAhyv//////////////////ungyAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAfP///////////////////////////////3oAAAAAAAAAAAAAAAAAAA67//////////1fAAAAAAAAAAAAAAAAAJ/////////////cFwAAAAAAAAB5///PAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQYGBwgJCgoLDA0ODxASExQVFhcZGhsdHiAhIyUmKCosLS8xMzY5QEpXaX2c+//////////////znIp6bmhobnqKnPP/////////////+5x9aVdKQDk2MzEvLSwqKCYlIyEgHh0bGhkXFhUUExIQDw4NDAsKCgkIBwYGBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACvg/////XsBAAAAAAAAGdf//9cZAAAAAAAAAnz9////3igAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAuy////64Wg/////30AAAAAAAAAAAAAAAAAAAAAAAAAAH//////fQAAABCQ//////////////////////GzQQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACd////////////////////////////////nAAAAAAAAAAAAAAAAAAAACbn/////////ogAAAAAAAAAAAAAAAAErv////////////+0HgAAAAAMiv7//9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUFBgcHCAkKCwwNDg8QERITFBYXGBkbHB4fISIkJicpKywuMDI0NzxET19yiM7//////////////86Rf29kXV1kb3+Rzv//////////////zohyX09EPDc0MjAuLCspJyYkIiEfHhwbGRgXFhQTEhEQDw4NDAsKCQgHBwYFBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFtv////tkAAAAAAAAAAABivr6iQEAAAAAAAAAAGT8////sgQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAII0l4uP////xfAASf////8nAcAAAAAAAAAAAAAAAAAAAAAAAAAID/////ggAAAAB7///////////////////////9sTgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKr///////////////////////////////+pAAAAAAAAAAAAAAAAAAAAAFX6/////////48EAAAAAAAAAAAAAAOo///////////////fekE8ac3/////0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQYGBwgJCgoLDA0ODxESExQVFhgZGhsdHiAhIyUmKCorLS8xMzU5QElWaHuW+P/////////////9pId1ZlxXV1xmdYek/f/////////////4lntoVklAOTUzMS8tKyooJiUjISAeHRsaGRgWFRQTEhEPDg0MCwoKCQgHBgYFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGj/////eQAAAAAAAAAAAAAJUlEJAAAAAAAAAAAAAHz/////ZAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoWbHu/f//////9yYAAGb//////+GBOAEAAAAAAAAAAAAAAAAAAAAAAIv/////gAAAAAB3////6tPT6v///////////////4YMAAAAAAAAAAAAAAAAAAAAAAAAAAAAo////////////////////////////////6IAAAAAAAAAAAAAAAAAAAAAApD///P3/////44EAAAAAAAAAAAAAID///////////////////////////+iAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMDBAUFBgcHCAkKCwwNDg8QERITFRYXGBkbHB4fISIkJScpKiwuMDIzNzxETl5xhsb//////////////+GSf25gV1JSV2Buf5Lh///////////////GhnFeTkQ8NzMyMC4sKiknJSQiIR8eHBsZGBcWFRMSERAPDg0MCwoJCAcHBgUFBAMDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAT5P///6ICAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAqT////jEgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAtfuL////////////+iRcxv//////////0mkwIAAAAAAAAAAAAAAAAAAA0xP//////fQAAAAB3kT8hEhIhO4Ll/////////////9U9AAAAAAAAAAAAAAAAAAAAAAAAAACJ////////////////////////////////hwAAAAAAAAAAAAAAAAAAAAAADZLKUErw/////40AAAAAAAAAAAAAT/v//////////////////////////3AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQYGBwgJCgoLDA0OEBESExQVFhgZGhsdHiAhIyQmKCkrLS8xMjU4P0hVZnqS8///////////////uIp4aF1VUFBVXWh4irj///////////////OSemZVSD84NTIxLy0rKSgmJCMhIB4dGxoZGBYVFBMSERAODQwLCgoJCAcGBgUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH3////kJgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJ+T///98AAAAAAAAAAAAAAAAAAAAAAAAAAADctn/////////////////w9X//////////////aIoAAAAAAAAAAAAAAAAYvT/////////ggAAAAAAAAAAAAAAABSP//////////////RbAAAAAAAAAAAAAAAAAAAAAAAAAFn///////////////////////////////9XAAAAAAAAAAAAAAAAAAAAAAAAAAQAAErw/////48EAAAAAAAAAABl+f/////////////////////////yKwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMDBAUFBgcHCAkKCwwNDg8QERITFRYXGBobHB4fICIkJScpKiwuMDEzNztCTVxuhL3///////////////OXg3FjWlNPT1NaY3GDl/P//////////////72EblxNQjs3MzEwLiwqKSclJCIgHx4cGxoYFxYVExIREA8ODQwLCgkIBwcGBQUEAwMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAS1P///3cAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAd////9IRAAAAAAAAAAAAAAAAAAAAAAAAI7H//////////////////////////////////////90hAAAAAAAAAAAAAHf/////////////gAAAAAAAAAAAAAAAAABU9f////////////9+AAAAAAAAAAAAAAAAAAAAAAAAG/L/////////////////////////////8RoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAErs/////44EAAAAAAAAVe3//////////////////////////54EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQUGBwgJCQoLDA0OEBESExQVFhgZGhwdHiAhIyQmKCkrLS8wMjU4PUdUZXiP7f//////////////zY98bF9WUU9PUVZfbHyPzf//////////////7Y94ZVRHPTg1MjAvLSspKCYkIyEgHh0cGhkYFhUUExIREA4NDAsKCQkIBwYFBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFP8///hDQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAO4///+1AAAAAAAAAAAAAAAAAAAAAAAEjY/////////////////////////////////////////5oAAAAAAAAAAACF////////////////fQAAAAAXipNeFwAAAABX//////////////+BAAAAAAAAAAAAAAAAAAAAAAAAp/////////////////////////////+lAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAErw/////40AAAAAAVfz///////////////////////////pMQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQICAwMDBAUFBgcHCAkKCwwNDg8QERIUFRYXGBobHB4fICIjJScoKiwtLzEzNzpBTVttg7P///////////////2kh3VnXFRQT09QVFxndYek/f//////////////s4NtW01BOjczMS8tLCooJyUjIiAfHhwbGhgXFhUUEhEQDw4NDAsKCQgHBwYFBQQDAwMCAgEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAkP///4cAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACI////jgAAAAAAAAAAAAAAAAAAAABP6///////////////////////////////////////////3QAAAAAAAAAAeP//////////////////ggAAAAaI///regAAAACU//////////////93AAAAAAAAAAAAAAAAAAAAAAA+/v///////////////////////////DwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAErw/////48EAABJ+////////////////////////////14AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQUGBwgJCQoLDA0OEBESExQVFxgZGhwdHiAhIyQmJykrLC4wMjU3PUZTY3eN5v//////////////4ZR/b2JYUk9OTk9SWGJvf5Th///////////////mjXdjU0Y9NzUyMC4sKyknJiQjISAeHRwaGRgXFRQTEhEQDg0MCwoJCQgHBgUFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA6////+PgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/+//+9DQAAAAAAAAAAAAAAAAAASPL////////////////////////////////////////////tAAAAAAAAAGb///////////////z/////gAAAAAB6////qQQAABHo//////////////9mAAAAAAAAAAAAAAAAAAAAAACZ//////////////////////////+XAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAErs/////44EADLV//////////////////////////d3AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBgcHCAkKCwwNDg8QERIUFRYXGBobHB4fICIjJScoKistLzEyNTpBS1lrgav///////////////+5i3lqXlZRT05OT1FWXmp5i7n///////////////+rgWtZS0E6NTIxLy0rKignJSMiIB8eHBsaGBcWFRQSERAPDg0MCwoJCAcHBgUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH+b//9oWAAAAAAAAAAAAAAAAAAAHBwAAAAAAAAAAAAAAAAAAF9z//+UeAAAAAAAAAAAAAAAAAD71/////////////////////////////////////////////8gAAAAAAAA9////////////////gHb/////fQAAAAB6////dgAAAIT///////////////04AAAAAAAAAAAAAAAAAAAAABrP////////////////////////zRkAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAErw/////40AACPQ///////////////////////eTAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQUGBwgJCQoLDA0OEBESExQVFxgZGhwdHiAhIyQmJykrLC4wMTQ3PERRYXWL3f//////////////85iEcmRaVFFQT09QUVRaZHKEmPP//////////////92LdWFRRDw3NDEwLiwrKScmJCMhIB4dHBoZGBcVFBMSERAODQwLCgkJCAcGBQUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEhtK/v//wCYbHBkAAAAAAAAAAAA1o+LiozUAAAAAAAAAAAAZHBsnwf///UkbEQAAAAAAAAAAAAAZ2P//////////////////////////////////////////////ZAAAAAAAENX///////////////8vAIH/////ggAAAAB7///vFgAAPP///////////////9EOAAAAAAAAAAAAAAAAAAAAACzW/////////////////////9YqAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAErw/////48EACbR//////////r////////XliAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBgYHCAkKCwwNDg8QERIUFRYXGRobHB4fICIjJSYoKistLzAyNTlASlhpf6L+///////////////Nj31tYFdSUE9PT09QUldgbX2Pzf///////////////qJ/aVhKQDk1MjAvLSsqKCYlIyIgHx4cGxoZFxYVFBIREA8ODQwLCgkIBwYGBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFHE1d/////w1tTW0YgLAAAAAAAAM93/////3TMAAAAAAAAMidHW1Nbw////39XDUAAAAAAAAAAAAJf////////////////k4f7//////////////////////////5QFAAAAAACQ////////////////7B8AAJ3/////gAAAAAB2//9cAAAg7v///////////////5AAAAAAAAAAAAAAAAAAAAAAACTC///////////////////BIwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAErs/////44EACe/t5i5//x4UnmdpJWGXhQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQUGBwgICQoLDA0OEBESExQVFxgZGhwdHiAhIyQmJykqLC4vMTQ2PERQX3OJ1v///////////////aSHdmdcVVFQT09PT1BRVVxndoek/f//////////////1olzX1BEPDY0MS8uLCopJyYkIyEgHh0cGhkYFxUUExIREA4NDAsKCQgIBwYFBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA5////////////////1MAAAAAAACT////////kwAAAAAAAFP////////////////lAAAAAAAAAABM/P///////////+2WXDQwU4PU/////////////////////9JnAAAAAAAAAOz////////////////TEQAAc///////fQAAAAB+/5QAABTW////////////////6gAAAAAAAAAAAAAAAAAAAAAAABB77//////////////uehAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAErw/////40AAA8IAAtYZQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBgYHCAkKCwwNDg8QERIUFRYXGRobHB4fISIjJSYoKSstLjAyNDg/SFdofJz7///////////////hlIBvYlhTUE9PT09PT1BTWGJvgJTh///////////////7nHxoV0g/ODQyMC4tKykoJiUjIiEfHhwbGhkXFhUUEhEQDw4NDAsKCQgHBgYFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADn////////////////UwAAAAAAALr///////+6AAAAAAAAU////////////////+UAAAAAAAAAEcL///////////+yQwAAAAAAACmY//////////////////iLKQAAAAAAAAAA7P///////////////9MSAACG////////ggAAAACHhwAAFNX////////////////pAAAAAAAAAAAAAAAAAAAAAAAAAAAbfsfl9P7+9OXHfhsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAErw/////48FAAAOAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQUGBwgICQoLDA0OEBESExQVFxgZGxwdHyAhIyQmJykqLC0vMTI2O0JOXnGHzv///////////////7eLeWpeVlJQT09PT09PUFJWXmp5i7f////////////////Oh3FeTkI7NjIxLy0sKiknJiQjISAfHRwbGRgXFRQTEhEQDg0MCwoJCAgHBgUFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFHD1d/////w1tTW0IcLAAAAAAAAfP///////3wAAAAAAAALh9HW1Nbw////39XDTwAAAAAAAABq/v/////////6iwkAACZrd0QAAACJ//////////////+wPwAAAAAAAAAAAACR////////////////7B4AAF3/////////gAAAAAAVAAAf7////////////////5AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAShIWVlIKAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAW14AAErs/////4sbj8FrAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBgYHCAkKCwwNDg8QERIUFRYXGRobHR4fISIjJSYoKSssLjAxNDg+SFVme5X4///////////////ymINyZFpUUFBPT09PT09QUFRaZHKDmPL///////////////iVe2ZVSD44NDEwLiwrKSgmJSMiIR8eHRsaGRcWFRQSERAPDg0MCwoJCAcGBgUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABEbSv7//8AmGxwZAAAAAAAAAAAcuf////+5HAAAAAAAAAAAGRwbJ8L///1JGxEAAAAAAAAAD8H/////////6FoAABeY5v//8740AACp///////////SUgYAAAAAAAAAAAAAAA7S////////////////OwAAFe3/////////gQAAAAAAAED////////////////VEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFv6+FoAAErw/////9r///97AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQUGBwgICQoLDA0OEBESExQWFxgZGxwdHyAhIyQmJykqLC0vMDI2OkJNXG+Fxf///////////////8yPfGxgV1FPTk9PT09PT05PUVdgbHyPzP///////////////8WFb1xNQjo2MjAvLSwqKScmJCMhIB8dHBsZGBcWFBMSERAODQwLCgkICAcGBQUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAf5v//2hYAAAAAAAAAAAAAAAAWcK+vcBYAAAAAAAAAAAAAAAAX3f//5R4AAAAAAAAAAABF/v////////+YAAA4y////////90mADXq///////qgRQAAAAAAAAAAAAAAAAAADr9//////////////+CAAAAdv//////////ggAAAAAAmf///////////////z4AAAAAAAAAAAAAAAAAAAAAAAAAAAABCRAREREREREQCQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABc9P//+VsAAErw//////////98AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBgYHCAkKCwwNDg8QERIUFRYXGRobHR4fISIjJSYoKSssLi8xNDY9RlNleJHz///////////////9ood1ZlxUUE9OTk5OTk5OTk9QVFxmdYei/f//////////////85F4ZVNGPTY0MS8uLCspKCYlIyIhHx4dGxoZFxYVFBIREA8ODQwLCgkIBwYGBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA6+///+PgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAED///+8DQAAAAAAAAAAAIX//////////8c7X/D//////////6wAALn////1ri0AAAAAAAAAAAAAAAAAAAAAAGX//////////////+YRAAACpP//////////gAAAAABz//////////////9mAAAAAAAAAAAAAAAAAAAAAAAAABVPfZ+1wcLCwsLCwsG1n31PFQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAWvH/////9FwAAEji//////////57AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwMEBQUGBwcICQoLDA0OEBESExQWFxgZGxwdHyAhIyQmJykqLC0vMDI1OUBMWm2DvP///////////////+CTf29hV1JPTk5OTk5OTk5OTk9SV2Fvf5Pg////////////////vINtWkxAOTUyMC8tLCopJyYkIyEgHx0cGxkYFxYUExIREA4NDAsKCQgHBwYFBQQDAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAI////+IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAi////40AAAAAAAAAAAAR1f////////////n/////////////7zQAkP//5E0AAAAAAAAAAAAAAAAAAAAAAAAAAHj//////////////5QAAAAAeuj/////////fQAAAAB6////////////ewAAAAAAAAAAAAAAAAAAAAAAAC+Z2vn///////////////////namC4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFv1////////5yAABMT///////////98AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBgYHCAkKCwwNDg8QERIUFRYXGRobHR4fISIkJSYoKSssLi8xMzY7RVNid47t////////////////top4aV1VUE9OTk5OTk5OTk5OT1BVXWl4irb////////////////tjndiU0U7NjMxLy4sKykoJiUkIiEfHh0bGhkXFhUUEhEQDw4NDAsKCQgHBgYFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAUvz//+MOAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/m///7UAAAAAAAAAAAADf/////////////////////////////ZABt///dLwAAAAAAAAAAAAAAAAAAAAAAAAAAAH///////////////1YAAAAAF1yEdZr/////ggAAAAB7/////////4UAAAAAAAAAAAAAAAAAAAAAACOd+P//////////////////////////+JwiAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABc9P/////////ADQGH/f////////////98AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAgIDAwMEBQUGBwcICQoLDA0ODxESExQWFxgZGxwdHyAiIyQmJykqKy0uMDE1OT9LWWuBsv////////////////KXgnFiWVNPTk1NTU5OTk5NTU1OT1NZYnGCl/L///////////////+ygWtZSz85NTEwLi0rKiknJiQjIiAfHRwbGRgXFhQTEhEPDg0MCwoJCAcHBgUFBAMDAwICAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAS0v///3gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAeP///9IQAAAAAAAAAAAAZf////////////////////////////9mADv8///iOAAAAAAAAAAAAAAAAAAAAAAAAAAAAH7/////////////9VMAAAAAAAAAAIf/////gAAAAAB2//////97AAAAAAAAAAAAAAAAAAAAAABb5////////////////////////////////+ZgAwAAAAAAAAAAAAAAAAAAAAAAAAAAWvH//////////60BAqz///////////////58AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBgYHCAkKCwwNDg8QERIUFRYYGRobHR4gISIkJSYoKSssLi8xMzY7RFBhdYzl////////////////zI56a15VUE5NTU1NTU1NTU1NTU1OUFVea3qOzP///////////////+WMdWFQRDs2MzEvLiwrKSgmJSQiISAeHRsaGRgWFRQSERAPDg0MCwoJCAcGBgUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB8////5CcAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACnl////ewAAAAAAAAAAAACO////////////////////////////8j8ABa3////ZJAAAAAAAAAAAAAAAAAAAAAAAAAAAAFz0/////////////44TAAAAAAAAAHn+////fQAAAAB7///2YQAAAAAAAAAAAAAAAAAAAAADjPf///////////////////////////////////qNAwAAAAAAAAAAAAAAAAAAAAAAAFv1////////////1RkARO7///////////////99AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgIDAwMEBQUGBwcICQoLDA0ODxESExQWFxgaGxweHyAiIyQmJykqKy0uMDE0OD9JV2l/qv////////////////2ihnNkWlJOTUxMTU1NTU1NTU1MTE1OUlpkc4ai/f///////////////6p/aVdJPzg0MTAuLSsqKScmJCMiIB8eHBsaGBcWFBMSEQ8ODQwLCgkIBwcGBQUEAwMDAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABPk////owIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACpv///+ISAAAAAAAAAAAAALH///////////////////////////+5BgAAIcf////EFAAAAAAAAAAAAAAAAAAAAAAAAAAAAD7W/////////////+SDPCISEiE0f/r/////ggAAAACF1D8AAAAAAAAAAAAAAAAAAAAAB5v///////////////////////////////////////+cCAAAAAAAAAAAAAAAAAAAAABc9P//////////////eQAATvD///////////////99AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBQYHCAkKCwwNDg8QERIUFRYYGRocHR4gISIkJScoKSssLi8xMzU7Q09fcond////////////////4JJ9bV9WT01MTExMTExMTExMTExMTE1PVl9tfZLg////////////////3YlyX09DOzUzMS8uLCspKCclJCIhIB4dHBoZGBYVFBIREA8ODQwLCgkIBwYFBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGf/////ewAAAAAAAAAAAAAJUlEJAAAAAAAAAAAAAH3/////YwAAAAAAAAAAAAAAyP//////////////////////////+UcAAAAAI9b///+4EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAyB+///////////////69PT6v//////////gwAAAAAFAAAAAAAAAAAAAAAAAAAAAAKN//////////////////////////////////////////+PAQAAAAAAAAAAAAAAAAAAWvH///////////////tvAAAATOr///////////////58AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBQUGBwcICQoLDA0ODxESExQWFxgaGxweHyAiIyQmJykqLC0uMDE0Nz5IVmh9of7///////////////+1iXZmWlNOTEtLS0xMTExMTExMS0tLTE5TWmZ2ibX////////////////+oX1oVkg+NzQxMC4tLCopJyYkIyIgHx4cGxoYFxYUExIRDw4NDAsKCQgHBwYFBQQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABbT////7ZAAAAAAAAAAAAYr6+okBAAAAAAAAAABm/P///7EEAAAAAAAAAAAAAADZ//////////////////////////+IAAAAAAAAMd////+tBQAAAAAAAAAAAAAAAAAAAAAAAAAAAAA0sfv/////////////////////////////fgAAAAAAAAAAAAAAAAAAAAAAAAAAZP////////////////////////////////////////////9lAAAAAAAAAAAAAAAAAFv1///////////////+cgAAAAAAT+7///////////////99AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBQYHCAkKCwwNDg8QERIUFRYYGRocHR4gISIkJScoKSssLi8xMzU7Qk5dcYfW////////////////8ZWAbmFWUExMS0tLS0tLS0tLS0tLS0tMTFBWYW6AlfH////////////////Wh3FdTkI7NTMxLy4sKykoJyUkIiEgHh0cGhkYFhUUEhEQDw4NDAsKCQgHBgUFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKd7////+fQIAAAAAAAAZ1///1xkAAAAAAAADf/7////cJwAAAAAAAAAAAAAAANr/////////////////////////qwAAAAAAAAAARe7///+cAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOKrw////////////////////////////hgAAAAAAAAAAAAAAAAAAAAAAACvt/////////////////////////////////////////////+wpAAAAAAAAAAAAAABc9P///////////////HEAAAAAAAAATvD///////////////9+AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUGBwcICQoLDA0ODxESExQWFxgaGxweHyAiIyUmJykqLC0uMDE0Nz1HVWZ7mvv////////////////LjHloXFNOS0pKSkpKSkpLS0pKSkpKSkpLTlNcaHmMy/////////////////uae2ZVRz03NDEwLi0sKiknJiUjIiAfHhwbGhgXFhQTEhEPDg0MCwoJCAcHBgUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARe7/////pCsAAAAAAB/a///aHwAAAAAAI6T/////7UIAAAAAAAAAAAAAAAAAxf////////////////////////xwN0NCPToXAAAAWPv///+nVEFFOgEAAAAAAAAAAAAAAAAAAAAAAAAAADB2uP3/////////////////tqj/////gAAAAAAAAAAAAAAAAAAAAAAArf///////////////////////////////////////////////6sAAAAAAAAAAAAAWvH///////////////pxAAAAAAAAAAAATOr///////////////99AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBQYHCAkKCgwNDg8QERIUFRYYGRocHR4gISMkJScoKissLi8xMjU6Qkxdb4bN/////////////////KCEcWNXT0tKSkpKSkpKSkpKSkpKSkpKSkpLT1djcYSg/P///////////////82Gb11MQjo1MjEvLiwrKignJSQjISAeHRwaGRgWFRQSERAPDg0MCgoJCAcGBQUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAT+7/////5HoPAAAAGdn//9kZAAAAD3rg/////+1OAAAAAAAAAAAAAAAAAACB////////////////////////++vw9PPt7MlNAAAAbf//////8/btqjEAAAAAAAAAAAAAAAAAAAAAAAAAAAAALkp6qcbX4N/Vw6mEUC4AAIL/////fQAAAAAAAAAAAAAAAAAAAEn1////////////////////////////////////////////////9EcAAAAAAAAAAFv1///////////////+cgAAAAAAAAAAAAAAT+7///////////////9+AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUGBgcICQoLDA0ODxESExQWFxgaGxweHyEiIyUmKCkqLC0vMDE0Nz1HU2R5lPj////////////////fj3xqXVNNSklJSUlJSUlJSUlJSUlJSUlJSUpNU11qfI/f////////////////+JR5ZFNHPTc0MTAvLSwqKSgmJSMiIR8eHBsaGBcWFBMSEQ8ODQwLCgkIBwYGBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAR9///////+OKQB8p2f//2SkfQYvk///////cRQAAAAAAAAAAAAAAAAAAAB7a/////////////////////////////////9MGAAAAgv//////////vgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAkLCggEAAAAAAAAAIP/////cAAAAAAAAAAAAAAAAAAAoP//////////////////////////////////////////////////nwAAAAAAAABU9P///////////////HEAAAAAAAAAAAAAAAAATvD///////////////95AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBQYHCAkJCgsNDg8QERIUFRYYGRocHR8gISMkJicoKistLi8xMjU6QUtaboPF/////////////////7SHdGNZUEtJSEhJSUlJSUlJSUlJSUlJSUhISUtQWWN0h7T/////////////////xYNuWktBOjUyMS8uLSsqKCcmJCMhIB8dHBoZGBYVFBIREA8ODQsKCQkIBwYFBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKLP/////////28Ly///yw9v/////////sScAAAAAAAAAAAAAAAAAAAAAAC7D////////////////////////////////1AwAAAABjf/////////BAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIf////dAAAAAAAAAAAAAAAAACfq///////////////////////////////////////////////////qJwAAAAAAJOL///////////////pxAAAAAAAAAAAAAAAAAAAATOr///////////////RDAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUGBgcICQoLDA0ODxESExQWFxgaGxweHyEiIyUmKCkrLC0vMDE0NjxGU2N3j/L////////////////xlH9tXlNNSklISEhISEhISEhISEhISEhISEhJSk1TXm1/lPH////////////////yj3djU0Y8NjQxMC8tLCspKCYlIyIhHx4cGxoYFxYUExIRDw4NDAsKCQgHBgYFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACGbi////////////////////////4WQIAAAAAAAAAAAAAAAAAAAAAAAAAA1DbH58e3t7e3t7e3t7e3t7e3t7e3t7fn46AAAAAAAAUnJubm5yYh0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIP//4sAAAAAAAAAAAAAAAAAW/////////////////////////////////////////////////////9ZAAAAAACM///////////////+cgAAAAAAAAAAAAAAAAAAAAAAT+7//////////////7sCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBQYHCAgJCgsMDg8QERIUFRYYGRocHR8gISMkJicpKistLjAxMjY5QEtabIK7/////////////////8qKd2VaUEtIR0dHSEhISEhISEhISEhISEhHR0dIS1BaZXeKyv////////////////+7gmxaS0A5NjIxMC4tKyopJyYkIyEgHx0cGhkYFhUUEhEQDw4MCwoJCAgHBgUFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABN80vv////////////////60XsTAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGFuCgAAAAAAAAAAAAAAAAeZ/////////////////////////////////////////////////////5gHAAAAAMr//////////////HEAAAAAAAAAAAAAAAAAAAAAAAAATvD/////////////8w8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUGBgcICQoLDA0ODxESExQWFxgaGx0eHyEiJCUnKCkrLC4vMDI0NjxFUmF1jO3////////////////8noJvYFVNSUhHR0dHR0dHR0dHR0dHR0dHR0dHR0hJTVVgb4Ke/P///////////////+2MdWFSRTw2NDIwLy4sKykoJyUkIiEfHh0bGhgXFhQTEhEPDg0MCwoJCAcGBgUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMU4695f///////+W9jVELAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFcr/////////////////////////////////////////////////////yRQAAAAA0/////////////pxAAAAAAAAAAAAAAAAAAAAAAAAAAAATOr////////////3FgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQECAgMDAwQFBQYHCAgJCgsMDg8QERIUFRYYGRocHR8gIiMkJicpKiwtLjAxMzY5P0tZa4Cy/////////////////9+OemlbUUpHRkdHR0dHR0dHR0dHR0dHR0dHR0dHRkdKUVtpeo7f/////////////////7KAa1lLPzk2MzEwLi0sKiknJiQjIiAfHRwaGRgWFRQSERAPDgwLCgkICAcGBQUEAwMDAgIBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4kS+L//+JLJA4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAf7f/////////////////////////////////////////////////////sHgAAAACl///////////+cgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAT+7//////////9UFAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUGBgcICQoLDA0ODxESExQWFxgaGx0eICEiJCUnKCorLS4vMTI0NzxEUGF1jOX/////////////////s4VxYldOSUdGRkZGRkZGRkZGRkZGRkZGRkZGRkZGR0lOV2JxhbP/////////////////5Yx1YVBEPDc0MjEvLi0rKignJSQiISAeHRsaGBcWFBMSEQ8ODQwLCgkIBwYGBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAV2f//2RUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACz3//////////////////////////////////////////////////////crAAAAAEX7/////////XEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAATvH/////////awAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgMDAwQFBQYHCAgJCgsMDg8QERIUFRYYGRscHR8gIiMlJigpKywtLzAyMzU6QEpYaX+q//////////////////GTfWtdUkxIR0ZGRkZGRkZGRkZGRkZGRkZGRkZGRkZHSExSXWt9k/H/////////////////qn9pWEpAOjUzMjAvLSwrKSgmJSMiIB8dHBsZGBYVFBIREA8ODAsKCQgIBwYFBQQDAwMCAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABHK///KEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMPf/////////////////////////////////////////////////////9y8AAAAAA3n+/////+5oAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAASN3//////54LAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUGBgcICQoLDA0ODxESExQWFxkaGx0eICEjJCYnKSorLS4wMTM1NzxEUGBzid3/////////////////yYp1ZFlPSkdGRkZGRkZGRkZGRkZGRkZGRkZGRkZGRkZHSk9ZZHWKyf/////////////////diXNgUEQ8NzUzMTAuLSsqKScmJCMhIB4dGxoZFxYUExIRDw4NDAsKCQgHBgYFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFLg4FIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAANnPb29fX19fX19fX19fX19fX19fX19fX19fX19fX19fX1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HB4fISIkJScoKiwtLzAyMzU2Oj5GUF5xhsb//////////////////J+DcGFVTUlIR0dHR0dHR0dHR0dHR0dHR0dHR0dHR0dHR0dHR0hJTVVhcIOf/P/////////////////GhnFeUEY+OjY1MzIwLy0sKignJSQiIR8eHBsZGBYVExIRDw4NDAsKCQgHBgUFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAlP///////////////////////+RGICEhISEhISEhISEhISEhISEhISEhIBQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABPV//xGAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQYHBwgJCgsMDg8QERMUFRcYGhsdHiAiIyUmKCorLS4wMjM1Njk7QktXZ3uS8//////////////////ekHxqXVNMSUhISEdHR0dHR0dHR0dHR0dHR0dHR0dHR0dHR0hISElMU11qfJDe//////////////////OSe2dXS0I7OTY1MzIwLi0rKigmJSMiIB4dGxoYFxUUExEQDw4MCwoJCAcHBgUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADa//////////////////////////Te39/f39/f39/f39/f39/f39/f39/eyJQwAAAAAAAAAAAAAAAAAAAAAAAAAAAOMUhVWk09HwAAAAAAAAAAAAAAAAAAAAAZtv///7QfAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUFBgcICQoLDA0ODxESExUWGBkbHB4fISMkJicpKywuMDEzNDY3Oz5GUF9xhr3//////////////////7SIdWVZUUxJSEhISEhISEhISEhISEhISEhISEhISEhISEhISEhISUxRWWV1iLT//////////////////72GcV9QRj47NzY0MzEwLiwrKScmJCMhHx4cGxkYFhUTEhEPDg0MCwoJCAcGBQUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPT//////////////////////////////////////////////////////////+dRAAAAAAAAAAAAAAAAAAAAABhksNPo9fz/9+7dxYsyAwAAAAAAAAAAAAEXatT/////2U0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABA/38AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQYHBwgJCgsMDg8QERMUFhcZGhwdHyAiJCUnKSosLS8xMjQ2Nzo8QktYZ3qR7f/////////////////xlYFvYVZPSklJSUlJSUhISEhISEhISEhISEhISEhISEhISUlJSUlJSk9WYW+BlfH/////////////////7ZF6Z1hLQjw6NzY0MjEvLSwqKSclJCIgHx0cGhkXFhQTERAPDgwLCgkIBwcGBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA9v///////////////////////////////////////////////////////////+YqAAAAAAAAAAAAAAAAACiN7P////////////////rATwkAAAAAAABArvP////////ndQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH//vwAAAAAAAAAAAAAAAAAAAAAAAH+//////////////////////////////////78AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH////////////////9/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBAUFBgcICQoLDA0OEBESFBUWGBkbHR4gISMlJigqKy0vMDI0NTc5PEBGUV9whbX//////////////////8qNemlcU05LSkpKSUlJSUlJSUlJSUlJSUlJSUlJSUlJSUlJSUlKSkpLTlNcaXqNyv//////////////////tYVwX1FGQDw5NzU0MjAvLSsqKCYlIyEgHh0bGRgWFRQSERAODQwLCgkIBwYFBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD1/////////////////////////////////////////////////////////////48AAAAAAAAAAAAAAA1+6///////////////////////tDoAAAAAafn//////////+2DAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABA////fwAAAAAAAAAAAAAAAAAAAABA/////////////////////////////////////78AAAAAAAAAAAAAAAAAAAAAAAAAAAAAf39/f39/f39/v////////////////79/f39/f39/f38AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQYHBwgJCgsNDg8QEhMUFhcZGhweHyEiJCYnKSstLjAyMzU3ODs+Q0xXZ3qQ5v/////////////////8oYZzZVlRTUxLSkpKSkpKSkpKSkpKSkpKSkpKSkpKSkpKSkpKSkpKS0xNUVllc4ah/P/////////////////mkHpnV0xDPjs4NzUzMjAuLSspJyYkIiEfHhwaGRcWFBMSEA8ODQsKCQgHBwYFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPX/////////////////////////////////////////////////////////////2QAAAAAAAAAAAAArwf//////////////////////////7WwDAEH5////////////7H8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH////+/AAAAAAAAAAAAAAAAAAAAAL///////////////////////////////////////78AAAAAAAAAAAAAAAAAAAAAAAAAAAD//////////////////////////////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAwMEBAUFBgcICQoLDA0OEBESFBUXGBobHR8gIiMlJykqLC4wMTM1Njg6PEFHUV9wha7//////////////////96Tf25gV1BNTEtLS0tLS0tKSkpKSkpKSkpKSkpKSkpKSkpLS0tLS0tLTE1QV2Buf5Pe//////////////////+uhXBfUUdBPDo4NjUzMTAuLCopJyUjIiAfHRsaGBcVFBIREA4NDAsKCQgHBgUFBAQDAwICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA9f/////////////////////////////////////////////////////////////zAAAAAAAAAAAAPN3//////////////////////////////z0CrP/////////////lbwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAED/////////fwAAAAAAAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAf////78AAAAAAAAAAAAAAAAAAAAAAAAAAP//////////////////////////////////////////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQYHBwgJCgsNDg8QEhMVFhgZGxweICEjJSYoKiwtLzEzNDY4OTw/Q0xXZ3qP3///////////////////tot4aVxVUE5NTExMTExLS0tLS0tLS0tLS0tLS0tLS0tLS0tLTExMTExNTlBVXGl4i7b//////////////////9+PemdXTEM/PDk4NjQzMS8tLCooJiUjISAeHBsZGBYVExIQDw4NCwoJCAcHBgUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD1//////////////////////////////////////////////////////////////UAAAAAAAAAADjj///////////////////////////////7KRTd/////////////9dPAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAED//////////////78AAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAf////78AAAAAAAAAAAAAAAAAAAAAAAAAf3////9/f39/f39/f39/f39/f39/f39/f39/////f38AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAwMDBAUFBgcICQoLDA0OEBESFBUXGBocHR8hIiQmJykrLS8wMjQ2Nzk7PkFIUV9vhKb+//////////////////GYhHNlWlRPTk1NTU1NTExMTExMTExMTExMTExMTExMTExMTExMTU1NTU1OT1RaZXOEmPH//////////////////qaEb19RSEE+Ozk3NjQyMC8tKyknJiQiIR8dHBoYFxUUEhEQDg0MCwoJCAcGBQUEAwMDAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPX/////////////////////////////////////////////////////////////9QAAAAAAAAAk3//////////////////////79v3///////AgHuz/////////////wicAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP////////////+/QAAAAAAAAAAAAAAAAP///wAAQH9/f39/f39/f39/f39/f39/QAAAAAAAf////78AAAAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQYGBwgJCgsNDg8QEhMVFhgZGx0eICIjJScpKiwuMDIzNTc5Oz1ARUxYZnqO2f//////////////////y5F9bmFZUlBPTk5OTk1NTU1NTU1NTU1NTU1NTU1NTU1NTU1NTU1NTk5OTk9QUllhbn2Ry///////////////////2Y56ZlhMRUA9Ozk3NTMyMC4sKiknJSMiIB4dGxkYFhUTEhAPDg0LCgkIBwYGBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA9f/////////////////////////////////////////////////////////////1AAAAAAAACrr/////////////////////uDoQR8z//////CkR2v////////////+NDwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD///////+/QAAAAAAAAAAAAAAAAAAA////AABA//////////////////////9/AAAAAAAAf////78AAAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAUFBgcICQoLDA0OEBETFBUXGRocHh8hIyQmKCosLS8xMzU3ODo8P0JIUl9wg6L7//////////////////ykindpX1dSUVBPT09PTk5OTk5OTU1NTU1NTU1NTU1NTU1OTk5OTk5PT09PUFFSV19pd4qk/P/////////////////7ooNwX1JIQj88Ojg3NTMxLy0sKigmJCMhHx4cGhkXFRQTERAODQwLCgkIBwYFBQQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD1//////////////////////////////////////////////////////////////UAAAAAAABy/////////9yhrfT//////84SAAAAHuX/////XQCg/////////////jgBAAAAAAAAAAAAAAAAAAAAAAAAf///////////AAAAAAAAAAAAAAB/////vwAAAAAAAAAAAAAAAAAAAAD///8AAED//////////////////////38AAAAAAAAAf////78AAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQYGBwgJCgsNDg8QEhMVFhgZGx0fICIkJicpKy0vMTI0Njg6PD1BRU5ZZ3qO0P//////////////////35aDc2ZcVlJRUVBQUE9PT09PT05OTk5OTk5OTk5OTk5OTk5PT09PT09QUFBRUVJWXGZzg5bf///////////////////QjnpnWU5FQT08Ojg2NDIxLy0rKScmJCIgHx0bGRgWFRMSEA8ODQsKCQgHBgYFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPX/////////////////////////////////////////////////////////////9QAAAAAAHuP///////+xHwAFRuT/////fgAAAAAAmP////9/AD/x//////////+pAQAAAAAAAAAAAAAAAAAAAAAAAAB///////////9AAAAAAAAAAAAAAAD///9AAAAAAAAAAAAAAAAAAAAAAP///wAAQP//////////////////////fwAAAAAAAAAAf////wAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAUFBgcICQoLDA0OEBETFBYXGRocHiAhIyUnKSosLjAyNDY4OTs9QERKU19wg535//////////////////+4j31uYlpWU1JSUVFRUFBQUE9PT09PT09PT09PT09PT09PT09PUFBQUFFRUVJSU1ZaYm59j7j///////////////////mdg3BfU0pEQD07OTg2NDIwLiwqKSclIyEgHhwaGRcWFBMREA4NDAsKCQgHBgUFBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA9f/////////////////////////////////////////////////////////////1AAAAAAB6////////7CgAAAAAdP3///95AAAAAACS////7ywAAGv2////////xR0AAAAAAAAAAAAAAAAAAAAAAAAAAH///////////38AAAAAAAAAAAAAAH//vwAAAAAAAAAAAAAAAAAAAAAA////AABA//////////////////////9/AAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAB///9/AAAAAH///38AAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQEBQYGBwgJCgsNDg8QEhMVFhgaGx0fISIkJigqLC0vMTM1Nzk7PT9BRk5ZZ3mNyf//////////////////8ZyIeGpfWVVTU1NSUlJRUVFRUFBQUFBQUFBQUFBQUFBQUFBQUFBRUVFRUlJSU1NTVVlfaniInPH//////////////////8mNeWdZTkZBPz07OTc1MzEvLSwqKCYkIiEfHRsaGBYVExIQDw4NCwoJCAcGBgUEBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD1//////////////////////////////////////////////////////////////UAAAAACt7///////+/DgAAAAA/8f///8MKAAAAFN3///+PAEQ6AEqy9P//2YoZAAAAAAAAAAAAAAAAAAAAAAAAAAAAgP//////5P//fwAAAAAAAAAAAAAAAP9AAAAAAAAAAAAAAAAAAAAAAAD///8AAED//////////////////////38AAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAH///38AAAAAf///fwAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBgcICQoLDA0OEBETFBYXGRscHiAiIyUnKSstLzEzNTY4Ojw+QURLVGBwg5n0///////////////////NlYJyZ19YVlRUVFNTU1JSUlFRUVFRUVFRUVFRUVFRUVFRUVFRUVFSUlJTU1NUVFRWWF9ncoKVzf//////////////////9JmDcGBUS0RBPjw6ODY1MzEvLSspJyUjIiAeHBsZFxYUExEQDg0MCwoJCAcGBQQEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPX/////////////////////////////////////////////////////////////9QAAAANM/////////9QVAAAAAFT7/////aQgCC27////3iYA2+NBAAAkNTYeAAAAAAAAAAAAAAAAAAAAAH8AAAAAAADA///////s//9/AAAAAQFBQAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAP///wAAQP//////////////////////fwAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAf///fwAAAAB///9/AAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgIDAwQEBQUGBwgJCgsMDg8QEhMVFhgaGx0fISMkJigqLC4wMjQ2ODo8PkBDR05ZaHmNwv///////////////////KeOfW5kXVhXVVVVVFRTU1NTUlJSUlJSUlFRUVFRUVFRUlJSUlJSUlNTU1NUVFVVVVdYXWRufY6n/P//////////////////wo15aFlOR0NAPjw6ODY0MjAuLCooJiQjIR8dGxoYFhUTEhAPDgwLCgkIBwYFBQQEAwMCAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA9f/////////////////////////////////////////////////////////////1AAAAEpb//////////3YAAAAPuP////////To+P///+ktAGL///qdQRwLAAAAAAAAAAAAAAAAAAAAAABA////QUC/////7v///+z/////gAiQ////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA////AAAAv7+/v7+/v7+/v7+/v7+/v79/AAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAB///9/AAAAAH///38AAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDBAQFBgcICQoLDA0OEBETFBYXGRscHiAiJCYnKSstLzEzNTc5Oz0/QkVLVGFvgpjv///////////////////hmod4a2JcWFdXVlZVVVRUVFNTU1NTU1JSUlJSUlJSUlJSUlNTU1NTU1RUVFVVVlZXV1hcYmt4h5rh///////////////////vmIJvYVRLRUI/PTs5NzUzMS8tKyknJiQiIB4cGxkXFhQTERAODQwLCgkIBwYFBAQDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD1//////////////////////////////////////////////////////////////UAAAAsxv///////////JphasD/////////////////ZwBP4///////6LAMAAAAAAAAAAAAAAAAAAAAAL/////////////t//////////////////+AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAH///38AAAAAf///fwAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBQUGBwgJCgsMDg8QEhMVFhgaHB0fISMlJykqLC4wMjU3OTs9P0FESU9ZZ3iMuv///////////////////7uUgXNoYFxaWFhXV1ZWVVVVVFRUVFRTU1NTU1NTU1NTU1NTU1RUVFRUVVVVVlZXV1hYWlxgaHOBlLv///////////////////+6jHhnWU9JREE/PTs5NzUyMC4sKiknJSMhHx0cGhgWFRMSEA8ODAsKCQgHBgUFBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPX/////////////////////////////////////////////////////////////9QAAAFXa/////////////////////////////////8IEHen/////////nAAAAAAAAAAAAAAAAAAAAAB////////////x7v///////+n///////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAf///fwAAAAB///9/AAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAgMDBAQFBgcHCAkKDA0OEBETFBYXGRscHiAiJCYoKiwuMDI0Njg6PD5AQ0ZMVGBwgZfo///////////////////xoI19cGZgW1pZWVhYV1dWVlZVVVVVVFRUVFRUVFRUVFRUVFRUVFVVVVVWVlZXV1hYWVlaW2BmcH2NoPH//////////////////+iXgXBgVExGQ0A+PDo4NjQyMC4sKigmJCIgHhwbGRcWFBMREA4NDAoJCAcHBgUEBAMDAgICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA9f/////////////////////////////////////////////////////////////1AAAAc+b////////////////////////////////6RQCZ//////////UtAAAAAAAAAAAAAAAAAAAAQP///+br////+P/////////////s///s7OT//78AAAAAAAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAB///9/AAAAAH///38AAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAwMEBQUGBwgJCgsMDQ8QEhMVFhgaHB0fISMlJykrLS8xMzU3OTs9P0FESVBZZ3iMtP///////////////////8+Zh3hsZF9cW1paWVlYWFdXV1ZWVlZVVVVVVVVVVVVVVVVVVVVVVlZWVldXV1hYWVlaWltcX2RseIeZz////////////////////7SMeGdZUElEQT89Ozk3NTMxLy0rKSclIyEfHRwaGBYVExIQDw0MCwoJCAcGBQUEAwMCAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAD1//////////////////////////////////////////////////////////////UAAACB7P///////////////////////////////6gAPPr/////////8BAAAAAAAAAAAAAAAAAAAAB////r////8ff////////////////s7P///////38AAAAAAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAH///38AAAAAf///fwAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgMDBAQFBgYHCAkKCw0ODxESFBUXGRscHiAiJCYoKiwuMDI0Njg6PD9BREdMVGBvgZXh///////////////////8qpKBdGtjX11cW1taWllZWFhYV1dXVlZWVlZWVlZWVlZWVlZWVlZWV1dXWFhYWVlaWltbXF1fY2t0gZKq/P//////////////////4ZWBb2BUTEdEQT88Ojg2NDIwLiwqKCYkIiAeHBsZFxUUEhEPDg0LCgkIBwYGBQQEAwMCAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPX///////////////////////////j19fX1+P//////////////////////////9QAAAIDs///////////49f/////////////////7MADA///////////oDgAAAAAAAAAAAAAAAAAAQP///+v/////////smYzBjN4tP//////////5P///wAAAAAAAH8AAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAf///fwAAAAB///9/AAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgICAwMEBAUGBwgJCgsMDQ8QERMVFhgaGx0fISMlJykrLS8xMzU3OTw+QEJFSVBaZ3eLq/7//////////////////+GejHxxaGJfXV1cXFtbWlpZWVlYWFhXV1dXV1dXVlZWVldXV1dXV1dYWFhZWVlaWltbXFxdXV9iaHF8jJ7h///////////////////+q4t3Z1pQSUVCQD48OTc1MzEvLSspJyUjIR8dGxoYFhUTERAPDQwLCgkIBwYFBAQDAwICAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAA9f///////////////////////91yHwoKCgofc93////////////////////////1AAAAcOX////////6jR0KWOL//////////////6EAUvv//////////5kAAAAAAAAAAAAAAAAAAAC//////////////58xAAAAAAAxtP///////+z/////fwAAAAAAv38AAAAAAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAB///9/AAAAAH///38AAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgIDAwQFBQYHCAkKCwwODxESFBUXGRocHiAiJCYoKiwuMDI0Njg7PT9BREZMVF9ugJXb////////////////////vJiHeG5nYmBeXl1dXFxbW1paWVlZWFhYWFhYV1dXV1dXV1dYWFhYWFhZWVlaWltbXFxdXV5eYGJnbniHmLz////////////////////blYBuX1RMRkRBPz07ODY0MjAuLCooJiQiIB4cGhkXFRQSEQ8ODAsKCQgHBgUFBAMDAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAD1///////////////////////IIgAAAAAAAAAAI8r///////////////////////UAAABb3P///////58AAAAAQPn////////////3Lga3////////////SwAAAAAAAAAAAAAAAAAAAAB//////+H////XNwAAAAAAAAA3uf/////s////v0AAAAAAAH///wAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAf39/fwAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAH///38AAAAAf///fwAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAwMEBAUGBgcICQoMDQ4QERMUFhgZGx0fISMlJykrLS8xMzU3OTw+QEJFSVBaZ3eKpvz///////////////////KjkYJ2bGZhYF9fXl5dXVxcW1taWlpZWVlZWVhYWFhYWFhYWFhZWVlZWVpaWltbXFxdXV5eX19gYWZsdoKRo/L///////////////////ymindnWlBJRUJAPjw5NzUzMS8tKyknJSMhHx0bGRgWFBMREA4NDAoJCAcGBgUEBAMDAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAPX////////////////////67SsAAAAAAAAAAAAALO36////////////////////9QAAADDK///////9QwAAAAAAzf/////////WiUcARPz//////////90bAAAAAAAAAAAAAAAAAAAAAAAB/////////3wAAAAAAAAAAACH8f//7P///78AAAAAAAB//////wAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAQL///////0AAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAf///fwAAAAB///9/AAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgIDAwQEBQYHCAkKCwwNDxASExUWGBocHh8hIyUnKSsuMDI0Njg7PT9BQ0dMVWBuf5TT////////////////////0J2LfXJqZWJhYGBfX15eXV1cXFtbW1paWlpZWlpaWlpaWlpaWllaWlpaW1tbXFxdXV5eX19gYGFiZWpyfYud0P///////////////////9OUf25gVUxHQ0E/PTs4NjQyMC4rKSclIyEfHhwaGBYVExIQDw0MCwoJCAcGBQQEAwMCAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAA9f/////////////////IZzAfAAAAAiAiIiACAAAAHzBoxv/////////////////1AAAAFaD///////1CAAAAAADM///////wbwcAAAC7////////////mAAAAAAAAAAAAAAAAAAAAAAAAABA///r////PgAAAAAAAAAAAETv////////AAAAAAC///////////9AAAAAAAAAAAAA////AAAAAAAAAAAAAED//////////wAAAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAB///9/AAAAAH///38AAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAgMDBAUFBgcICQoLDA4PERIUFRcZGxweICIkJigqLC4xMzU3OTw+QEJFSlBZZXaIofn///////////////////ytloZ5cGllY2JhYWBgX19eXl1dXFxcW1xcW1xdXV5fX19fXl1dXFtcXFtcXFxdXV5eX19gYGFhYmNlaXB5hpat/P//////////////////+aGIdmVZUEpFQkA+PDk3NTMxLiwqKCYkIiAeHBsZFxUUEhEPDgwLCgkIBwYFBQQDAwICAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAD1////////////////mgsAAAAAAABf3eDg3V4AAAAAAAAJmf////////////////UAAAAFW////////5wAAAAAPfn/////7kcAAAAAN/3///////////RIAAAAAAAAAAAAAAAAAAAAAAAAAED//+X///8SAAAAAAAAAAAAE/H///////8AAAAAAAAA//////+/AAAAAAAAAAAAAAD///8AAAAAAAAAAAAAv////////////wAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAH///38AAAAAf///fwAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgICAwMEBQUGBwgJCgwNDhARExQWGBkbHR8hIyUnKSstLzE0Njg6PT9BQ0dMVF5tfpLM////////////////////4qGQgXZuaGVjY2JiYWFgYF9fXl5dXl1dXl9gYWNkZWZnZ2ZlZGNhYF9eXV1eXV5eX19gYGFhYmJjY2VobnaBkKHi////////////////////zJJ+bV5UTEdDQT89Ojg2NDEvLSspJyUjIR8dGxkYFhQTERAODQwKCQgHBgUFBAMDAgICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAPb//////////////70GAAAAAAAAAKz/////rQAAAAAAAAAHvv//////////////9gAAAAAQ6v//////+ooXCVPg//////9rAAAAAACd////////////xwUAAAAAAAAAAAAAAAAAAAAAAAAAQP//7P///xEAAAAAAAAAAAAT8v//////vwAAAAAAAAAAf///QAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAD/////////////AAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAf///fwAAAAB///9/AAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgMDBAQFBgcHCAoLDA0PEBITFRYYGhweICIkJigqLC4wMjQ3OTs+QEJFSU9YZXSHnvT///////////////////++m4t9c21nZmRkY2NiYmFhYGBfYF9gYGFjZWdpbG5wcXJycXBubGlnZWNhYGBfYF9gYGFhYmJjY2RkZmdtc32Lm77////////////////////0nod0ZVhPSUVCQD47OTc0MjAuLCooJiQiIB4cGhgWFRMSEA8NDAsKCAcHBgUEBAMDAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAA9P/////////////4NQAAAAUJAAAAyv/////LAAAACQUAAAA29//////////////zAAAAAACT//////////by/v//////yQ8AAAAAHuH///////////9qAAAAAAAAAAAAAAAAAAAAAAAAAAC/////////PgAAAAAAAAAAAET2///3////fwAAAAAAAAAA/78AAAAAAAAAAAAAAAAA////AAAAAAAAAAAAAP////////////8AAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAB///9/AAAAAH///38AAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAwMEBAUGBwgJCgsMDg8REhQVFxkbHB4gIiQmKCotLzEzNTg6PD5BQ0ZMU15sfZDE////////////////////8qaVhnpxbGdmZWVkZGNjYmJiYmFiY2RmaGtucXV4e36AgYGAfnt4dXFua2hmZGNiYWJiYmJjY2RkZWVmZ2xxeoaVpvL////////////////////EkH1sXlNMRkNBPjw6ODUzMS8tKigmJCIgHhwbGRcVFBIRDw4MCwoJCAcGBQQEAwMCAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAADZ/////////////5EAAAAMmLRgOJH4//////iRN2C0mAsAAACP/////////////9cAAAAAAC3s//////////////////+IAAAAAABo/v//////////5hMAAAAAAAAAAAAAAAAAAAAAAABA/////+z///+HAAAAAAAAAAAAfP///////////wAAAAAAAAB/QAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAA/////////////wAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAH///38AAAAAf///fwAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgIDAwQFBQYHCAkKCw0ODxESFBYYGRsdHyEjJScpKy0vMjQ2ODs9P0JFSE9YZHOGmu/////////////////////SoI+Bd3BraGdmZmVlZGRkZGRkZWdoa25ydnp/g4iLj5CSkpCPi4iDf3p2cm5raGdlZGRkZGRkZWVmZmdoa3B3gY+g0v///////////////////++ahnNkWE9IRUI/PTs4NjQyLy0rKSclIyEfHRsZGBYUEhEPDg0LCgkIBwYFBQQDAwICAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAJL////////////hIgAAAF/////r///////////r////YgAAACPh////////////kAAAAAAAAY3/////////////////+1YAAAAAA6X///////////99AAAAAAAAAAAAAAAAAAAAAAAAv//////n/////9c2AAAAAAAAAD/O///////s/////38AAAAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAD///////////+/AAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAf///fwAAAAB///9/AAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAgMDBAUFBgcICQoMDQ4QERMVFhgaHB4fISMmKCosLjAyNTc5Oz5AQkZLUl1qe4+8/////////////////////LCZin51bmppaGdnZmZmZmZnaGprbnF1en+Eio+Vm6C4w8nJw7igm5WPioR/enVxbmtqaGdmZmZmZmdnaGlqbnV+ipmw/P///////////////////7yPe2pdUktGQkA+Ozk3NTIwLiwqKCYjIR8eHBoYFhUTERAODQwKCQgHBgUFBAMDAgICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAKe3//////////5YAAAAV3v/////////i4v/////////gFgAAAJf//////////+snAAAAAAAAF9H////////////////xQQAAAAAf4v//////////5B4AAAAAAAAAAAAAAAAAAAAAAABA/////////////7Q4AAAAAAA2tP/////////u////AAAAAAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAAAAAAAAAD//////////0AAAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAB///9/AAAAAH///38AAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgICAwQEBQYHBwgKCwwNDxASExUXGRocHiAiJCYoKiwvMTM1ODo8P0FESE5WY3KEmej////////////////////jpJOFenNuamlpaGloaGhqam1ucnV5fYOIj5acpsjs+/////////vsyKaclo+Ig315dXJubWpqaGhoaWhpaWpuc3qFk6Tj////////////////////6JmEcmNWTkhEQT88Ojg1MzEvLCooJiQiIB4cGhkXFRMSEA8NDAsKCAcHBgUEBAMCAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAASub/////////cgAAAID////////MXCcnXM3///////+AAAAAdP/////////lSQAAAAAAAAAAQvP//////////////+s3AAAAAE3///////////9/AAAAAAAAAAAAAAAAAAAAAAAAAAB////d////7v///8x4MwYzeMz////2////9////38AAAAAAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAH///////79/AAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAH///38AAAAAf///fwAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgMDBAQFBgcICQoLDA4PERIUFRcZGx0fISMlJykrLS8xNDY4Oz0/QkVKUltpeo61/////////////////////8CejoJ4cWxra2pqa2tsbnBydXh9gYeNk5mhs9r5////////////////+dqzoZmTjYeBfXh1cnBubGtrampra2xxeIKOnsD/////////////////////tY56aVtSSkVCPz07ODY0MS8tKyknJSMhHx0bGRcVFBIRDw4MCwoJCAcGBQQEAwMCAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKJDY9PX19fVyAAAAXfn/////zhsAAAAAG8//////+V0AAABz9fX19fTYjicAAAAAAAAAAAAAXPz/////////////4yYAAAAAif//////////2hUAAAAAAAAAAAAAAAAAAAAAAAAAAAD////b5v///+z/////////////6//////z//+/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAB/f39/AAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAwMEBAUGBwgJCgsNDg8RExQWGBkbHR8hIyUnKSsuMDI0Nzk7PkBDR0xVYXCDl+L////////////////////yqZeJfnVwbWxsbG5ucHJ1eHyAhYqQl56nxer+//////////////////////7qxaeel5CKhYB8eHVycG5ubGxsbXB1fomXqfL////////////////////il4NwYVVMR0NAPjs5NzQyMC4rKSclIyEfHRsZGBYUExEPDg0LCgkIBwYFBAQDAwICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYJCgoKCgUAAAAASd7///5QAAAAAAAAUf7//95JAAAAAAUKCgoKCQYAAAAAAAAAAAAAAAAAZ/X////////////PCQAAAALG//////////9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH//////////////////////2OP//////////0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgIDAwQFBQYHCAkKDA0OEBETFRYYGhweICIkJigqLC4wMzU3Ojw+QURJUFpoeIys/v///////////////////9OikoV7c3Bub29xc3V5e4CEiY6Vm6Ox1/b/////////////////////////////9texo5uVjomEgHt5dXNxb29ucHN7hZKi0/////////////////////6sjHhoWlBJREE+PDo3NTMwLiwqKCYkIiAeHBoYFhUTERAODQwKCQgHBgUFBAMDAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAdv//6yQAAAAAAAAl6///dgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAATOD//////////2kAAAAAFPP/////////swQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/////////////k//////////////////9/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAA////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAgMDBAUGBgcICQsMDQ8QEhMVFxgaHB4gIiQmKCosLzEzNTg6PT9CRUtUX26Bldv////////////////////8sZyOgnp0cnJzdXh7f4OIjZOZoKfC5v3///////////////////////////////////3mwqegmZONiIN/e3h1c3JydHqCjpyx/P///////////////////9uVgW5fVEtFQj89Ojg1MzEvLCooJiQiIB4cGhgXFRMSEA8NDAsJCAcGBgUEAwMCAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB3///pIwAAAAAAACTq//93AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJaf+//////+UAwAAAAA9/P///////+crAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQP///38A///////////r/////78Bwf//vwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAAAD///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgICAwQEBQYHCAkKCwwNDxASFBUXGRsdHiAiJCcpKy0vMTQ2ODs9QENHTlhmdoqn/P///////////////////+Onl4qAenZ2eHt+goeMkZedpLDT8///////////////////////////////////////////89OwpJ2XkYyHgn57eHZ2eoCKl6fj/////////////////////KeKdmZYTkdDQD07ODY0MS8tKyknJCIgHh0bGRcVFBIQDw0MCwoJCAcGBQQEAwICAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAASdz///9PAAAAAAAAUP///9xIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFO72trDWwAAAAAAAGb/////////agAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEAAAAAAAP///////+r//38AAAAAAEB/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//////////////////////////////////////////////+/AAAAAAAAAAAAAAAAAAAAAAAA////////////////////////////////////vwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgMDBAQFBgcICQoLDA4PERIUFhcZGx0fISMlJykrLTAyNDY5Oz5ARElSXmx/k9P/////////////////////xKOVioJ9fH2BhIqPlZqhqL7h/P////////////////////////////////////////////////zhvqihmpWPioSBfXx9goqVo8T/////////////////////05N/bF5SSURAPjs5NjQyMC0rKSclIyEfHRsZFxYUEhEPDgwLCgkIBwYFBAQDAwICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFz2/////9AbAAAAABzR//////ZbAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAaGQAAAAAAAAAAh////////6MEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgP//////4P//fwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABA/////////////////////////////////////////////0AAAAAAAAAAAAAAAAAAAAAAAAB///////////////////////////////////9AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAwMEBAUGBwgJCgsNDg8RExQWGBkbHR8hIyUnKSwuMDI1Nzk8PkJGTFZjdIeg+f////////////////////Szo5aNhoSEiI2SmJ6lrs7v////////////////////////////////////////////////////////786upZ6Yko2IhISGjZajs/T////////////////////5oId0Y1ZMRkI+PDk3NTIwLiwpJyUjIR8dGxkYFhQTEQ8ODQsKCQgHBgUEBAMDAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgv///////9BbExRc0v///////4IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACi///////NEwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB///////////9/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB/v////////////////////////////////////////79/AAAAAAAAAAAAAAAAAAAAAAAAAAAA//////////////////////////////+/QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgIDAwQFBQYHCAkKCw0OEBETFBYYGhweHyEkJigqLC4wMzU3Ojw/QkdQW2p8kcz/////////////////////5bOmmpKPjpCVm6Kpu976//////////////////////////////////////////////////////////////reu6mim5WQjo+Smqaz5f/////////////////////MkXxqW1BHQj88Ojc1MzAuLCooJiQhHx4cGhgWFBMREA4NCwoJCAcGBQUEAwMCAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAV3//////////29//////////fFgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAK//////5C4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH///////////0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgMDBAUFBgcICQoMDQ4QERMVFhgaHB4gIiQmKCosLzEzNTg6PEBDS1RhcYWc9P/////////////////////euKuinZqbn6Wtyuz/////////////////////////////////////////////////////////////////////7MqtpZ+bmp2iq7je//////////////////////SchXFhVEtDQDw6ODUzMS8sKigmJCIgHhwaGBYVExEQDg0MCgkIBwYFBQQDAwICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABf////9f//////////9v///18AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAArf///+Q7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAf///////////AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAwMEBQYGBwgJCwwNDxASExUXGBocHiAiJCYoKi0vMTM2ODo9QUZOWWh6jsP//////////////////////9m+tK2pqau32ff///////////////////////////////////////////////////////////////////////////fZt6upqa20vtn//////////////////////8OOemhZTkZBPTo4NjMxLy0qKCYkIiAeHBoYFxUTEhAPDQwLCQgHBgYFBAMDAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAWewVYukf3//////ZEuV8GdBQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACN///YNwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQECAgIDAwQFBgcHCAoLDA0PEBIUFRcZGxweICIkJikrLS8xNDY4Oz5CSFJfb4KY7///////////////////////3se/u7jL6P7////////////////////////////////////////////////////////////////////////////////+6Mu4u7/H3v//////////////////////75iCb19SSEI+Ozg2NDEvLSspJiQiIB4cGxkXFRQSEA8NDAsKCAcHBgUEAwMCAgIBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADAAACyf/////IAQAAAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAC7HnRkAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQICAgMEBAUGBwgJCgsMDg8REhQVFxkbHR8hIyUnKSstLzI0Njk7P0RLV2V3i7r////////////////////////85Nvg9v////////////////////////////////////////////////////////////////////////////////////////bg2+T8////////////////////////uot3ZVdLRD87OTY0Mi8tKyknJSMhHx0bGRcVFBIRDw4MCwoJCAcGBQQEAwICAgEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACr/////6oAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAywZAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAgICAwQEBQYHCAkKCwwODxESFBYXGRsdHyEjJScpKy0wMjQ2OTxARk9cbH+V6P/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////olX9sXE9GQDw5NjQyMC0rKSclIyEfHRsZFxYUEhEPDgwLCgkIBwYFBAQDAgICAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGL19fX1YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQECAgMDBAQFBgcICQoLDQ4PERIUFhcZGx0fISMlJykrLTAyNDY5PEJJVGJ0iLH///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////+xiHRiVElCPDk2NDIwLSspJyUjIR8dGxkXFhQSEQ8ODQsKCQgHBgUEBAMDAgIBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAwMEBAUGBwgJCgsNDg8RExQWGBkbHR8hIyUnKSstMDI0Nzo9Q0xZaXyS4f///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////+GSfGlZTEM9Ojc0MjAtKyknJSMhHx0bGRgWFBMRDw4NCwoJCAcGBQQEAwMCAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgIDAwQFBQYHCAkKCw0OEBETFBYYGRsdHyEjJScpKy0wMjQ3Oj5GUF9whaj+/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////qiFcF9QRj46NzQyMC0rKSclIyEfHRsZGBYUExEQDg0LCgkIBwYFBQQDAwICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABcIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH78/Pz8/Pz8/AIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAXrw8PDw8PB5AQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABn3f/////dZwAAAAAAAAAAAAAAAAAAAAAduu2+YwYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgMDBAUFBgcICQoMDQ4QERMUFhgaGx0fISMlJykrLTAyNDY7QElWZXmO2f//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////2Y55ZVZJQDs2NDIwLSspJyUjIR8dGxoYFhQTERAODQwKCQgHBgUFBAMDAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAphbbo//vSoGUEAAAAAAAAAAAAAAAAAAAAAAAAf///////////RAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAN+f////////kNAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGvv////////7GgAAAAAAAAAAAAAAAAAAA9T/////3FAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAwMEBQUGBwgJCgwNDhARExQWGBobHR8hIyUnKSstMDI0NzxDTVtsgqH7/////////////////////////////////////////////////////////////////////////ffw6urw9/3////////////////////////////////////////////////////////////////////////7oYJsW01DPDc0MjAtKyknJSMhHx0bGhgWFBMREA4NDAoJCAcGBQUEAwMCAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADePj//////////80uAAAAAAAAAAAAAAAAAAAAAAB+///////9//+BAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABD0////////9BAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABe//////////9eAAAAAAAAAAAAAAAAAAAr/////////70uAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgIDAwQFBQYHCAkKDA0OEBETFBYYGhsdHyEjJScpKy0vMjQ4PUZSYXSK0P////////////////////////////////////////////////////////////////////7zyKqmpKKgoKKkpqrI8/7////////////////////////////////////////////////////////////////////QinRhUkY9ODQyLy0rKSclIyEfHRsaGBYUExEQDg0MCgkIBwYFBQQDAwICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKMn//////Njr//////l9AgAAAAAAAAAADAAAAAAAAIb//////+T//30AAAAAAAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/D////////wDwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGD//////////2AAAAAAAAAAAAAAAAAAAFv///////////yYFQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgMDBAUGBgcICQsMDQ4QERMUFhgaGx0fISMlJykrLS8xNTg/SVdofJj4/////////////////////////////////////////////////////////////////ufBpZ+ZlZGOjYuLjY6RlZmfpcHn/v////////////////////////////////////////////////////////////////iYfGhXST84NTEvLSspJyUjIR8dGxoYFhQTERAODQwLCQgHBgYFBAMDAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADLu////qDgKAAAdW+T///9wAAAAAAAAAAaZJCQEBBkkzf/9////7P//kSQPABIlYF8AAAAAAAAAAAAAAAAAAAZgsuP56ch8GwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP8P////////APAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYP//////////YAAAAAAAAAAAAAAAAAAAaP/////////////wcwUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAndQnAAAAAAAAAAAAAAAAAAAp1p4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAwMEBQYGBwgJCwwNDhARExQWGBkbHR8hIyUnKSstLzE0OUFNW2+Fxv//////////////////////////////////////////////////////////////+NewnpeQi4WBf3x6enp6fH+BhYuQl56w1/j//////////////////////////////////////////////////////////////8aFb1tNQTk0MS8tKyknJSMhHx0bGRgWFBMREA4NDAsJCAcGBgUEAwMCAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAy7v//51AAAAAAAAAAD57///YlAAAAAAAAWP///2Zl2P///+z////v/////58yrv///xIAAAAAAAAAAAAAAABG3v/////////2fgIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/w////////8A8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABg//////////9gAAAAAAAAAAAAAAAAAABo////////////////2k0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJ3//+0xAAAAAAAAAAAAAAAAMO3//6EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgIDAwQFBgYHCAkLDA0OEBETFBYYGRsdHyEiJCYoKiwvMTU7RFFhdo7x////////////////////////////////////////////////////////////7MekmZKLhH56dXJvbWtra2ttb3J1en6Ei5KZpMfs////////////////////////////////////////////////////////////8Y52YVFEOzUxLywqKCYkIiEfHRsZGBYUExEQDg0MCwkIBwYGBQQDAwICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMu7//+AgAAAAAAAAAAAAAKn//8QCAAAAABXX//////////z78f//////+v//////////pQAAAAAAAAAAAAAAZfz///3MsMDy////rwUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/D////////wDwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGD//////////2AAAAAAAAAAAAAAAAAAAGj//////////////////7ssAAAAAAAAAAAAAAAAAAAAAAAAAACa/////+EqAAAAAAAAAAAAAC3i/////5kAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgMDBAUGBgcICQsMDQ4QERMUFhgZGx0fICIkJigqLC4wNDxHVWd8rv3////////////////////////////////////////////////////////73rWelo6Gf3l0b2tnZGNhX19fX2FjZGdrb3R5f4aOlp613vv////////////////////////////////////////////////////////9rnxnVUc8NDAuLCooJiQiIB8dGxkYFhQTERAODQwLCQgHBgYFBAMDAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADLu///gIAAAAAk3HwAAAAAAFOn//0cAAAAMqf//+Pn////98/D////////s//r///r69///KgAAAAAAAAAAAEb8//6XGgAAAAdn7v//kwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP8P////////APAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYP//////////YAAAAAAAAAAAAAAAAAAAaP////////////////////yVFAAAAAAAAAAAAAAAAAAAAAAAAOf//////+4zAAAAAAAAAAAz7///////5QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAwMEBQYGBwgJCwwNDhARExQWFxkbHB4gIiQmKCosLjE1PUlYbIPT/f/////////////////////////////////////////////////////yzqebkoqDe3VvamZiX1xaWVdWVlZWV1laXF9iZmpvdXuDipKbp87y//////////////////////////////////////////////////////3Tg2xYST01MS4sKigmJCIgHhwbGRcWFBMREA4NDAsJCAcGBgUEAwMCAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAy7v//4CAAAAuO+///0zoAAAAAcv//fAAAAFD///rq7v/6/Pn/////////////7/n57+/p///jGwAAAAAAAAAG3v/+ZAAAAAAAAAAm6P/+OAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/w////////8A8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABg//////////9gAAAAAAAAAAAAAAAAAABo///////////////////////vcAUAAAAAAAAAAAAAAAAAAAAAM+7//////+QvAAAAAAAALuP//////+81AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgIDAwQFBgYHCAkLDA0OEBETFBYXGRscHiAiIyUnKSstMDU+Slxxjuz+//////////////////////////////////////////////////3kvJ+Xjod/eHNtZ2NfXFlXVVNTUlFRUVFSU1NVV1lcX2NnbXN4f4eOl5+85P3//////////////////////////////////////////////////uyOcVxKPjUwLSspJyUjIiAeHBsZFxYUExEQDg0MCwkIBwYGBQQDAwICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMu7//+AgAAARzf//////+zEAAAA9//+vAAAMrf//6P////T5///w1sSzxN3w////8PD////1//+0AAAAAAAAAGD//5cAAAAAAAAAAABE//+zAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/D////////wDwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGD//////////2AAAAAAAAAAAAAAAAAAAGj/////////////////////////2EsAAAAAAAAAAAAAAAAAAAAAKuD///////E5AAAAADfx///////iLQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgMDBAUGBgcICQoMDQ4PERIUFRcZGhweHyEjJScpKy0wNkBOX3Sn9/////////////////////////////////////////////////fUrJuTioN8dm9qZWFcWldUU1FRUE9PT09PT09PUFFRU1RXWlxhZWpvdnyDipObrNT3////////////////////////////////////////////////96d0X05ANjAtKyknJSMhHx4cGhkXFRQSEQ8ODQwKCQgHBgYFBAMDAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADLu///gIAAAEc3////J7v//xAAAAA7+/+EAAID////y////////5oEzDAAMQYPu////////9+r///80AAAAAAAAsv/9GgAAAAAAAAAAAADD//gNAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAE7////////+8EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYP//////////YAAAAAAAAAAAAAAAAAAAaP///////////////////////////7gqAAAAAAAAAAAAAAAAAAAAL+3//////+o1AAAy5///////7S8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAwMEBQYGBwgJCgwNDg8REhQVFxgaHB0fISMkJigqLC82QE5hdsX9/////////////////////////////////////////////+rDoZePhoB4cmxnY15aWFVTUVBQTk5NTU1NTU1NTU1NTk5QUFFTVVhaXmNnbHJ4gIaPl6HD6v/////////////////////////////////////////////9xXZhTkA2LywqKCYkIyEfHRwaGBcVFBIRDw4NDAoJCAcGBgUEAwMCAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAy7v//4CAAABDM///7VQAX+f/6BgAACPz/6gAAhdn/////8f////dyEQAAAAAAEYLp//////bx///2vV0AAAAAAADi/80AAAAAAAAAAAAAAHn//zYAAAAAAAAAAAAAAAAAAAAAAAAPDw8PDx7x////////8R4PDw8PDwAAAAAAAAAAABpeYGBgYGBgYGCc//////////+cYGBgYGBgYGBeGgAAAABo//////////////////////////////uTEgAAAAAAAAAAAAAAAAAAJtv///////MsKvL//////90nAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgIDAwQFBgYHCAkKCw0ODxESExUWGBobHR8gIiQmJykrLjVATmF3y///////////////////////////////////////////+tqxm5OLg3x1cGlkYFxZVlNRUE9OTUxMTEtLS0tLS0tLS0tMTExNTk9QUVNWWVxgZGlwdXyDi5Obsdr6///////////////////////////////////////////Ld2FOQDUuKyknJiQiIB8dGxoYFhUTEhEPDg0LCgkIBwYGBQQDAwICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMu7//+AgAAAQy///+1MAAAjv//4OAAA0//+3AAAAPpj////s////sxUAAAAAAAAAE6P5///28v//9WoRAAAAAAAAAPj/sQAAAAAAAAAAAAAAXP//TQAAAAAAAAAAAAAAAAAAAAAAc/Dw8PDw8P7////////+8PDw8PDvcAAAAAAAAABn+//////////////////////////////////////7ZwAAAGj////////////////////////////////tbQQAAAAAAAAAAAAAAAAALOr//////+jn///////rKwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgMDBAUGBgcICQoLDA4PEBITFRYYGRscHiAhIyUnKSotND5NX3W+/v//////////////////////////////////////78qjl4+GgHhya2diXlpWVFJQT05NTEtLSkpJSUlJSEhISElJSUlKSktLTE1OT1BSVFZaXmJna3J4gIaPl6PK7////////////////////////////////////////r51X00+NC0qKSclIyEgHhwbGRgWFRMSEA8ODAsKCQgHBgYFBAMDAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAADLu///gIAAAEMv///pSAAAAkf//2AAAAGb//4QAAAAAAKn///r///9bAAAAAAAAAAAAaO7///P///9jAAAAAAAAAAAA6v+/AAAAAAAAAAAAAABr//9BAAAAAAAAAAAAAAAAAAAAAAC6//////////////////////////+3AAAAAAAAAN3////////////////////////////////////////dAAAAaP//////////////////////////////////wRIAAAAAAAAAAAAAAAAAIdn/////////////2yUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAwMEBQUGBwgJCgsMDg8QERMUFhcZGhwdHyEiJCYoKSwyPEpdcqn6///////////////////////////////////94LebkoqDe3VuaGNfWlhVUlBPTkxMS0pKSUhISEdHR0ZGRkZGRkdHR0hISElKSktMTE5PUFJVWFpfY2hudXuDipKbt+D9///////////////////////////////////6qXJdSjwyLCkoJiQiIR8dHBoZFxYUExEQDw4MCwoJCAcGBQUEAwMCAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAy7v//4CAAAA/K///6UQAAAJD///9RAAAJ2f//UQAAAAAALf//5f///yMAAAAAAAAAAAAm8P///////wAAAAAAAAAAAADH//IHAAAAAAAAAAAAAKb//xsAAAAAAAAAAAAAAAAAAAAAACzg////////////////////////4SoAAAAAAAAA//////////////////////////////////////////8AAABo////////////////////////////////////1AIAAAAAAAAAAAAAAAAAKOj//////////+goAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgIDAwQFBQYHCAkKCwwNDxAREhQVFxgaGx0eICIjJScpKzE6SFltl/X////////////////////////////////10KaWjoZ+d3BrZWBcWVZTUU9NTUtLSklJSEdHRkZFRUVEREREREREREVFRUZGR0dISUlKS0tNTU9RU1ZZXGBla3B3foaOlqbQ9f////////////////////////////////WXbVlIOjErKSclIyIgHh0bGhgXFRQSERAPDQwLCgkIBwYFBQQDAwICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAMu7//+AgAAAPyf//+lAAAACR////jQAAAI///9kJAAAAAAAz///m////CQAAAAAAAAAAAAnx///////XAAAAAAAAAAAAAHz//2cAAAAAAAAAAAAc9v/SAAAAAAAAAAAAAAAAAAAAAAAAABfY/////////////////////9sZAAAAAAAAAAD//////////////////////////////////////////wAAAGj/////////////////////////////////////PQAAAAAAAAAAAAAAAAAAD9P////////SDQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgMDBAUFBgcICQoLDA0ODxESExUWGBkbHB4fISMkJigqLzhDU2WF7v////////////////////////////7mvZuRiYF6c21nYl1ZVlNRT01MTEpJSUhIR0ZGRUREQ0NDQkJCQkJCQkJCQkNDQ0RERUZGR0hISUlKTExNT1FTVlldYmdtc3qBiZGbveb+////////////////////////////7oVlU0M4LyooJiQjIR8eHBsZGBYVExIRDw4NDAsKCQgHBgUFBAMDAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAABrs///gIAAAAMD///pPAAAAkf///48AAABU/f/9OQAAAAAAAH////n///8iAAAAAAAAAAAAKPP///r//9w5AAAAAAAAAAAAG/b/7iYAAAAAAAAABbz//2QAAAAAAAAAAAAAAAAAAAAAAAAAACfg///////////////////jKgAAAAAAAAAAAP//////////////////////////////////////////AAAAaP////////////////////////////////////89AAAAAAAAAAAAAAAAAAAY1////////9kbAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAwMEBQUGBwgJCgsMDQ4PEBITFBYXGRobHR8gIiMlJyktND5MXXTJ/P////////////////////////jVqZWMhH12b2hjXlpWU1FPTUtLSUlISEdGRkVFRENDQkJBQUBAQEA/Pz8/QEBAQEFBQkJDQ0RFRUZGR0hISUlLS01PUVNWWl5jaG92fYSMlanV+P////////////////////////zJdF1MPjQtKSclIyIgHx0bGhkXFhQTEhAPDg0MCwoJCAcGBQUEAwMCAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAs///4CAAAAAc///6TwAAAJL///+PAAAAVPv//4sAAAAAABGX8P//8////2UAAAAAAAAAAABh/P//+////9aXAAAAAAAAAAAAfv//6EQAAAAAABy8///KBQAAAAAAAAAAAAAAAAAAAAAAAAAAABfY////////////////2xkAAAAAAAAAAAAA//////////////////////////////////////////8AAABo////////////////////////////////////1AIAAAAAAAAAAAAAAAAALu3//////////+8xAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgIDAwQEBQYHBwgJCgsMDg8QERMUFRcYGRscHh8hIiQmJysyOUZVZ4nj/v///////////////////+zDm4+Hf3dwamRfW1dTUE5MSkpJSEdHRkZFRUREQ0JCQUBAPz8+Pj4+PT09PT09Pj4+Pj8/QEBBQkJDRERFRUZGR0dISUpKTE5QU1dbX2RqcHd/h4+bw+z////////////////////+44lnVUY5MisnJiQiIR8eHBsZGBcVFBMREA8ODAsKCQgHBwYFBAQDAwICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAFb///IiAAAAAACSzkgAAACS////jwAAAFT7///DCAAAAACFvf///+32////uhQAAAAAAAAAG67///////H///+gXQAAAAAAAAACr////8N5W2ym9v///5dHAAAAAAAAAAAAAAAAAAAAAAAAAAAAACfg/////////////+MqAAAAAAAAAAAAAADd////////////////////////////////////////3QAAAGj//////////////////////////////////8ESAAAAAAAAAAAAAAAAACTd/////////////+AoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgMDBAQFBgYHCAkKCwwNDhAREhMVFhcZGhsdHiAhIyQmKi01P0tbb5no/P///////////////Nyvk4qBenNsZmFcV1NQTkxKSEhHRkZFRUREQ0NCQkFBQD8/Pj49PTw8PDs7Ozs7Ozs7PDw8PT0+Pj8/QEFBQkJDQ0RERUVGRkdISEpMTlBTV1xhZmxzeoGKk6/c/P///////////////OiZb1tLPzUtKiYkIyEgHh0bGhkXFhUTEhEQDg0MCwoJCAcGBgUEBAMDAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAof//bQAAAAAAAAAAAAAAk////48AAABU+///wwwAAAAAAID/////9f/////3hRUAAAAAABOJ9P//////+PL///80AAAAAAAAAAAElP7//////////8qY//9/AAAAAAAAAAAAAAAAAAAAAAAAAAAAABfY///////////cGQAAAAAAAAAAAAAAAGf7//////////////////////////////////////tnAAAAaP///////////////////////////////+1tBAAAAAAAAAAAAAAAAAAt6///////3t3//////+0tAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAwMEBAUGBgcICQoLDA0ODxARExQVFxgZGxwdHyAiIyUnKzE3Qk9fcZLP8/7/////////8smcjYR8dG5nYVxXU09NS0lIRkZFREREQ0NCQkJBQEA/Pz4+PTw8Ozs6Ojo5OTk5OTk5OTk5Ojo6Ozs8PD0+Pj8/QEBBQkJCQ0NERERFRkZISUtNT1NXXGFnbnR8hI2cyfL//////////vPPknFfT0I3MSsnJSMiIB8dHBsZGBcVFBMREA8ODQwLCgkIBwYGBQQEAwMCAgEBAQEAAAAAAAAAAAAAAAAAAAAAAADT//8YAAAAAAAAAAAAAJT///+PAAAAVPv//8MMAAAAAAAADLT//+T////x///wnUUOAA5FnO////j////7+f//tAAAAAAAAAAAAAAAOLP4/////9NkBUf///9/AAAAAAAAAAAAAAAAAAAAAAAAAAAAACXf////////4yoAAAAAAAAAAAAAAAAAABpeYGBgYGBgYGCc//////////+cYGBgYGBgYGBeGgAAAABo//////////////////////////////uTEgAAAAAAAAAAAAAAAAAAI9z//////+8kIe7//////94mAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgICAwQEBQUGBwgJCgoLDQ4PEBESExUWFxgaGxweHyEiJCYpLDI6RFFebYW46ff6/P3837KOhn52b2hiXFdTUE1KSEZERERDQ0JCQkFBQEBAPz8+Pj08PDs7Ojo5OTg4Nzc3Nzc3Nzc3Nzc3ODg5OTo6Ozs8PD0+Pj8/QEBAQUFCQkJDQ0REREZISk1QU1dcYmhvdn6GjrLf/P38+vfpuIVtXlFEOjIsKSYkIiEfHhwbGhgXFhUTEhEQDw4NCwoKCQgHBgUFBAQDAgICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAPP/9QAAAAAAAAAAAACU////jwAAAFT7///DDAAAAAAAAAAAG///9OHq//r/7//54cu9y+H6///u/P////L//90bAAAAAAAAAAAAAAAAAAw3Tz8bAAAAAH////9+AAAAAAAAAAAAAAAPDw8PDw8PDw8LABbY/////9sZAAsPDw8PDw8PDw8AAAAAAAAAAAAAAAAAAGD//////////2AAAAAAAAAAAAAAAAAAAGj///////////////////////////+4KgAAAAAAAAAAAAAAAAAAACrq///////lLgAAKuH//////+wtAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgIDAwQFBQYHCAgJCgsMDQ4PEBITFBUWGBkaGx0eICEiJCYqLTM7RFBbZ3SOpra9r5GDfXdwaGJdV1NPS0hGRUNCQkFBQUBAQD8/Pz4+Pj09PDw7Ozo6OTg4Nzc2NjY1NTU1NDQ0NDU1NTU2NjY3Nzg4OTo6Ozs8PD09Pj4+Pz8/QEBAQUFBQkJDRUZIS09TV11iaHB3fYORr722po50Z1tQRDszLSomJCIhIB4dGxoZGBYVFBMSEA8ODQwLCgkICAcGBQUEAwMCAgIBAQEBAAAAAAAAAAAAAAAAAAAAAAAAyf//IgAAAAAAAAABlf///48AAABU+///wwwAAAAAAAAAAAAAqf//9fj////6///////////e5/n//////P//YQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHf///9/AAAAAAAAAAAAevDw8PDw8PDw8OE3ACbg///hKAA34fDw8PDw8PDw8HkAAAAAAAAAAAAAAAAAYP//////////YAAAAAAAAAAAAAAAAAAAaP/////////////////////////YSwAAAAAAAAAAAAAAAAAAAAAi2///////8DQAAAAAMO7//////94mAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQICAgMDBAQFBgcHCAkKCwwNDg8QERITFBYXGBkbHB0eICEjJCcqLjM6QktVXWVscHJxb2tnYlxXUk5LR0VDQkFAQD8/Pj4+Pj49PT08PDw7Ozo6OTk4ODc3NjY1NTQ0MzMzMzIyMjIyMjMzMzM0NDU1NjY3Nzg4OTk6Ojs7PDw8PT09Pj4+Pj4/P0BAQUJDRUdLTlJXXGJna29xcnBsZV1VS0I6My4qJyQjISAeHRwbGRgXFhQTEhEQDw4NDAsKCQgHBwYFBAQDAwICAgEBAQEAAAAAAAAAAAAAAAAAAAAAAACY//+LAAAAAAAAAZb///+PAAAAVPv//8MMAAAAAAAAAAAAAAAV/////////////+f///////X4/////////6QIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHf///9/AAAAAAAAAAD5//////////////RFABfOzxgARPT/////////////+QAAAAAAAAAAAAAAAABg//////////9gAAAAAAAAAAAAAAAAAABo///////////////////////vcAUAAAAAAAAAAAAAAAAAAAAALOr//////+UuAAAAAAAAK+L//////+wvAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAgICAwMEBAUGBgcICQoKCwwNDg8QERMUFRYXGBobHB0fICEjJSgqLTI3PkVMUldaXFxbWFVRTElGQ0BAPj49PDw8PDw8PDw7Ozs7Ojo6OTk4ODc3NzY2NTQ0MzMyMjIxMTEwMDAwMDAwMDExMTIyMjMzNDQ1NjY3Nzc4ODk5Ojo6Ozs7Ozw8PDw8PDw8PT4+QEBDRklMUVVYW1xcWldSTEU+NzItKiglIyEgHx0cGxoYFxYVFBMREA8ODQwLCgoJCAcGBgUEBAMDAgICAQEBAAAAAAAAAAAAAAAAAAAAAAAAAD7+//1UAAAAAAmd////jwAAAFT7///DDAAAAAAAAAAAAAAAAABl////niv/////+v///+7/////2Cza///PEQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHb///9+AAAAAAAAAPT///////////////U6AAAAADnz///////////////0AAAAAAAAAAAAAAAAAGD//////////2AAAAAAAAAAAAAAAAAAAGj////////////////////8lRQAAAAAAAAAAAAAAAAAAAAAAADd///////wNAAAAAAAAAAAMu///////94AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAgIDAwQEBQUGBwgICQoLDA0ODxAREhMUFRYXGRobHB4fICEjJSYqLDE1OT5DR0lKS0lIR0NBPz08Ozo6Ojo6Ojo6Ojo5OTk5ODg4ODc3NjY2NTU0NDMzMjIxMTAwLy8vLi4uLi4uLi4uLi8vLzAwMTEyMjMzNDQ1NTY2Njc3ODg4ODk5OTk6Ojo6Ojo6Ojo6Ozw9P0FDR0hJS0pJR0M+OTUxLComJSMhIB8eHBsaGRcWFRQTEhEQDw4NDAsKCQgIBwYFBQQEAwMCAgEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAJf///+qWz9v2f///48AAABU+///wwwAAAAAAAAAAAAAAAAAAARfXyQPACQk////////6v//kSQZABokX44AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH3///AaAAAAAAAA8P////////////////VxBwhy9v////////////////AAAAAAAAAAAAAAAAAAYP//////////YAAAAAAAAAAAAAAAAAAAaP//////////////////uywAAAAAAAAAAAAAAAAAAAAAAAAAAJv/////5i8AAAAAAAAAAAAALeP/////mwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQECAgMDBAQFBQYHBwgJCgsLDA0ODxAREhMUFhcYGRobHB4fICEjJCYpKy0xNDc5Oz09PT07Ojk3ODc4Nzc3Nzc3Nzc3Nzc3NzY2NjU1NTQ0NDMzMjIxMTEwMC8vLi4tLS0sLCwsLCwsLCwsLS0tLi4vLzAwMTExMjIzMzQ0NDU1NTY2Njc3Nzc3Nzc3Nzc3Nzc4Nzg3OTo7PT09PTs5NzQxLSspJiQjISAfHhwbGhkYFxYUExIREA8ODQwLCwoJCAcHBgUFBAQDAwICAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAADc////////////6GAAAAVPv//8MMAAAAAAAAAAAAAAAAAAAAAAQEAAAAAACO///////g//99AAAAAAAEDQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHbwNwAAAAAAAADw///////////////////w8P//////////////////8AAAAAAAAAAAAAAAAABg//////////9gAAAAAAAAAAAAAAAAAABo////////////////2k0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJ3///M1AAAAAAAAAAAAAAAAMu7//6IAAAAAAAAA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AAAAAAAAAAAAAAAAAAAAAAAAAABhmQAAAAAAAACo/////////////////////////////////////6cAAAAAAAAACY3/////////////////////jQoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgMDAwQEBAUFBgYHBwgICQkKCwsMDA0ODg8QEBESEhMUFBUWFxcYGRkaGhsbHBwcHB0dHR0dHR0dHR0dHR0dHRwcHBwcGxsbGhoaGRkZGBgYFxcXFhYWFRUVFRQUFBQUFBQUFBQUFBUVFRUWFhYXFxcYGBgZGRkaGhobGxscHBwcHB0dHR0dHR0dHR0dHR0dHRwcHBwbGxoaGRkYFxcWFRQUExISERAQDw4ODQwMCwsKCQkICAcHBgYFBQQEBAMDAwICAgEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAATf7/nAAAAAAAAKr/////////////////////////////////////qgAAAAAAAAei////////////////////////owYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAgICAgMDAwQEBQUFBgYHBwgICQkKCgsMDA0NDg8PEBEREhMTFBUVFhYXGBgZGRkaGhobGxsbGxsbGxsbGxsbGxsbGhoaGhoZGRkYGBgXFxcWFhYVFRUUFBQTExMTExISEhISEhISEhITExMTExQUFBUVFRYWFhcXFxgYGBkZGRoaGhoaGxsbGxsbGxsbGxsbGxsbGxoaGhkZGRgYFxYWFRUUExMSEREQDw8ODQ0MDAsKCgkJCAgHBwYGBQUFBAQDAwMCAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAE39////mQAAAAAAqv////////////////////////////////////+qAAAAAAAAkf////////////66qOf/////////jwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAgICAwMDBAQEBQUGBgYHBwgICQkKCgsMDA0NDg4PEBARERITExQVFRYWFxcXGBgYGRkZGRkZGhoaGhkZGRkZGRkZGBgYGBcXFxcWFhYVFRUUFBQTExMSEhIRERERERAQEBAQEBAQERERERESEhITExMUFBQVFRUWFhYXFxcXGBgYGBkZGRkZGRkZGhoaGhkZGRkZGRgYGBcXFxYWFRUUExMSEREQEA8ODg0NDAwLCgoJCQgIBwcGBgYFBQQEBAMDAwICAgEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABM+v//////nAAAAACq/////////////////////////////////////6oAAAAAAEn/////////////jAUATOf/////////SQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQECAgICAwMDBAQEBQUGBgYHBwgICQkKCgsLDAwNDQ4PDxAQERESExMUFBUVFhYWFxcXFxcYGBgYGBgYGBgXFxcXFxcWFhYWFRUVFRQUFBMTExISEhIREREQEBAQDw8PDw8PDw8PDw8PDw8QEBAQEREREhISEhMTExQUFBUVFRUWFhYWFxcXFxcXGBgYGBgYGBgYFxcXFxcWFhYVFRQUExMSEREQEA8PDg0NDAwLCwoKCQkICAcHBgYGBQUEBAQDAwMCAgICAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAATv3/////////ngAAAKr////////////isN//////4LTh////////////qgAAAAAT2f////////////4VAAAAov/////////YEwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQICAgIDAwMEBAQFBQUGBgcHBwgICQkKCgsLDAwNDQ4ODw8QEBEREhITExQUFBUVFRUWFhYWFhYWFhYWFhYWFRUVFRUUFBQUExMTExISEhERERAQEBAPDw8ODg4ODg0NDQ0NDQ0NDQ0ODg4ODg8PDxAQEBARERESEhITExMTFBQUFBUVFRUVFhYWFhYWFhYWFhYWFhUVFRUUFBQTExISEREQEA8PDg4NDQwMCwsKCgkJCAgHBwcGBgUFBQQEBAMDAwICAgIBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEz6//////////9tAAAAqv/////////HWneOdlpEVF6Mj2VBu/////////+qAAAAAmX//////////////2oAACra//////////9kAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQICAgIDAwMEBAQFBQUGBgYHBwgICQkJCgoLCwwMDQ0ODg8PEBARERISEhMTExMUFBQUFBQUFBQUFBQUFBQUExMTExMSEhISERERERAQEA8PDw8ODg4NDQ0NDAwMDAwMDAwMDAwMDAwMDA0NDQ0ODg4PDw8PEBAQERERERISEhITExMTExQUFBQUFBQUFBQUFBQUFBQTExMTEhISEREQEA8PDg4NDQwMCwsKCgkJCQgIBwcGBgYFBQUEBAQDAwMCAgICAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABN/f//////////YgAAAACq////////lBc1AgAAAAAAAAAAEU4Ugv///////6oAAAALvv//////////////85yJ1f///////////70KAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAgICAgMDAwMEBAQFBQUGBgYHBwgICAkJCgoKCwsMDA0NDg4PDw8QEBERERESEhISEhMTExMTExMTEhISEhISEhEREREREBAQDw8PDw4ODg4NDQ0MDAwMCwsLCwsKCgoKCgoKCgoKCwsLCwsMDAwMDQ0NDg4ODg8PDw8QEBARERERERISEhISEhITExMTExMTExISEhISERERERAQDw8PDg4NDQwMCwsKCgoJCQgICAcHBgYGBQUFBAQEAwMDAwICAgIBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAATPr//////////14AAAAAAKr///////kXAAAAAAAAAAAAAAAAAAAM8P//////qgAAADL6////////////////////////////////+jIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAgICAgMDAwMEBAQFBQUGBgYHBwcICAkJCQoKCwsLDAwNDQ0ODg8PDxAQEBAREREREREREREREREREREQEBAQEBAPDw8PDg4ODg0NDQ0MDAwMCwsLCgoKCgoJCQkJCQkJCQkJCQkJCQoKCgoKCwsLDAwMDA0NDQ0ODg4ODw8PDxAQEBAQEBERERERERERERERERERERAQEBAPDw8ODg0NDQwMCwsLCgoJCQkICAcHBwYGBgUFBQQEBAMDAwMCAgICAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAE39//////////9iAAAAAAAAqv//////pQAAAAAAAAAAAAAAAAAAAACR//////+qAAAAYf///////////8+CWlSM8f//////////////YQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQECAgICAgMDAwMEBAQFBQUGBgYHBwcICAgJCQkKCgoLCwwMDA0NDQ4ODg8PDw8PDw8QEBAQEBAPDw8PDw8PDw4ODg4ODQ0NDQwMDAwLCwsLCgoKCgkJCQkJCAgICAgICAgICAgICAgICAkJCQkJCgoKCgsLCwsMDAwMDQ0NDQ4ODg4ODw8PDw8PDw8QEBAQEBAPDw8PDw8PDg4ODQ0NDAwMCwsKCgoJCQkICAgHBwcGBgYFBQUEBAQDAwMDAgICAgIBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABN+v//////////XgAAAAAAAACq//////9MAAAAAAAAAAAAAAAAAAAAADf//////6oAAACE///////////zYBUAAAVl//////////////+DAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQECAgICAgMDAwMEBAQFBQUFBgYGBwcHCAgICQkJCgoKCwsLDAwMDQ0NDQ0ODg4ODg4ODg4ODg4ODg4ODQ0NDQ0NDAwMDAwLCwsLCgoKCgkJCQkICAgICAcHBwcHBwcHBwcHBwcHBwcHBwgICAgICQkJCQoKCgoLCwsLDAwMDAwNDQ0NDQ0ODg4ODg4ODg4ODg4ODg4ODQ0NDQ0MDAwLCwsKCgoJCQkICAgHBwcGBgYFBQUFBAQEAwMDAwICAgICAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAaz4AAAAAAAAAAAAATf7//////////2EAAAAAAAAAAKr/////+AwAAAAJb2ECAAACYG8JAAAAAun/////qgAAAJT///////////Tk5FIAACX2/////////////5QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQICAgICAgMDAwMEBAQEBQUFBQYGBgcHBwgICAgJCQkKCgoLCwsLDAwMDAwNDQ0NDQ0NDQ0NDQ0MDAwMDAwMCwsLCwsKCgoKCgkJCQkICAgICAcHBwcGBgYGBgYGBgYGBgYGBgYGBgYGBgcHBwcICAgICAkJCQkKCgoKCgsLCwsLDAwMDAwMDA0NDQ0NDQ0NDQ0NDQwMDAwMCwsLCwoKCgkJCQgICAgHBwcGBgYFBQUFBAQEBAMDAwMCAgICAgIBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHD/5yYAAAAAAAAAAEz6//////////9eAAAAAAAAAAAAqv////+6AAAAAJb//20AAG7//5UAAAAApf////+qAAAAlP//////////////XQAAOv7/////////////lAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQICAgICAgMDAwMEBAQEBQUFBQYGBgYHBwcHCAgICQkJCQoKCgoLCwsLCwsLCwsMDAsLCwsLCwsLCwsLCgoKCgoKCQkJCQkICAgICAcHBwcGBgYGBgYFBQUFBQUFBQUFBQUFBQUFBQUGBgYGBgYHBwcHCAgICAgJCQkJCQoKCgoKCgsLCwsLCwsLCwsLDAwLCwsLCwsLCwsKCgoKCQkJCQgICAcHBwcGBgYGBQUFBQQEBAQDAwMDAgICAgICAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABt////7CwAAAAAAABN/f//////////YgAAAAAAAAAAAACq/////4MAAAAAvf//kwAAlf//uwAAAABt/////6oAAACE//////////////UvAAFs//////////////+DAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAQICAgICAgMDAwMDBAQEBAUFBQUFBgYGBgcHBwcICAgICQkJCQoKCgoKCgoKCgoKCgoKCgoKCgoKCgkJCQkJCQgICAgIBwcHBwcHBgYGBgYFBQUFBQQEBAQEBAQEBAQEBAQEBAQEBAUFBQUFBgYGBgYHBwcHBwcICAgICAkJCQkJCQoKCgoKCgoKCgoKCgoKCgoKCgoKCgkJCQkICAgIBwcHBwYGBgYFBQUFBQQEBAQDAwMDAwICAgICAgEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAcP//////3SYAAAAATPr//////////14AAAAAAAAAAAAAAKr/////XAAAAABD6tsnAAAp3OpBAAAAAEX/////qgAAAGH/////////////vxIACa///////////////2EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAQICAgICAgMDAwMDBAQEBAQFBQUFBQYGBgYGBwcHBwgICAgICQkJCQkJCQkJCQkJCQkJCQkJCQkICAgICAgIBwcHBwcGBgYGBgYFBQUFBQUEBAQEBAQDAwMDAwMDAwMDAwMDAwQEBAQEBAUFBQUFBQYGBgYGBgcHBwcHCAgICAgICAkJCQkJCQkJCQkJCQkJCQkJCQkJCAgICAgHBwcHBgYGBgYFBQUFBQQEBAQEAwMDAwMCAgICAgIBAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHr/////////7CwAAEz8//////////9iAAAAAAAAAAAAAAAAqv////9HAAADAAAAAAAAAAAAAAAACAAAL/////+qAAAAMvr///////////+GBQAd6f/////////////6MQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQICAgICAgIDAwMDAwQEBAQEBAUFBQUFBgYGBgYHBwcHBwcICAgICAgICAgICAgICAgICAgIBwcHBwcHBwcGBgYGBgYFBQUFBQUEBAQEBAQDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMEBAQEBAQFBQUFBQUGBgYGBgYHBwcHBwcHBwgICAgICAgICAgICAgICAgICAgHBwcHBwcGBgYGBgUFBQUFBAQEBAQEAwMDAwMCAgICAgICAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAl///////////3Bo8+v//////////XQAAAAAAAAAAAAAAAACq/////0cAAA54YBEAAAAAAAAAOmALAAAz/////6oAAAALvv///////////0YAAFf//////////////70KAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQICAgICAgIDAwMDAwMDBAQEBAQEBQUFBQUFBgYGBgYGBwcHBwcHBwcHBwcHBwcHBwcHBwcHBgYGBgYGBgYFBQUFBQUEBAQEBAQEAwMDAwMDAwMCAgICAgICAgICAgICAgICAwMDAwMDAwMEBAQEBAQEBQUFBQUFBgYGBgYGBgYHBwcHBwcHBwcHBwcHBwcHBwcHBwcGBgYGBgYFBQUFBQUEBAQEBAQDAwMDAwMDAgICAgICAgEBAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAkf//////////6PP//////////2AAAAAAAAAAAAAAAAAAAKr/////4SsAAAJW3r6LbmZym7Q6AAAAPub/////qgAAAAJl///////////uHwAAgP///P//////////YwIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQECAgICAgICAwMDAwMDAwMEBAQEBAQFBQUFBQUFBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBQUFBQUFBQUEBAQEBAQEBAMDAwMDAwMCAgICAgICAgICAgICAgICAgICAgICAgICAgMDAwMDAwMEBAQEBAQEBAUFBQUFBQUFBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBQUFBQUFBQQEBAQEBAMDAwMDAwMDAgICAgICAgEBAQEBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAi/////////////////////9eAAAAAAAAAAAAAAAAAAAAqv//////+po6Ckj8/////////VAmVrb///////+qAAAAABPY/////////+8dAAAxk6Xu/////////9cSAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQECAgICAgICAgIDAwMDAwMDAwQEBAQEBAQEBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQQEBAQEBAQEBAMDAwMDAwMDAgICAgICAgICAgEBAQEBAQEBAQEBAQEBAgICAgICAgICAgMDAwMDAwMDBAQEBAQEBAQEBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQUFBQQEBAQEBAQEAwMDAwMDAwMCAgICAgICAgIBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAjv//////////////////YgAAAAAAAAAAAAAAAAAAAACq/////////////v///////////////////////6oAAAAAAEn//////////5UaAAAFc/f/////////RwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQEBAQEBAgICAgICAgICAgMDAwMDAwMDAwQEBAQEBAQEBAQEBQUFBQUFBQUFBQQEBAQEBAQEBAQEBAQEAwMDAwMDAwMDAwICAgICAgICAgIBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAgICAgICAgICAgMDAwMDAwMDAwMEBAQEBAQEBAQEBAQEBAUFBQUFBQUFBQUEBAQEBAQEBAQEBAMDAwMDAwMDAwICAgICAgICAgIBAQEBAQEBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAi////////////////14AAAAAAAAAAAAAAAAAAAAAAKr/////////////////////////////////////qgAAAAAAAJD//////////8ytssL0/////////44AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQECAgICAgICAgICAgMDAwMDAwMDAwMDBAQEBAQEBAQEBAQEBAQEBAQEBAQEAwMDAwMDAwMDAwMDAwICAgICAgICAgICAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAgICAgICAgICAgIDAwMDAwMDAwMDAwMDBAQEBAQEBAQEBAQEBAQEBAQEBAQEAwMDAwMDAwMDAwMCAgICAgICAgICAgEBAQEBAQEBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAjv////////////9iAAAAAAAAAAAAAAAAAAAAAAAAqv////////////////////////////////////+qAAAAAAAABqH///////////////////////+iBgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQEBAQICAgICAgICAgICAgIDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMCAgICAgICAgICAgICAgEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAgICAgICAgICAgICAgIDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMCAgICAgICAgICAgICAQEBAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAi///////////XgAAAAAAAAAAAAAAAAAAAAAAAACq/////////////////////////////////////6oAAAAAAAAACYz/////////////////////jAkAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQEBAQEBAQICAgICAgICAgICAgICAgIDAwMDAwMDAwMDAwMDAwMDAwICAgICAgICAgICAgICAgICAgEBAQEBAQEBAQEBAQEBAQEBAQAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQEBAQEBAQICAgICAgICAgICAgICAgICAgMDAwMDAwMDAwMDAwMDAwMDAgICAgICAgICAgICAgICAgEBAQEBAQEBAQEBAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAjv///////2IAAAAAAAAAAAAAAAAAAAAAAAAAAI7///////////////////////////rR////////qgAAAAAAAAAABE/U////////////////004EAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAQEBAQEBAQEBAQEBAQECAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAQEBAQEBAQEBAQEBAQEBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQEBAQEBAQEBAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgEBAQEBAQEBAQEBAQEBAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAi/////9eAAAAAAAAAAAAAAAAAAAAAAAAAAAAOv3//////////////////////////0qy//////+qAAAAAAAAAAAAABlkt/f////////4t2MZAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQECAgICAgICAgICAgICAgICAgICAgICAgIBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQECAgICAgICAgICAgICAgICAgICAgICAgIBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAkf//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYfH/////////////////////////jAOR/////6oAAAAAAAAAAAAAAAAOM2CDlZSDXzIOAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAlHQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACTVEREREREREREREREREREREREQzAABt/P//qgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAArGQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABH8f+qAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAt4aoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAbegAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"

return Phobia
end)()

local win = Phobia.new({
	Name = "phobia",
	Title = "phobia.re",
	Author = "penablox",
	ToggleKey = Enum.KeyCode.RightShift,
	Blur = 16,
	ReplaceExisting = true,
	Animations = true,
})
if getgenv then
	getgenv().Phobia = Phobia
end

local rage = win:Category("Rage", "Combat")
local visuals = win:Category("Visuals", "Visual")
local misc = win:Category("Misc", "Util")

local aim = rage:Module({
	Name = "Аимбот",
	Description = "Автоматическая наводка на игроков",
	Icon = "Play",
	Callback = function(enabled)
		win:Notify(enabled and "Аимбот включён" or "Аимбот выключен", enabled and "Success" or "Info")
		if type(rage) == "table" and type(rage.force_target) == "function" then
			pcall(rage.force_target, enabled)
		end
	end,
})

aim:Section("Основное")

local fov = aim:Slider({
	Name = "Радиус",
	Min = 0, Max = 180, Default = 30, Step = 1,
	Callback = function(v)
		if type(rage) == "table" and type(rage.set_fov) == "function" then
			pcall(rage.set_fov, v)
		end
	end,
})

aim:Switch({
	Name = "Игнорировать стены",
	Default = true,
	Callback = function(v) end,
})

local priority = aim:Dropdown({
	Name = "Приоритет",
	Options = { "Голова", "Тело", "Ближайший" },
	Default = "Голова",
	Callback = function(v) end,
})

aim:Input({
	Name = "Тег в чат",
	Placeholder = "Введите текст...",
	Default = "phobia on top",
	Callback = function(v)
		if type(clantag) == "table" and type(clantag.set) == "function" then
			pcall(clantag.set, v)
		end
	end,
})

local shootKey = aim:Keybind({
	Name = "Клавиша атаки",
	Default = Enum.KeyCode.E,
})

aim:Section("Цвет подсветки")

aim:ColorPicker({
	Name = "Цвет триггера",
	Default = Color3.fromRGB(84, 51, 255),
	Callback = function(color, ctrl, opacity) end,
})

aim:Button({
	Name = "Сбросить настройки аимбота",
	Icon = "Trash",
	Callback = function()
		fov:Set(30)
		priority:Set("Голова")
		win:Notify("Настройки аимбота сброшены", "Info")
	end,
})

local esp = visuals:Module({
	Name = "Визуалы игроков",
	Description = "Подсветка и информация об игроках",
	Icon = "Player",
	Callback = function(v)
		if type(chams) == "table" and type(chams.enable) == "function" then
			pcall(chams.enable, v)
		end
	end,
})

esp:Section("Оформление")

local chamsMode = esp:Dropdown({
	Name = "Режим",
	Options = { "Плоский", "Объёмный", "Пузырь" },
	Default = "Плоский",
	Callback = function(v)
		if type(chams) == "table" and type(chams.set_mode) == "function" then
			pcall(chams.set_mode, v)
		end
	end,
})

local chamsColor = esp:ColorPicker({
	Name = "Цвет чамсов",
	Default = Color3.fromRGB(0, 255, 200),
})

esp:Switch({
	Name = "Показывать только когда аимбот активен",
	Default = false,
	Callback = function(v)
		chamsMode:SetVisible(not v)
		chamsColor:SetVisible(not v)
	end,
})

local uiMod = misc:Module({
	Name = "Интерфейс",
	Description = "Элементы поверх игры",
	Icon = "Gear",
})

uiMod:Section("HUD")

uiMod:Switch({
	Name = "Показывать HUD",
	Default = true,
	Callback = function(v)
		if hud then
			hud:SetVisible(v)
		end
	end,
})

uiMod:Button({
	Name = "Тестовое уведомление",
	Icon = "Success",
	Callback = function()
		win:Notify("Уведомление работает", "Success")
	end,
})

local hud = win:HUD({
	Title = "PHOBIA",
	Name = "penablox",
	UID = 1,
})

hud:SetKeybinds({
	{ Name = "Аимбот", Key = shootKey.Key },
	{ Name = "Двойной прыжок", Key = Enum.KeyCode.F },
})

local CONFIG_KEY = "phobia/config"

local function saveConfig()
	if type(database) ~= "table" then
		return
	end
	local ok = database.write(CONFIG_KEY, win:Export())
	if ok and database.flush then
		database.flush()
	end
end

if type(database) == "table" then
	local stored = database.read(CONFIG_KEY)
	if type(stored) == "string" and #stored > 2 then
		local ok, err = win:Import(stored)
		if ok then
			task.defer(function()
				win:Notify("Конфиг загружен", "Success")
			end)
		end
	end
end

if type(client) == "table" and type(client.set_event_callback) == "function" then
	client.set_event_callback("shutdown", function()
		saveConfig()
	end)
end

task.defer(function()
	win:Notify("Phobia готов — RightShift открывает меню", "Info")
end)

while win ~= nil and win._dead ~= true do
	task.wait(2)
end
return win

end)

if not OK then
	local message = "[Phobia] Ошибка запуска: " .. tostring(RESULT)
	print(message)
	pcall(function()
		local Players = game:GetService("Players")
		local gui = Instance.new("ScreenGui")
		gui.Name = "PhobiaError"
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 999999
		local mounted = pcall(function()
			gui.Parent = game:GetService("CoreGui")
		end)
		if not (mounted and gui.Parent ~= nil) then
			local lp = Players.LocalPlayer
			local pg = lp and lp:FindFirstChild("PlayerGui")
			if pg ~= nil then
				gui.Parent = pg
			end
		end
		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromOffset(620, 170)
		frame.Position = UDim2.new(0.5, -310, 0, 12)
		frame.BackgroundColor3 = Color3.fromRGB(28, 8, 10)
		frame.BorderSizePixel = 0
		frame.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = frame
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -20, 1, -14)
		label.Position = UDim2.fromOffset(10, 7)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.fromRGB(255, 128, 128)
		label.TextWrapped = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextYAlignment = Enum.TextYAlignment.Top
		label.TextSize = 13
		label.Font = Enum.Font.Code
		label.Text = message
		label.Parent = frame
		task.spawn(function()
			task.wait(20)
			gui:Destroy()
		end)
	end)
	return
end
return RESULT
