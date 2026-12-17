--!strict
-- Window: the draggable main frame with a title bar, tab sidebar and scrolling pages.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Container = require(script.Parent.Components.Container)
local Maid = require(script.Parent.Maid)
local Notifications = require(script.Parent.Notifications)
local Signal = require(script.Parent.Signal)
local Theme = require(script.Parent.Theme)
local Types = require(script.Parent.Types)
local Util = require(script.Parent.Util)

local Window = {}

local DEFAULT_SIZE = Vector2.new(580, 400)
local TOPBAR_HEIGHT = 42
local SIDEBAR_WIDTH = 140
local SCREEN_MARGIN = 24

local function isPointer(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isPointerMove(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

type TabEntry = {
	button: TextButton,
	page: ScrollingFrame,
}

function Window.new(options: Types.WindowOptions): Types.Window
	local maid = Maid.new()
	local destroyed = Signal.new()
	local theme = Theme.new(options.Theme)
	local size = options.Size or DEFAULT_SIZE
	local toggleKey = options.ToggleKey or Enum.KeyCode.RightShift
	local flags: { [string]: any } = {}

	local parent: Instance = options.Parent or (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")

	local gui = Util.create("ScreenGui", {
		Name = "Veyra",
		DisplayOrder = 100,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = parent,
	})

	local main = Util.create("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.2),
		Size = UDim2.fromOffset(size.X, size.Y),
		BorderSizePixel = 0,
		Parent = gui,
	})
	Util.corner(main, 12)
	local mainStroke = Util.stroke(main, 1)
	theme:Bind(main, { BackgroundColor3 = "Background" })
	theme:Bind(mainStroke, { Color = "Stroke" })
	Util.tryShadow(main, 28, 0.55)

	local uiScale = Util.create("UIScale", { Parent = main })

	-- Title bar -----------------------------------------------------------------------------------

	local topbar = Util.create("Frame", {
		Name = "TopBar",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, TOPBAR_HEIGHT),
		Parent = main,
	})

	local titleGroup = Util.create("Frame", {
		Name = "Titles",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -100, 1, 0),
		Parent = topbar,
	})
	Util.create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 8),
		Parent = titleGroup,
	})

	local titleLabel = Util.create("TextLabel", {
		Name = "Title",
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		LayoutOrder = 1,
		Size = UDim2.fromOffset(0, 20),
		Text = options.Title or "Veyra",
		TextSize = 16,
		Parent = titleGroup,
	})
	theme:Bind(titleLabel, { TextColor3 = "Text" })

	if options.Subtitle and options.Subtitle ~= "" then
		local subtitleLabel = Util.create("TextLabel", {
			Name = "Subtitle",
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			LayoutOrder = 2,
			Size = UDim2.fromOffset(0, 20),
			Text = options.Subtitle,
			TextSize = 12,
			Parent = titleGroup,
		})
		theme:Bind(subtitleLabel, { TextColor3 = "TextMuted" })
	end

	local function makeTopButton(name: string, text: string, xOffset: number): TextButton
		local button = Util.create("TextButton", {
			Name = name,
			AnchorPoint = Vector2.new(1, 0.5),
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Position = UDim2.new(1, xOffset, 0.5, 0),
			Size = UDim2.fromOffset(28, 28),
			Text = text,
			TextSize = 18,
			Parent = topbar,
		})
		Util.corner(button, 6)
		theme:Bind(button, { BackgroundColor3 = "Elevated", TextColor3 = "TextMuted" })
		maid:Give(button.MouseEnter:Connect(function()
			Util.tween(button, Util.TweenFast, { BackgroundTransparency = 0 })
		end))
		maid:Give(button.MouseLeave:Connect(function()
			Util.tween(button, Util.TweenFast, { BackgroundTransparency = 1 })
		end))
		return button
	end

	local closeButton = makeTopButton("Close", "×", -10)
	local minimizeButton = makeTopButton("Minimize", "–", -44)

	local topDivider = Util.create("Frame", {
		Name = "Divider",
		AnchorPoint = Vector2.new(0, 1),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 1),
		Parent = topbar,
	})
	theme:Bind(topDivider, { BackgroundColor3 = "Stroke" })

	-- Body: sidebar + pages ---------------------------------------------------------------------

	local body = Util.create("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, TOPBAR_HEIGHT),
		Size = UDim2.new(1, 0, 1, -TOPBAR_HEIGHT),
		Parent = main,
	})

	local sidebar = Util.create("ScrollingFrame", {
		Name = "Sidebar",
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		ScrollBarThickness = 0,
		Size = UDim2.new(0, SIDEBAR_WIDTH, 1, 0),
		Parent = body,
	})
	Util.list(sidebar, 4)
	Util.padding(sidebar, 10, 8, 10, 8)

	local sidebarDivider = Util.create("Frame", {
		Name = "SidebarDivider",
		AnchorPoint = Vector2.new(0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(SIDEBAR_WIDTH, 0),
		Size = UDim2.new(0, 1, 1, 0),
		Parent = body,
	})
	theme:Bind(sidebarDivider, { BackgroundColor3 = "Stroke" })

	local pages = Util.create("Frame", {
		Name = "Pages",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(SIDEBAR_WIDTH + 1, 0),
		Size = UDim2.new(1, -(SIDEBAR_WIDTH + 1), 1, 0),
		Parent = body,
	})

	-- Toasts live in their own ScreenGui so they still show while the window is hidden.
	local notifyGui = Util.create("ScreenGui", {
		Name = "VeyraNotifications",
		DisplayOrder = 101,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = parent,
	})
	local notifications = Notifications.new(notifyGui, theme)

	-- State -------------------------------------------------------------------------------------

	local tabs: { TabEntry } = {}
	local selectedTab: TabEntry? = nil
	local minimized = false
	local moved = false -- once the user drags the window we stop auto-centering it

	local ctx: Types.Context = {
		Theme = theme,
		Flags = flags,
		Capture = { Active = false, Consumed = nil },
		LockScroll = function(locked: boolean)
			if selectedTab then
				selectedTab.page.ScrollingEnabled = not locked
			end
		end,
	}

	local function renderTabs()
		local palette = theme:Get()
		for _, entry in tabs do
			if entry == selectedTab then
				entry.button.BackgroundColor3 = palette.Accent
				entry.button.BackgroundTransparency = 0
				entry.button.TextColor3 = palette.AccentText
			else
				entry.button.BackgroundColor3 = palette.SurfaceHover
				entry.button.BackgroundTransparency = 1
				entry.button.TextColor3 = palette.TextMuted
			end
		end
	end
	maid:Give(theme.Changed:Connect(renderTabs))

	local function selectTab(entry: TabEntry)
		if selectedTab then
			selectedTab.page.ScrollingEnabled = true
		end
		selectedTab = entry
		for _, other in tabs do
			other.page.Visible = other == entry
		end
		renderTabs()
	end

	-- Layout: scale to fit small screens, keep the window on screen ---------------------------

	local function currentHeight(): number
		return if minimized then TOPBAR_HEIGHT else size.Y
	end

	local function center()
		local viewport = gui.AbsoluteSize
		if viewport.X <= 0 or viewport.Y <= 0 then
			return
		end
		local heightPixels = currentHeight() * uiScale.Scale
		main.Position = UDim2.fromScale(0.5, math.max((viewport.Y - heightPixels) / 2, 0) / viewport.Y)
	end

	local function updateScale()
		local viewport = gui.AbsoluteSize
		if viewport.X <= 0 or viewport.Y <= 0 then
			return
		end
		local fit = math.min(
			(viewport.X - SCREEN_MARGIN) / size.X,
			(viewport.Y - SCREEN_MARGIN) / size.Y,
			1
		)
		uiScale.Scale = math.max(fit, 0.4)
		if not moved then
			center()
		end
	end
	maid:Give(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateScale))
	updateScale()

	-- Dragging ----------------------------------------------------------------------------------

	local dragging = false
	local dragActive = false -- true once the pointer moved far enough to count as a drag
	local dragStart = Vector3.zero
	local startPosition = main.Position

	if options.Draggable ~= false then
		maid:Give(topbar.InputBegan:Connect(function(input: InputObject)
			if isPointer(input) then
				dragging = true
				dragActive = false
				dragStart = input.Position
				startPosition = main.Position
			end
		end))
		maid:Give(UserInputService.InputChanged:Connect(function(input: InputObject)
			if not dragging or not isPointerMove(input) then
				return
			end
			local viewport = gui.AbsoluteSize
			if viewport.X <= 0 or viewport.Y <= 0 then
				return
			end
			local delta = input.Position - dragStart
			-- A small dead zone so clicking the title bar buttons never nudges the window.
			if not dragActive and delta.Magnitude < 4 then
				return
			end
			dragActive = true
			moved = true
			local maxY = 1 - (TOPBAR_HEIGHT * uiScale.Scale) / viewport.Y
			main.Position = UDim2.fromScale(
				math.clamp(startPosition.X.Scale + delta.X / viewport.X, 0.05, 0.95),
				math.clamp(startPosition.Y.Scale + delta.Y / viewport.Y, 0, math.max(maxY, 0))
			)
		end))
		maid:Give(UserInputService.InputEnded:Connect(function(input: InputObject)
			if isPointer(input) then
				dragging = false
			end
		end))
	end

	-- Minimize / visibility ---------------------------------------------------------------------

	local function setMinimized(value: boolean)
		if value == minimized then
			return
		end
		minimized = value
		if value then
			body.Visible = false
			Util.tween(main, Util.TweenMedium, { Size = UDim2.fromOffset(size.X, TOPBAR_HEIGHT) })
			if not moved then
				center()
			end
		else
			-- Make sure the full-height window fits on screen before it grows.
			local viewport = gui.AbsoluteSize
			if not moved then
				center()
			elseif viewport.Y > 0 then
				local maxY = math.max(1 - (size.Y * uiScale.Scale) / viewport.Y, 0)
				main.Position = UDim2.fromScale(main.Position.X.Scale, math.min(main.Position.Y.Scale, maxY))
			end
			local tween = Util.tween(main, Util.TweenMedium, { Size = UDim2.fromOffset(size.X, size.Y) })
			tween.Completed:Once(function()
				if not minimized then
					body.Visible = true
				end
			end)
		end
	end

	-- Teardown ----------------------------------------------------------------------------------

	local isDestroyed = false
	local function destroy()
		if isDestroyed then
			return
		end
		isDestroyed = true
		maid:Clean()
		notifications:Destroy()
		theme:Destroy()
		notifyGui:Destroy()
		gui:Destroy()
		destroyed:Fire()
		destroyed:Destroy()
	end
	gui.Destroying:Once(destroy)

	maid:Give(closeButton.Activated:Connect(destroy))
	maid:Give(minimizeButton.Activated:Connect(function()
		setMinimized(not minimized)
	end))

	if toggleKey ~= Enum.KeyCode.Unknown then
		maid:Give(UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
			if gameProcessed or ctx.Capture.Active or input == ctx.Capture.Consumed then
				return
			end
			if input.KeyCode == toggleKey then
				gui.Enabled = not gui.Enabled
			end
		end))
	end

	-- Public API --------------------------------------------------------------------------------

	local window: Types.Window = {
		Flags = flags,
		Destroyed = destroyed,
		AddTab = function(_self: any, name: string, tabOptions: Types.TabOptions?): Types.Tab
			local order = if tabOptions and tabOptions.Order then tabOptions.Order else #tabs + 1

			local button = Util.create("TextButton", {
				Name = name,
				AutoButtonColor = false,
				BorderSizePixel = 0,
				Font = Enum.Font.GothamMedium,
				LayoutOrder = order,
				Size = UDim2.new(1, 0, 0, 34),
				Text = name,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = sidebar,
			})
			Util.corner(button, 8)
			Util.padding(button, 0, 8, 0, 12)

			local page = Util.create("ScrollingFrame", {
				Name = name,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				ScrollBarThickness = 3,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Size = UDim2.fromScale(1, 1),
				Visible = false,
				Parent = pages,
			})
			theme:Bind(page, { ScrollBarImageColor3 = "TextMuted" })
			Util.list(page, 8)
			Util.padding(page, 12, 14, 12, 12)

			local entry: TabEntry = { button = button, page = page }
			table.insert(tabs, entry)

			maid:Give(button.Activated:Connect(function()
				selectTab(entry)
			end))
			maid:Give(button.MouseEnter:Connect(function()
				if entry ~= selectedTab then
					button.BackgroundTransparency = 0
				end
			end))
			maid:Give(button.MouseLeave:Connect(function()
				if entry ~= selectedTab then
					button.BackgroundTransparency = 1
				end
			end))

			local tab: any = table.clone(Container.new(ctx, page))
			tab.Select = function(_tabSelf: any)
				selectTab(entry)
			end

			if not selectedTab then
				selectTab(entry)
			else
				renderTabs()
			end
			return tab :: Types.Tab
		end,
		SetTheme = function(_self: any, newTheme: string | Theme.PartialPalette)
			theme:Set(newTheme)
		end,
		GetTheme = function(_self: any): string
			return theme:GetName()
		end,
		Notify = function(_self: any, notifyOptions: Types.NotifyOptions)
			notifications:Notify(notifyOptions)
		end,
		SetVisible = function(_self: any, visible: boolean)
			gui.Enabled = visible
		end,
		Toggle = function(_self: any)
			gui.Enabled = not gui.Enabled
		end,
		Minimize = function(_self: any)
			setMinimized(true)
		end,
		Restore = function(_self: any)
			setMinimized(false)
		end,
		Center = function(_self: any)
			moved = false
			center()
		end,
		Destroy = function(_self: any)
			destroy()
		end,
	}
	return window
end

return Window
