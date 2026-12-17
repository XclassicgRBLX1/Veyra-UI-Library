--!strict
-- Theme: color palettes plus a manager that re-skins live UI when the theme changes.

local Signal = require(script.Parent.Signal)

local Theme = {}
Theme.__index = Theme

export type Palette = {
	Background: Color3,
	Surface: Color3,
	SurfaceHover: Color3,
	Elevated: Color3,
	Accent: Color3,
	AccentText: Color3,
	Text: Color3,
	TextMuted: Color3,
	Stroke: Color3,
	Success: Color3,
	Warning: Color3,
	Danger: Color3,
}

-- Any subset of a palette. Missing colors fall back to the Dark preset.
export type PartialPalette = {
	Background: Color3?,
	Surface: Color3?,
	SurfaceHover: Color3?,
	Elevated: Color3?,
	Accent: Color3?,
	AccentText: Color3?,
	Text: Color3?,
	TextMuted: Color3?,
	Stroke: Color3?,
	Success: Color3?,
	Warning: Color3?,
	Danger: Color3?,
}

export type ThemeManager = {
	Changed: Signal.Signal,
	Get: (self: ThemeManager) -> Palette,
	GetName: (self: ThemeManager) -> string,
	Set: (self: ThemeManager, theme: string | PartialPalette) -> (),
	Bind: (self: ThemeManager, instance: Instance, properties: { [string]: string }) -> (),
	Destroy: (self: ThemeManager) -> (),
}

Theme.Presets = {
	Dark = {
		Background = Color3.fromRGB(18, 18, 22),
		Surface = Color3.fromRGB(28, 28, 34),
		SurfaceHover = Color3.fromRGB(38, 38, 46),
		Elevated = Color3.fromRGB(44, 44, 54),
		Accent = Color3.fromRGB(124, 92, 255),
		AccentText = Color3.fromRGB(255, 255, 255),
		Text = Color3.fromRGB(240, 240, 246),
		TextMuted = Color3.fromRGB(150, 150, 165),
		Stroke = Color3.fromRGB(52, 52, 64),
		Success = Color3.fromRGB(72, 199, 142),
		Warning = Color3.fromRGB(250, 189, 70),
		Danger = Color3.fromRGB(240, 82, 98),
	},
	Light = {
		Background = Color3.fromRGB(246, 246, 250),
		Surface = Color3.fromRGB(255, 255, 255),
		SurfaceHover = Color3.fromRGB(238, 238, 245),
		Elevated = Color3.fromRGB(228, 228, 238),
		Accent = Color3.fromRGB(98, 70, 234),
		AccentText = Color3.fromRGB(255, 255, 255),
		Text = Color3.fromRGB(24, 24, 32),
		TextMuted = Color3.fromRGB(110, 110, 128),
		Stroke = Color3.fromRGB(218, 218, 230),
		Success = Color3.fromRGB(28, 158, 104),
		Warning = Color3.fromRGB(214, 140, 10),
		Danger = Color3.fromRGB(214, 48, 70),
	},
	Ocean = {
		Background = Color3.fromRGB(10, 20, 30),
		Surface = Color3.fromRGB(16, 32, 46),
		SurfaceHover = Color3.fromRGB(24, 46, 64),
		Elevated = Color3.fromRGB(30, 58, 80),
		Accent = Color3.fromRGB(0, 190, 220),
		AccentText = Color3.fromRGB(4, 20, 28),
		Text = Color3.fromRGB(232, 246, 252),
		TextMuted = Color3.fromRGB(138, 170, 186),
		Stroke = Color3.fromRGB(34, 64, 86),
		Success = Color3.fromRGB(80, 214, 160),
		Warning = Color3.fromRGB(250, 196, 84),
		Danger = Color3.fromRGB(244, 98, 112),
	},
	Rose = {
		Background = Color3.fromRGB(24, 16, 20),
		Surface = Color3.fromRGB(36, 24, 30),
		SurfaceHover = Color3.fromRGB(50, 34, 42),
		Elevated = Color3.fromRGB(62, 42, 52),
		Accent = Color3.fromRGB(255, 94, 138),
		AccentText = Color3.fromRGB(255, 255, 255),
		Text = Color3.fromRGB(252, 238, 244),
		TextMuted = Color3.fromRGB(176, 148, 160),
		Stroke = Color3.fromRGB(70, 48, 58),
		Success = Color3.fromRGB(86, 208, 154),
		Warning = Color3.fromRGB(250, 192, 80),
		Danger = Color3.fromRGB(255, 120, 120),
	},
} :: { [string]: Palette }

function Theme.new(initial: (string | PartialPalette)?): ThemeManager
	local self = setmetatable({
		Changed = Signal.new(),
		_name = "Dark",
		_palette = Theme.Presets.Dark,
		_bindings = {} :: { [Instance]: { [string]: string } },
		_connections = {} :: { [Instance]: RBXScriptConnection },
	}, Theme)
	local manager = (self :: any) :: ThemeManager
	if initial ~= nil then
		manager:Set(initial)
	end
	return manager
end

function Theme.Get(self: any): Palette
	return self._palette
end

function Theme.GetName(self: any): string
	return self._name
end

local function applyBinding(instance: Instance, properties: { [string]: string }, palette: Palette)
	for property, token in properties do
		local paletteAny: any = palette
		local target: any = instance
		local value = paletteAny[token]
		if value ~= nil then
			target[property] = value
		end
	end
end

-- Accepts a preset name ("Dark", "Light", "Ocean", "Rose") or a full/partial palette table.
-- A partial table is layered over the Dark preset, so you only override what you want.
function Theme.Set(self: any, theme: string | PartialPalette)
	if type(theme) == "string" then
		local preset = Theme.Presets[theme]
		if not preset then
			warn(`[Veyra] Unknown theme "{theme}". Available: Dark, Light, Ocean, Rose.`)
			return
		end
		self._name = theme
		self._palette = preset
	else
		local merged = table.clone(Theme.Presets.Dark :: any)
		for key, value in theme :: any do
			merged[key] = value
		end
		self._name = "Custom"
		self._palette = merged :: Palette
	end

	for instance, properties in self._bindings do
		applyBinding(instance, properties, self._palette)
	end
	self.Changed:Fire(self._palette)
end

-- Bind instance properties to palette tokens: `theme:Bind(frame, { BackgroundColor3 = "Surface" })`.
-- Applies immediately, re-applies on every theme change, and unbinds when the instance is destroyed.
function Theme.Bind(self: any, instance: Instance, properties: { [string]: string })
	local existing = self._bindings[instance]
	if existing then
		for property, token in properties do
			existing[property] = token
		end
	else
		self._bindings[instance] = table.clone(properties)
		self._connections[instance] = instance.Destroying:Connect(function()
			self._bindings[instance] = nil
			local connection = self._connections[instance]
			if connection then
				connection:Disconnect()
				self._connections[instance] = nil
			end
		end)
	end
	applyBinding(instance, properties, self._palette)
end

function Theme.Destroy(self: any)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	table.clear(self._bindings)
	self.Changed:Destroy()
end

return Theme
