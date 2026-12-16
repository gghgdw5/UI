--[[
	Phobia UI — пример использования (порт Celestial 1:1)
	~ penablox RECODE Lua API ~

	Библиотека — это модуль: сама по себе она меню НЕ показывает.
	Меню появляется после вызова Phobia.new(...). Если окно скрыто —
	RightShift (ToggleKey) показывает его снова.

	Скрипт собирает HvH-меню (Rage / Visuals / Misc), показывает все
	типы контролов, HUD, нотификации и автосохранение конфига.

	Все обращения к cheat-API обёрнуты в проверки доступности,
	поэтому пример работает и там, где этих глобалов нет —
	просто интерфейс будет без привязок.
]]

--========================================================================================
--  1. Загрузка библиотеки
--========================================================================================

-- Если библиотека уже загружена этим же инжектом — переиспользуем её.
local Phobia = (type(getgenv) == "function" and getgenv().Phobia)
	or (type(_G) == "table" and _G.Phobia)
	or nil

if not Phobia then
	-- Тянем библиотеку с GitHub: сначала HttpGet (§18 движка), затем HttpService:GetAsync.
	local URL = "https://raw.githubusercontent.com/gghgdw5/UI/arena/22825e17-ui/Phobia.lua"
	local ok, lib = pcall(function()
		return loadstring(game:HttpGet(URL))()
	end)
	if not (ok and lib) then
		ok, lib = pcall(function()
			return loadstring(game:GetService("HttpService"):GetAsync(URL))()
		end)
	end
	if ok and lib then
		Phobia = lib
	end
end

if not Phobia then
	error("[Phobia] Не удалось загрузить библиотеку — подключите Phobia.lua рядом со скриптом", 2)
end

--========================================================================================
--  2. Окно
--========================================================================================

local win = Phobia.new({
	Name = "phobia",             -- имя ScreenGui (для ReplaceExisting)
	Title = "phobia.re",         -- текст у логотипа
	Author = "penablox",         -- подпись автора в профилях
	ToggleKey = Enum.KeyCode.RightShift, -- клавиша показать/скрыть
	Blur = 16,                   -- сила размытия фона (0..32)
	ReplaceExisting = true,      -- убрать окно прошлой загрузки с тем же именем
	Animations = true,           -- анимации открытия/закрытия
})
if getgenv then
	getgenv().Phobia = Phobia
end

--========================================================================================
--  3. Категории (страницы в сайдбаре)
--========================================================================================

local rage = win:Category("Rage", "Combat")
local visuals = win:Category("Visuals", "Visual")
local misc = win:Category("Misc", "Util")

--========================================================================================
--  4. Rage: полноценный модуль со всеми типами контролов
--========================================================================================

local aim = rage:Module({
	Name = "Аимбот",
	Description = "Автоматическая наводка на игроков",
	Icon = "Play",
	Callback = function(enabled)
		win:Notify(enabled and "Аимбот включён" or "Аимбот выключен", enabled and "Success" or "Info")
		if type(rage) == "table" and type(rage.force_target) == "function" then
			-- пример привязки к cheat-API движка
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

--========================================================================================
--  5. Visuals: модуль с зависимостями (ShowWhen)
--========================================================================================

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
		-- контролы можно скрывать/показывать в зависимости от других значений
		chamsMode:SetVisible(not v)
		chamsColor:SetVisible(not v)
	end,
})

--========================================================================================
--  6. Misc: HUD, звуки и проигрывание лога
--========================================================================================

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

--========================================================================================
--  7. HUD (ватермарк + кейбинды + статистика)
--========================================================================================

local hud = win:HUD({
	Title = "PHOBIA",
	Name = "penablox",
	UID = 1,
})

hud:SetKeybinds({
	{ Name = "Аимбот", Key = shootKey.Key },
	{ Name = "Двойной прыжок", Key = Enum.KeyCode.F },
})

--========================================================================================
--  8. Конфиг: автосохранение и восстановление
--========================================================================================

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

return win
