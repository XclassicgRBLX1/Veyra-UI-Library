--!strict
-- Common: building blocks reused by every control (card frame, labels, hover feedback, lifetime).

local Maid = require(script.Parent.Parent.Maid)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)

local Common = {}

export type Context = Types.Context

Common.ROW_HEIGHT = 40
Common.FONT = Enum.Font.GothamMedium
Common.FONT_BOLD = Enum.Font.GothamBold

-- A rounded, outlined surface that every control sits on.
function Common.card(ctx: Context, parent: Instance, height: number?): Frame
	local frame = Util.create("Frame", {
		Name = "Card",
		Size = UDim2.new(1, 0, 0, height or Common.ROW_HEIGHT),
		BorderSizePixel = 0,
		Parent = parent,
	})
	Util.corner(frame, 8)
	local stroke = Util.stroke(frame, 1)
	ctx.Theme:Bind(frame, { BackgroundColor3 = "Surface" })
	ctx.Theme:Bind(stroke, { Color = "Stroke" })
	return frame
end

-- A themed TextLabel. `colorToken` is a palette key such as "Text" or "TextMuted".
function Common.text(
	ctx: Context,
	parent: Instance,
	text: string,
	size: number,
	colorToken: string,
	bold: boolean?
): TextLabel
	local label = Util.create("TextLabel", {
		BackgroundTransparency = 1,
		Font = if bold then Common.FONT_BOLD else Common.FONT,
		Text = text,
		TextSize = size,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = parent,
	})
	ctx.Theme:Bind(label, { TextColor3 = colorToken })
	return label
end

-- Cleans `maid` whenever `instance` is destroyed, however that happens (control:Destroy(),
-- its tab, or the whole window). This is what keeps global input connections from leaking.
function Common.bindLifetime(instance: Instance, maid: Maid.Maid)
	instance.Destroying:Once(function()
		maid:Clean()
	end)
end

-- Hover + press feedback by tweening transparency, so it works on top of any themed color.
function Common.feedback(button: GuiButton, target: GuiObject, maid: Maid.Maid, isEnabled: () -> boolean)
	maid:Give(button.MouseEnter:Connect(function()
		if isEnabled() then
			Util.tween(target, Util.TweenFast, { BackgroundTransparency = 0.12 })
		end
	end))
	maid:Give(button.MouseLeave:Connect(function()
		Util.tween(target, Util.TweenFast, { BackgroundTransparency = 0 })
	end))
	maid:Give(button.MouseButton1Down:Connect(function()
		if isEnabled() then
			Util.tween(target, Util.TweenFast, { BackgroundTransparency = 0.25 })
		end
	end))
	maid:Give(button.MouseButton1Up:Connect(function()
		Util.tween(target, Util.TweenFast, { BackgroundTransparency = 0.12 })
	end))
end

-- Writes a value into the shared flag table if the control declared a `Flag`.
function Common.setFlag(ctx: Context, flag: string?, value: any)
	if flag then
		ctx.Flags[flag] = value
	end
end

return Common
