--!strict
-- Veyra demo: every control in one window.
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts (the demo Rojo project does this for you).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Veyra = require(ReplicatedStorage:WaitForChild("Veyra"))

local window = Veyra.CreateWindow({
	Title = "Veyra",
	Subtitle = "UI library demo",
	Theme = "Dark",
	ToggleKey = Enum.KeyCode.RightShift, -- hide / show the window
})

-- Controls ----------------------------------------------------------------------------------------

local controls = window:AddTab("Controls")

local actions = controls:AddSection("Actions")
actions:AddButton({
	Text = "Show a notification",
	Callback = function()
		window:Notify({
			Title = "Hello from Veyra",
			Content = "Notifications stack, fade and can be clicked away.",
			Type = "Success",
		})
	end,
})
actions:AddButton({
	Text = "Danger button",
	Style = "Danger",
	Callback = function()
		window:Notify({ Title = "Careful!", Content = "That one was red for a reason.", Type = "Warning" })
	end,
})
actions:AddButton({ Text = "Secondary button", Style = "Secondary" })

local settings = controls:AddSection("Settings")
settings:AddToggle({
	Text = "Enable feature",
	Description = "Toggles carry an optional description line.",
	Default = false,
	Flag = "FeatureEnabled",
	Callback = function(value)
		print("Feature enabled:", value)
	end,
})
settings:AddSlider({
	Text = "Speed",
	Min = 0,
	Max = 100,
	Default = 50,
	Increment = 1,
	Suffix = "%",
	Flag = "Speed",
	Callback = function(value)
		print("Speed:", value)
	end,
})
settings:AddSlider({
	Text = "Opacity",
	Min = 0,
	Max = 1,
	Default = 0.5,
	Increment = 0.05,
	Flag = "Opacity",
})

local inputs = controls:AddSection("Inputs")
inputs:AddDropdown({
	Text = "Mode",
	Options = { "Easy", "Normal", "Hard" },
	Default = "Normal",
	Flag = "Mode",
	Callback = function(value)
		print("Mode:", value)
	end,
})
inputs:AddDropdown({
	Text = "Targets (multi)",
	Options = { "Players", "NPCs", "Objects", "Vehicles" },
	Default = { "Players" },
	Multi = true,
	Flag = "Targets",
	Callback = function(value)
		print("Targets:", table.concat(value, ", "))
	end,
})
inputs:AddTextInput({
	Text = "Nickname",
	Placeholder = "Type here...",
	MaxLength = 20,
	Flag = "Nickname",
	Callback = function(value, enterPressed)
		print("Nickname:", value, enterPressed and "(enter)" or "(focus lost)")
	end,
})
inputs:AddTextInput({
	Text = "Amount",
	Placeholder = "Numbers only",
	Numeric = true,
	Flag = "Amount",
})
inputs:AddKeybind({
	Text = "Quick action key",
	Default = Enum.KeyCode.F,
	Flag = "QuickKey",
	OnPressed = function()
		window:Notify({ Title = "Keybind pressed", Type = "Info", Duration = 2 })
	end,
})

-- Appearance --------------------------------------------------------------------------------------

local appearance = window:AddTab("Appearance")
local themeSection = appearance:AddSection("Theme")
themeSection:AddDropdown({
	Text = "Theme",
	Options = { "Dark", "Light", "Ocean", "Rose" },
	Default = "Dark",
	Callback = function(value)
		window:SetTheme(value)
	end,
})
themeSection:AddParagraph({
	Title = "Custom palettes",
	Content = "window:SetTheme({ Accent = Color3.fromRGB(255, 140, 0) }) overrides only the colors you pass; "
		.. "everything else falls back to the Dark preset.",
})
themeSection:AddButton({
	Text = "Apply orange accent",
	Style = "Secondary",
	Callback = function()
		window:SetTheme({ Accent = Color3.fromRGB(255, 140, 0) })
	end,
})

-- About -------------------------------------------------------------------------------------------

local about = window:AddTab("About")
about:AddParagraph({
	Title = "Veyra " .. Veyra.Version,
	Content = "A lightweight, themeable UI library for Roblox, written in strict Luau.",
})
about:AddLabel({ Text = "Press RightShift to hide or show this window.", Muted = true })
about:AddButton({
	Text = "Print flags to Output",
	Style = "Secondary",
	Callback = function()
		for name, value in window.Flags do
			print(`[flag] {name} =`, value)
		end
	end,
})

window:Notify({ Title = "Veyra loaded", Content = "Press RightShift to toggle the window.", Duration = 5 })
