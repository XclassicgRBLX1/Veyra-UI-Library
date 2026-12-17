--!strict
-- Text-only components: Label, Paragraph and Divider.

local Types = require(script.Parent.Parent.Types)
local Util = require(script.Parent.Parent.Util)
local Common = require(script.Parent.Common)

local Text = {}

function Text.label(ctx: Types.Context, parent: Instance, options: Types.LabelOptions): Types.Label
	local label = Common.text(ctx, parent, options.Text, 13, if options.Muted then "TextMuted" else "Text")
	label.Name = "Label"
	label.Size = UDim2.new(1, 0, 0, 22)
	label.TextWrapped = true
	label.TextTruncate = Enum.TextTruncate.None
	label.AutomaticSize = Enum.AutomaticSize.Y
	Util.padding(label, 2, 4, 2, 4)

	local control: Types.Label = {
		Instance = label,
		SetText = function(_self: any, text: string)
			label.Text = text
		end,
		SetVisible = function(_self: any, visible: boolean)
			label.Visible = visible
		end,
		Destroy = function(_self: any)
			label:Destroy()
		end,
	}
	return control
end

function Text.paragraph(ctx: Types.Context, parent: Instance, options: Types.ParagraphOptions): Types.ControlBase
	local card = Common.card(ctx, parent)
	card.Name = "Paragraph"
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.Size = UDim2.new(1, 0, 0, 0)
	Util.padding(card, 10, 12, 10, 12)
	Util.list(card, 4)

	local title = Common.text(ctx, card, options.Title, 14, "Text", true)
	title.Size = UDim2.new(1, 0, 0, 18)
	title.LayoutOrder = 1

	local content = Common.text(ctx, card, options.Content, 13, "TextMuted")
	content.Size = UDim2.new(1, 0, 0, 0)
	content.AutomaticSize = Enum.AutomaticSize.Y
	content.TextWrapped = true
	content.TextYAlignment = Enum.TextYAlignment.Top
	content.TextTruncate = Enum.TextTruncate.None
	content.LayoutOrder = 2

	local control: Types.ControlBase = {
		Instance = card,
		SetVisible = function(_self: any, visible: boolean)
			card.Visible = visible
		end,
		Destroy = function(_self: any)
			card:Destroy()
		end,
	}
	return control
end

function Text.divider(ctx: Types.Context, parent: Instance): Types.ControlBase
	local line = Util.create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		Parent = parent,
	})
	ctx.Theme:Bind(line, { BackgroundColor3 = "Stroke" })

	local control: Types.ControlBase = {
		Instance = line,
		SetVisible = function(_self: any, visible: boolean)
			line.Visible = visible
		end,
		Destroy = function(_self: any)
			line:Destroy()
		end,
	}
	return control
end

return Text
