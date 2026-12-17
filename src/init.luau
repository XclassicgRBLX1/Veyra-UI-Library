--!strict
--[[
	Veyra — a lightweight UI library for Roblox (Luau).

	Client-only. Require it from a LocalScript:

		local Veyra = require(game:GetService("ReplicatedStorage"):WaitForChild("Veyra"))

		local window = Veyra.CreateWindow({ Title = "My Game", Subtitle = "v1.0" })
		local tab = window:AddTab("Main")
		tab:AddButton({ Text = "Hello", Callback = function() print("hi") end })
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Notifications = require(script.Notifications)
local Signal = require(script.Signal)
local Theme = require(script.Theme)
local Types = require(script.Types)
local Util = require(script.Util)
local Window = require(script.Window)

export type Window = Types.Window
export type Tab = Types.Tab
export type Container = Types.Container
export type Button = Types.Button
export type Toggle = Types.Toggle
export type Slider = Types.Slider
export type Dropdown = Types.Dropdown
export type TextInput = Types.TextInput
export type Keybind = Types.Keybind
export type Label = Types.Label
export type Palette = Theme.Palette
export type PartialPalette = Theme.PartialPalette
export type WindowOptions = Types.WindowOptions
export type TabOptions = Types.TabOptions
export type ButtonOptions = Types.ButtonOptions
export type ToggleOptions = Types.ToggleOptions
export type SliderOptions = Types.SliderOptions
export type DropdownOptions = Types.DropdownOptions
export type TextInputOptions = Types.TextInputOptions
export type KeybindOptions = Types.KeybindOptions
export type LabelOptions = Types.LabelOptions
export type ParagraphOptions = Types.ParagraphOptions
export type NotifyOptions = Types.NotifyOptions

local Veyra = {}

Veyra.Version = "1.0.0"

-- Palettes by name. Pass a name to `CreateWindow({ Theme = "Ocean" })` or `window:SetTheme("Rose")`.
Veyra.Themes = Theme.Presets

local standaloneNotifications: Notifications.NotificationCenter? = nil
local standaloneGui: ScreenGui? = nil

local function assertClient()
	if not RunService:IsClient() then
		error("[Veyra] Veyra is a client-side UI library. Require it from a LocalScript, not a server Script.", 3)
	end
end

-- Create a window. Each window owns its own ScreenGui, theme and flag table.
function Veyra.CreateWindow(options: Types.WindowOptions?): Types.Window
	assertClient()
	return Window.new(options or {})
end

-- Show a toast without a window (for example before the menu exists). Uses the Dark theme.
-- Toasts raised from `window:Notify` use that window's theme instead.
function Veyra.Notify(options: Types.NotifyOptions)
	assertClient()
	local center = standaloneNotifications
	local gui = standaloneGui
	if center == nil or gui == nil or gui.Parent == nil then
		local playerGui = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")
		local newGui = Util.create("ScreenGui", {
			Name = "VeyraNotifications",
			DisplayOrder = 101,
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			Parent = playerGui,
		})
		standaloneGui = newGui
		center = Notifications.new(newGui, Theme.new("Dark"))
		standaloneNotifications = center
	end
	center:Notify(options)
end

-- Exposed so you can build your own controls with the same event/cleanup primitives.
Veyra.Signal = Signal

return Veyra
