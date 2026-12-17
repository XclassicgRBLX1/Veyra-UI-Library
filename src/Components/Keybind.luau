--!strict
-- Keybind: click the key chip, press a key to rebind (Escape cancels).

local UserInputService = game:GetService("UserInputService")

local Maid = require(script.Parent.Parent.Maid)
local Signal = require(script.Parent.Parent.Signal)
local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)
local Common = require(script.Parent.Common)

local function create(ctx: Types.Context, parent: Instance, options: Types.KeybindOptions): Types.Keybind
	local maid = Maid.new()
	local changed = Signal.new()
	local pressed = Signal.new()
	local keyCode: Enum.KeyCode = options.Default or Enum.KeyCode.Unknown
	local listening = false
	local listenConnection: RBXScriptConnection? = nil
	-- The key press that just completed a rebind must not also count as a `Pressed` event.
	local consumedInput: InputObject? = nil

	local card = Common.card(ctx, parent)
	card.Name = "Keybind"
	Common.bindLifetime(card, maid)

	local title = Common.text(ctx, card, options.Text, 14, "Text")
	title.Position = UDim2.fromOffset(12, 0)
	title.Size = UDim2.new(1, -120, 1, 0)

	local chip = Util.create("TextButton", {
		Name = "Chip",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(96, 26),
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Common.FONT_BOLD,
		TextSize = 12,
		Parent = card,
	})
	Util.corner(chip, 6)
	ctx.Theme:Bind(chip, { BackgroundColor3 = "Elevated", TextColor3 = "Text" })

	local function render()
		if listening then
			chip.Text = "Press a key..."
		elseif keyCode == Enum.KeyCode.Unknown then
			chip.Text = "None"
		else
			chip.Text = keyCode.Name
		end
	end

	local function stopListening()
		listening = false
		ctx.Capture.Active = false
		if listenConnection then
			listenConnection:Disconnect()
			listenConnection = nil
		end
		render()
	end
	maid:Give(stopListening)

	local function set(newKey: Enum.KeyCode, silent: boolean?)
		if newKey == keyCode then
			return
		end
		keyCode = newKey
		render()
		Common.setFlag(ctx, options.Flag, keyCode)
		if silent then
			return
		end
		changed:Fire(keyCode)
		if options.Callback then
			task.spawn(options.Callback, keyCode)
		end
	end

	local function startListening()
		if listening then
			return
		end
		listening = true
		ctx.Capture.Active = true
		render()
		listenConnection = UserInputService.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			consumedInput = input
			ctx.Capture.Consumed = input
			if input.KeyCode == Enum.KeyCode.Escape then
				stopListening()
				return
			end
			stopListening()
			set(input.KeyCode)
		end)
	end

	maid:Give(chip.Activated:Connect(startListening))

	-- Fire `Pressed` whenever the bound key is hit (and the player isn't typing in a text box).
	maid:Give(UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed or listening or input == consumedInput or keyCode == Enum.KeyCode.Unknown then
			return
		end
		if input.KeyCode == keyCode then
			pressed:Fire()
			if options.OnPressed then
				task.spawn(options.OnPressed)
			end
		end
	end))

	render()
	Common.setFlag(ctx, options.Flag, keyCode)

	local control: Types.Keybind = {
		Instance = card,
		Changed = changed,
		Pressed = pressed,
		Get = function(_self: any): Enum.KeyCode
			return keyCode
		end,
		Set = function(_self: any, newKey: Enum.KeyCode, silent: boolean?)
			set(newKey, silent)
		end,
		SetVisible = function(_self: any, visible: boolean)
			card.Visible = visible
		end,
		Destroy = function(_self: any)
			changed:Destroy()
			pressed:Destroy()
			card:Destroy()
		end,
	}
	return control
end

return create
