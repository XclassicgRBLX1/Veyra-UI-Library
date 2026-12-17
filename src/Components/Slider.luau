--!strict
-- Slider: drag (mouse or touch) to pick a number between Min and Max.

local UserInputService = game:GetService("UserInputService")

local Maid = require(script.Parent.Parent.Maid)
local Signal = require(script.Parent.Parent.Signal)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)
local Common = require(script.Parent.Common)

local KNOB_SIZE = 14

local function isPointer(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isPointerMove(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local function create(ctx: Types.Context, parent: Instance, options: Types.SliderOptions): Types.Slider
	local maid = Maid.new()
	local changed = Signal.new()

	local min = options.Min
	local max = math.max(options.Max, options.Min + 1e-9)
	local increment = options.Increment or 1
	local suffix = options.Suffix or ""
	local value = Util.snap(options.Default or min, min, max, increment)

	local card = Common.card(ctx, parent, 58)
	card.Name = "Slider"
	Common.bindLifetime(card, maid)

	local title = Common.text(ctx, card, options.Text, 14, "Text")
	title.Position = UDim2.fromOffset(12, 6)
	title.Size = UDim2.new(1, -110, 0, 22)

	local valueLabel = Common.text(ctx, card, "", 13, "TextMuted")
	valueLabel.AnchorPoint = Vector2.new(1, 0)
	valueLabel.Position = UDim2.new(1, -12, 0, 6)
	valueLabel.Size = UDim2.fromOffset(90, 22)
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right

	-- The hit area is taller than the visible track so it is easy to grab on touch screens.
	local hit = Util.create("Frame", {
		Name = "Hit",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 30),
		Size = UDim2.new(1, -24, 0, 22),
		Parent = card,
	})

	local track = Util.create("Frame", {
		Name = "Track",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 6),
		BorderSizePixel = 0,
		Parent = hit,
	})
	Util.corner(track, 3)
	ctx.Theme:Bind(track, { BackgroundColor3 = "Elevated" })

	local fill = Util.create("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(0, 1),
		BorderSizePixel = 0,
		Parent = track,
	})
	Util.corner(fill, 3)
	ctx.Theme:Bind(fill, { BackgroundColor3 = "Accent" })

	local knob = Util.create("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(KNOB_SIZE, KNOB_SIZE),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = track,
	})
	Util.corner(knob, KNOB_SIZE // 2)

	local function render()
		local alpha = (value - min) / (max - min)
		fill.Size = UDim2.fromScale(alpha, 1)
		knob.Position = UDim2.fromScale(alpha, 0.5)
		valueLabel.Text = Util.formatNumber(value, increment) .. suffix
	end

	local function set(newValue: number, silent: boolean?)
		newValue = Util.snap(newValue, min, max, increment)
		if newValue == value then
			return
		end
		value = newValue
		render()
		Common.setFlag(ctx, options.Flag, value)
		if silent then
			return
		end
		changed:Fire(value)
		if options.Callback then
			task.spawn(options.Callback, value)
		end
	end

	local function setFromX(x: number)
		local width = track.AbsoluteSize.X
		if width <= 0 then
			return
		end
		local alpha = Util.clamp01((x - track.AbsolutePosition.X) / width)
		set(min + alpha * (max - min))
	end

	local dragging = false
	local function stopDragging()
		if dragging then
			dragging = false
			ctx.LockScroll(false)
		end
	end

	maid:Give(hit.InputBegan:Connect(function(input: InputObject)
		if isPointer(input) then
			dragging = true
			ctx.LockScroll(true)
			setFromX(input.Position.X)
		end
	end))
	maid:Give(UserInputService.InputChanged:Connect(function(input: InputObject)
		if dragging and isPointerMove(input) then
			setFromX(input.Position.X)
		end
	end))
	maid:Give(UserInputService.InputEnded:Connect(function(input: InputObject)
		if isPointer(input) then
			stopDragging()
		end
	end))
	-- Never leave the page scroll-locked if the slider disappears mid-drag.
	maid:Give(stopDragging)

	render()
	Common.setFlag(ctx, options.Flag, value)

	local control: Types.Slider = {
		Instance = card,
		Changed = changed,
		Get = function(_self: any): number
			return value
		end,
		Set = function(_self: any, newValue: number, silent: boolean?)
			set(newValue, silent)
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
