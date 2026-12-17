--!strict
-- TextInput: a labelled text box. The value is committed when the box loses focus.

local Maid = require(script.Parent.Parent.Maid)
local Signal = require(script.Parent.Parent.Signal)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)
local Common = require(script.Parent.Common)

local function create(ctx: Types.Context, parent: Instance, options: Types.TextInputOptions): Types.TextInput
	local maid = Maid.new()
	local changed = Signal.new()
	local numeric = options.Numeric == true

	local card = Common.card(ctx, parent)
	card.Name = "TextInput"
	Common.bindLifetime(card, maid)

	local title = Common.text(ctx, card, options.Text, 14, "Text")
	title.Position = UDim2.fromOffset(12, 0)
	title.Size = UDim2.new(0.4, -12, 1, 0)

	-- Truncate by characters (not bytes) so multi-byte text is never cut mid-character.
	local function clampLength(text: string): string
		local limit = options.MaxLength
		if not limit then
			return text
		end
		local length = utf8.len(text)
		if length and length > limit then
			local cut = utf8.offset(text, limit + 1)
			return string.sub(text, 1, (cut or (#text + 1)) - 1)
		end
		return text
	end

	local box = Util.create("TextBox", {
		Name = "Input",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.new(0.6, -16, 1, -14),
		BorderSizePixel = 0,
		ClearTextOnFocus = options.ClearOnFocus == true,
		Font = Common.FONT,
		PlaceholderText = options.Placeholder or "",
		Text = clampLength(options.Default or ""),
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = card,
	})
	Util.corner(box, 6)
	Util.padding(box, 0, 8, 0, 8)
	ctx.Theme:Bind(box, {
		BackgroundColor3 = "Elevated",
		TextColor3 = "Text",
		PlaceholderColor3 = "TextMuted",
	})

	if options.MaxLength then
		maid:Give(box:GetPropertyChangedSignal("Text"):Connect(function()
			local clamped = clampLength(box.Text)
			if clamped ~= box.Text then
				box.Text = clamped
			end
		end))
	end

	-- Numeric boxes hold a number (or nil when empty); text boxes hold a string.
	local value: any = nil
	local function parse(text: string): any
		if numeric then
			return tonumber(text)
		end
		return text
	end

	value = parse(box.Text)
	if numeric and value == nil then
		box.Text = ""
	end
	Common.setFlag(ctx, options.Flag, value)

	local function set(newValue: string | number, silent: boolean?)
		local text = tostring(newValue)
		local parsed = parse(text)
		if numeric and parsed == nil then
			return
		end
		box.Text = clampLength(text)
		if parsed == value then
			return
		end
		value = parsed
		Common.setFlag(ctx, options.Flag, value)
		if silent then
			return
		end
		changed:Fire(value, false)
		if options.Callback then
			task.spawn(options.Callback, value, false)
		end
	end

	maid:Give(box.FocusLost:Connect(function(enterPressed: boolean)
		local parsed = parse(box.Text)
		if numeric and parsed == nil and box.Text ~= "" then
			-- Reject non-numeric input and restore the last good value. An empty box clears the value.
			box.Text = if value ~= nil then tostring(value) else ""
			return
		end
		if parsed == value and not enterPressed then
			return
		end
		value = parsed
		Common.setFlag(ctx, options.Flag, value)
		changed:Fire(value, enterPressed)
		if options.Callback then
			task.spawn(options.Callback, value, enterPressed)
		end
	end))

	local control: Types.TextInput = {
		Instance = card,
		Changed = changed,
		Get = function(_self: any): any
			return value
		end,
		Set = function(_self: any, newValue: string | number, silent: boolean?)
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
