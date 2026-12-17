--!strict
-- Button: Primary (accent), Secondary (neutral) or Danger.

local Maid = require(script.Parent.Parent.Maid)
local Signal = require(script.Parent.Parent.Signal)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)
local Common = require(script.Parent.Common)

local STYLES: { [string]: { background: string, text: string } } = {
	Primary = { background = "Accent", text = "AccentText" },
	Secondary = { background = "Elevated", text = "Text" },
	Danger = { background = "Danger", text = "AccentText" },
}

local function create(ctx: Types.Context, parent: Instance, options: Types.ButtonOptions): Types.Button
	local maid = Maid.new()
	local clicked = Signal.new()
	local enabled = true

	local style = STYLES[options.Style or "Primary"] or STYLES.Primary

	local button = Util.create("TextButton", {
		Name = "Button",
		Size = UDim2.new(1, 0, 0, Common.ROW_HEIGHT),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Common.FONT_BOLD,
		Text = options.Text,
		TextSize = 14,
		Parent = parent,
	})
	Util.corner(button, 8)
	ctx.Theme:Bind(button, { BackgroundColor3 = style.background, TextColor3 = style.text })
	Common.bindLifetime(button, maid)
	Common.feedback(button, button, maid, function()
		return enabled
	end)

	maid:Give(button.Activated:Connect(function()
		if not enabled then
			return
		end
		clicked:Fire()
		if options.Callback then
			task.spawn(options.Callback)
		end
	end))

	local control: Types.Button = {
		Instance = button,
		Clicked = clicked,
		SetText = function(_self: any, text: string)
			button.Text = text
		end,
		SetEnabled = function(_self: any, value: boolean)
			enabled = value
			button.TextTransparency = if value then 0 else 0.5
			button.Active = value
		end,
		SetVisible = function(_self: any, visible: boolean)
			button.Visible = visible
		end,
		Destroy = function(_self: any)
			clicked:Destroy()
			button:Destroy()
		end,
	}
	return control
end

return create
