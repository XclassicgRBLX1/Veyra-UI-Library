--!strict
-- Dropdown: single or multi select. The option list expands inline (it pushes content down
-- instead of floating), so it is never clipped by the scrolling page.

local Maid = require(script.Parent.Parent.Maid)
local Signal = require(script.Parent.Parent.Signal)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)
local Common = require(script.Parent.Common)

local OPTION_HEIGHT = 32

local function dedupe(list: { string }): { string }
	local seen: { [string]: boolean } = {}
	local result: { string } = {}
	for _, name in list do
		if not seen[name] then
			seen[name] = true
			table.insert(result, name)
		end
	end
	return result
end

local function create(ctx: Types.Context, parent: Instance, options: Types.DropdownOptions): Types.Dropdown
	local maid = Maid.new()
	local changed = Signal.new()
	local multi = options.Multi == true
	local optionList: { string } = dedupe(options.Options)
	local isOpen = false

	-- Single mode uses `selected`; multi mode uses `selectedSet`.
	local selected: string? = nil
	local selectedSet: { [string]: boolean } = {}

	local card = Util.create("Frame", {
		Name = "Dropdown",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = parent,
	})
	Util.corner(card, 8)
	local cardStroke = Util.stroke(card, 1)
	ctx.Theme:Bind(card, { BackgroundColor3 = "Surface" })
	ctx.Theme:Bind(cardStroke, { Color = "Stroke" })
	Util.list(card, 0)
	Common.bindLifetime(card, maid)

	local header = Util.create("TextButton", {
		Name = "Header",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, Common.ROW_HEIGHT),
		Text = "",
		LayoutOrder = 1,
		Parent = card,
	})

	local title = Common.text(ctx, header, options.Text, 14, "Text")
	title.Position = UDim2.fromOffset(12, 0)
	title.Size = UDim2.new(0.5, -16, 1, 0)

	local arrow = Common.text(ctx, header, "›", 20, "TextMuted", true)
	arrow.AnchorPoint = Vector2.new(1, 0.5)
	arrow.Position = UDim2.new(1, -12, 0.5, 0)
	arrow.Size = UDim2.fromOffset(16, 20)
	arrow.TextXAlignment = Enum.TextXAlignment.Center
	arrow.Rotation = 90

	local valueLabel = Common.text(ctx, header, "", 13, "TextMuted")
	valueLabel.AnchorPoint = Vector2.new(1, 0)
	valueLabel.Position = UDim2.new(1, -34, 0, 0)
	valueLabel.Size = UDim2.new(0.5, -40, 1, 0)
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right

	local listFrame = Util.create("Frame", {
		Name = "Options",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Visible = false,
		LayoutOrder = 2,
		Parent = card,
	})
	Util.list(listFrame, 2)
	Util.padding(listFrame, 0, 6, 6, 6)

	local optionButtons: { [string]: TextButton } = {}

	local function isSelected(name: string): boolean
		if multi then
			return selectedSet[name] == true
		end
		return selected == name
	end

	local function currentValue(): any
		if multi then
			local result: { string } = {}
			for _, name in optionList do
				if selectedSet[name] then
					table.insert(result, name)
				end
			end
			return result
		end
		return selected
	end

	local function renderSelection()
		local palette = ctx.Theme:Get()
		for name, button in optionButtons do
			local active = isSelected(name)
			button.TextColor3 = if active then palette.AccentText else palette.Text
			button.BackgroundColor3 = if active then palette.Accent else palette.Elevated
		end
		if multi then
			local names = currentValue() :: { string }
			valueLabel.Text = if #names == 0 then "None" else table.concat(names, ", ")
		else
			valueLabel.Text = selected or "None"
		end
	end

	local function commit(silent: boolean?)
		renderSelection()
		local value = currentValue()
		Common.setFlag(ctx, options.Flag, value)
		if silent then
			return
		end
		changed:Fire(value)
		if options.Callback then
			task.spawn(options.Callback, value)
		end
	end

	local function setOpen(open: boolean)
		isOpen = open
		listFrame.Visible = open
		Util.tween(arrow, Util.TweenFast, { Rotation = if open then 270 else 90 })
	end

	local function onOptionClicked(name: string)
		if multi then
			if selectedSet[name] then
				selectedSet[name] = nil
			else
				selectedSet[name] = true
			end
			commit()
		else
			setOpen(false)
			if selected ~= name then
				selected = name
				commit()
			end
		end
	end

	local function rebuildOptions()
		for _, button in optionButtons do
			button:Destroy()
		end
		table.clear(optionButtons)
		for index, name in optionList do
			local button = Util.create("TextButton", {
				Name = name,
				Size = UDim2.new(1, 0, 0, OPTION_HEIGHT),
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = Common.FONT,
				Text = name,
				TextSize = 13,
				LayoutOrder = index,
				Parent = listFrame,
			})
			Util.corner(button, 6)
			button.Activated:Connect(function()
				onOptionClicked(name)
			end)
			optionButtons[name] = button
		end
	end

	local function set(value: string | { string }, silent: boolean?)
		if multi then
			selectedSet = {}
			if type(value) == "table" then
				for _, name in value do
					selectedSet[name] = true
				end
			elseif type(value) == "string" then
				selectedSet[value] = true
			end
		else
			if type(value) == "table" then
				selected = value[1]
			else
				selected = value
			end
		end
		commit(silent)
	end

	rebuildOptions()
	if options.Default ~= nil then
		set(options.Default, true)
	else
		commit(true)
	end

	maid:Give(header.Activated:Connect(function()
		setOpen(not isOpen)
	end))
	maid:Give(ctx.Theme.Changed:Connect(renderSelection))

	local control: Types.Dropdown = {
		Instance = card,
		Changed = changed,
		Get = function(_self: any): any
			return currentValue()
		end,
		Set = function(_self: any, value: string | { string }, silent: boolean?)
			set(value, silent)
		end,
		SetOptions = function(_self: any, newOptions: { string })
			optionList = dedupe(newOptions)
			-- Drop selections that no longer exist.
			if selected and not table.find(optionList, selected) then
				selected = nil
			end
			for name in selectedSet do
				if not table.find(optionList, name) then
					selectedSet[name] = nil
				end
			end
			rebuildOptions()
			commit(true)
		end,
		Open = function(_self: any)
			setOpen(true)
		end,
		Close = function(_self: any)
			setOpen(false)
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
