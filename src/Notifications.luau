--!strict
-- Notifications: stacked toasts in the bottom-right corner.

local Theme = require(script.Parent.Theme)
local Types = require(script.Parent.Types)
local Util = require(script.Parent.Util)

local Notifications = {}

local TOAST_WIDTH = 300
local MAX_VISIBLE = 5
local DEFAULT_DURATION = 4

export type NotificationCenter = {
	Notify: (self: NotificationCenter, options: Types.NotifyOptions) -> (),
	Destroy: (self: NotificationCenter) -> (),
}

local function accentFor(palette: Theme.Palette, kind: string): Color3
	if kind == "Success" then
		return palette.Success
	elseif kind == "Warning" then
		return palette.Warning
	elseif kind == "Error" then
		return palette.Danger
	end
	return palette.Accent
end

function Notifications.new(screenGui: Instance, theme: Theme.ThemeManager): NotificationCenter
	local holder = Util.create("Frame", {
		Name = "VeyraNotifications",
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.new(0, TOAST_WIDTH, 1, -32),
		ZIndex = 100,
		Parent = screenGui,
	})
	Util.create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Padding = UDim.new(0, 8),
		Parent = holder,
	})

	local counter = 0
	local active: { Frame } = {}

	local function dismiss(wrapper: Frame, toast: CanvasGroup)
		local index = table.find(active, wrapper)
		if not index then
			return
		end
		table.remove(active, index)
		local tween = Util.tween(toast, Util.TweenMedium, {
			GroupTransparency = 1,
			Position = UDim2.new(0, 40, 0, 0),
		})
		tween.Completed:Once(function()
			wrapper:Destroy()
		end)
	end

	local center: NotificationCenter = {
		Notify = function(_self: any, options: Types.NotifyOptions)
			local palette = theme:Get()
			local kind = options.Type or "Info"
			counter += 1

			local wrapper = Util.create("Frame", {
				Name = "Toast",
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = counter,
				Parent = holder,
			})

			local toast = Util.create("CanvasGroup", {
				Name = "Content",
				BackgroundColor3 = palette.Surface,
				BorderSizePixel = 0,
				GroupTransparency = 1,
				Position = UDim2.new(0, 40, 0, 0),
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = wrapper,
			})
			Util.corner(toast, 8)
			Util.stroke(toast, 1).Color = palette.Stroke

			Util.create("Frame", {
				Name = "Accent",
				BackgroundColor3 = accentFor(palette, kind),
				BorderSizePixel = 0,
				Size = UDim2.new(0, 4, 1, 0),
				Parent = toast,
			})

			local body = Util.create("Frame", {
				Name = "Body",
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(4, 0),
				Size = UDim2.new(1, -4, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Parent = toast,
			})
			Util.padding(body, 10, 12, 10, 12)
			Util.list(body, 2)

			Util.create("TextLabel", {
				Name = "Title",
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 18),
				Text = options.Title,
				TextColor3 = palette.Text,
				TextSize = 14,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = body,
			})

			if options.Content and options.Content ~= "" then
				Util.create("TextLabel", {
					Name = "Message",
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamMedium,
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, 0),
					Text = options.Content,
					TextColor3 = palette.TextMuted,
					TextSize = 13,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					Parent = body,
				})
			end

			-- Click anywhere on the toast to dismiss it early.
			local hit = Util.create("TextButton", {
				Name = "Dismiss",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Text = "",
				ZIndex = 10,
				Parent = toast,
			})
			hit.Activated:Connect(function()
				dismiss(wrapper, toast)
			end)

			table.insert(active, wrapper)
			while #active > MAX_VISIBLE do
				local oldest = active[1]
				local oldestToast = oldest:FindFirstChild("Content")
				if oldestToast and oldestToast:IsA("CanvasGroup") then
					dismiss(oldest, oldestToast)
				else
					table.remove(active, 1)
					oldest:Destroy()
				end
			end

			Util.tween(toast, Util.TweenMedium, {
				GroupTransparency = 0,
				Position = UDim2.new(0, 0, 0, 0),
			})

			task.delay(options.Duration or DEFAULT_DURATION, function()
				if wrapper.Parent then
					dismiss(wrapper, toast)
				end
			end)
		end,
		Destroy = function(_self: any)
			holder:Destroy()
		end,
	}
	return center
end

return Notifications
