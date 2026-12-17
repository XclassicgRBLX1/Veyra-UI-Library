--!strict
-- Toggle: an on/off switch with an optional description line.

local Maid = require(script.Parent.Parent.Maid)
local Signal = require(script.Parent.Parent.Signal)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)
local Common = require(script.Parent.Common)

local TRACK_SIZE = Vector2.new(40, 22)
local KNOB_SIZE = 16
local KNOB_PADDING = 3

local function create(ctx: Types.Context, parent: Instance, options: Types.ToggleOptions): Types.Toggle
	local maid = Maid.new()
	local changed = Signal.new()
	local value = options.Default == true

	local hasDescription = options.Description ~= nil and options.Description ~= ""
	local card = Common.card(ctx, parent, if hasDescription then 56 else Common.ROW_HEIGHT)
	card.Name = "Toggle"
	Common.bindLifetime(card, maid)

	local title = Common.text(ctx, card, options.Text, 14, "Text")
	title.Position = UDim2.fromOffset(12, if hasDescription then 8 else 0)
	title.Size = UDim2.new(1, -(TRACK_SIZE.X + 36), 0, if hasDescription then 20 else Common.ROW_HEIGHT)

	if hasDescription then
		local description = Common.text(ctx, card, options.Description :: string, 12, "TextMuted")
		description.Position = UDim2.fromOffset(12, 28)
		description.Size = UDim2.new(1, -(TRACK_SIZE.X + 36), 0, 18)
	end

	local track = Util.create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(TRACK_SIZE.X, TRACK_SIZE.Y),
		BorderSizePixel = 0,
		Parent = card,
	})
	Util.corner(track, TRACK_SIZE.Y // 2)

	local knob = Util.create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(KNOB_SIZE, KNOB_SIZE),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Parent = track,
	})
	Util.corner(knob, KNOB_SIZE // 2)

	local hit = Util.create("TextButton", {
		Name = "Hit",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		Parent = card,
	})

	local function knobPosition(isOn: boolean): UDim2
		local x = if isOn then TRACK_SIZE.X - KNOB_SIZE - KNOB_PADDING else KNOB_PADDING
		return UDim2.new(0, x, 0.5, 0)
	end

	local function render(animate: boolean)
		local palette = ctx.Theme:Get()
		local trackColor = if value then palette.Accent else palette.Elevated
		if animate then
			Util.tween(track, Util.TweenFast, { BackgroundColor3 = trackColor })
			Util.tween(knob, Util.TweenFast, { Position = knobPosition(value) })
		else
			track.BackgroundColor3 = trackColor
			knob.Position = knobPosition(value)
		end
	end

	local function set(newValue: boolean, silent: boolean?)
		if newValue == value then
			return
		end
		value = newValue
		render(true)
		Common.setFlag(ctx, options.Flag, value)
		if silent then
			return
		end
		changed:Fire(value)
		if options.Callback then
			task.spawn(options.Callback, value)
		end
	end

	render(false)
	Common.setFlag(ctx, options.Flag, value)
	maid:Give(ctx.Theme.Changed:Connect(function()
		render(false)
	end))
	maid:Give(hit.Activated:Connect(function()
		set(not value)
	end))

	local control: Types.Toggle = {
		Instance = card,
		Changed = changed,
		Get = function(_self: any): boolean
			return value
		end,
		Set = function(_self: any, newValue: boolean, silent: boolean?)
			set(newValue, silent)
		end,
		SetText = function(_self: any, text: string)
			title.Text = text
		end,
		SetVisible = function(_self: any, visible: boolean)
			card.Visible = visible
		end,
		Destroy = function(_self: any)
			changed:Destroy()
			card:Destroy()
		end,
	}
	return control
end

return create
