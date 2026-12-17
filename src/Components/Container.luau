--!strict
-- Container: the object that tabs and sections share. Every `Add*` method builds one control
-- inside `body`, which must already have a UIListLayout.

local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)
local Common = require(script.Parent.Common)
local Button = require(script.Parent.Button)
local Dropdown = require(script.Parent.Dropdown)
local Keybind = require(script.Parent.Keybind)
local Slider = require(script.Parent.Slider)
local Text = require(script.Parent.Text)
local TextInput = require(script.Parent.TextInput)
local Toggle = require(script.Parent.Toggle)

local Container = {}

-- Keeps controls in the order they were added, regardless of how Roblox sorts siblings.
local function nextLayoutOrder(body: Instance): number
	local order = (body:GetAttribute("VeyraNextOrder") :: number?) or 1
	body:SetAttribute("VeyraNextOrder", order + 1)
	return order
end

local function ordered(body: Instance, control: any): any
	control.Instance.LayoutOrder = nextLayoutOrder(body)
	return control
end

function Container.new(ctx: Types.Context, body: GuiObject): Types.Container
	local container: Types.Container = {
		Instance = body,
		AddButton = function(_self: any, options: Types.ButtonOptions)
			return ordered(body, Button(ctx, body, options))
		end,
		AddToggle = function(_self: any, options: Types.ToggleOptions)
			return ordered(body, Toggle(ctx, body, options))
		end,
		AddSlider = function(_self: any, options: Types.SliderOptions)
			return ordered(body, Slider(ctx, body, options))
		end,
		AddDropdown = function(_self: any, options: Types.DropdownOptions)
			return ordered(body, Dropdown(ctx, body, options))
		end,
		AddTextInput = function(_self: any, options: Types.TextInputOptions)
			return ordered(body, TextInput(ctx, body, options))
		end,
		AddKeybind = function(_self: any, options: Types.KeybindOptions)
			return ordered(body, Keybind(ctx, body, options))
		end,
		AddLabel = function(_self: any, options: Types.LabelOptions)
			return ordered(body, Text.label(ctx, body, options))
		end,
		AddParagraph = function(_self: any, options: Types.ParagraphOptions)
			return ordered(body, Text.paragraph(ctx, body, options))
		end,
		AddDivider = function(_self: any)
			return ordered(body, Text.divider(ctx, body))
		end,
		AddSection = function(_self: any, title: string): Types.Container
			local section = Util.create("Frame", {
				Name = "Section",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = nextLayoutOrder(body),
				Parent = body,
			})
			Util.list(section, 6)

			local header = Common.text(ctx, section, string.upper(title), 11, "TextMuted", true)
			header.Name = "Header"
			header.Size = UDim2.new(1, 0, 0, 20)
			header.LayoutOrder = 0
			Util.padding(header, 0, 0, 0, 4)

			return Container.new(ctx, section)
		end,
	}
	return container
end

return Container
