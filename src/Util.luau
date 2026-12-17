--!strict
-- Util: instance construction, tweening and small helpers shared by components.

local TweenService = game:GetService("TweenService")

local Util = {}

local TWEEN_FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_MEDIUM = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

Util.TweenFast = TWEEN_FAST
Util.TweenMedium = TWEEN_MEDIUM

-- Build an Instance: `Util.create("Frame", { Size = ..., Parent = ... }, { child, child })`.
-- `Parent` is applied last so the property sets don't trigger extra replication/layout work.
function Util.create(className: string, properties: { [string]: any }?, children: { Instance }?): any
	local instance = Instance.new(className) :: any
	local parent: Instance? = nil
	if properties then
		for key, value in properties do
			if key == "Parent" then
				parent = value
			else
				instance[key] = value
			end
		end
	end
	if children then
		for _, child in children do
			child.Parent = instance
		end
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

function Util.tween(instance: Instance, info: TweenInfo, goal: { [string]: any }): Tween
	local tween = TweenService:Create(instance, info, goal)
	tween:Play()
	return tween
end

function Util.corner(parent: Instance, radius: number): UICorner
	return Util.create("UICorner", { CornerRadius = UDim.new(0, radius), Parent = parent })
end

function Util.padding(parent: Instance, top: number, right: number, bottom: number, left: number): UIPadding
	return Util.create("UIPadding", {
		PaddingTop = UDim.new(0, top),
		PaddingRight = UDim.new(0, right),
		PaddingBottom = UDim.new(0, bottom),
		PaddingLeft = UDim.new(0, left),
		Parent = parent,
	})
end

function Util.list(parent: Instance, gap: number): UIListLayout
	return Util.create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap),
		Parent = parent,
	})
end

function Util.stroke(parent: Instance, thickness: number): UIStroke
	return Util.create("UIStroke", {
		Thickness = thickness,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

-- Soft drop shadow. UIShadow is a newer class, so a failure here must never break the UI.
function Util.tryShadow(parent: Instance, blur: number, transparency: number): Instance?
	local ok, shadow = pcall(function()
		local instance = Instance.new("UIShadow") :: any
		instance.Color = Color3.new(0, 0, 0)
		instance.Transparency = transparency
		instance.BlurRadius = UDim.new(0, blur)
		instance.Offset = UDim2.fromOffset(0, 4)
		instance.Parent = parent
		return instance
	end)
	if ok then
		return shadow
	end
	return nil
end

function Util.clamp01(value: number): number
	return math.clamp(value, 0, 1)
end

-- How many decimal places an increment needs (1 -> 0, 0.5 -> 1, 0.05 -> 2).
function Util.decimalsFor(increment: number): number
	if increment <= 0 then
		return 2
	end
	local decimals = 0
	local step = increment
	while math.abs(step - math.round(step)) > 1e-9 and decimals < 6 do
		step *= 10
		decimals += 1
	end
	return decimals
end

-- Round `value` to the nearest multiple of `increment`, then clamp to [min, max].
-- The result is rounded to the increment's precision so callbacks never see float noise
-- like 0.15000000000000002.
function Util.snap(value: number, min: number, max: number, increment: number): number
	if increment > 0 then
		value = min + math.round((value - min) / increment) * increment
		value = tonumber(string.format(`%.{Util.decimalsFor(increment)}f`, value)) or value
	end
	return math.clamp(value, min, max)
end

-- Format a number using the precision of `increment` (e.g. 0.30000000000000004 -> "0.3").
function Util.formatNumber(value: number, increment: number): string
	return string.format(`%.{Util.decimalsFor(increment)}f`, value)
end

function Util.mergeOptions(defaults: { [string]: any }, options: { [string]: any }?): { [string]: any }
	local merged = table.clone(defaults)
	if options then
		for key, value in options do
			merged[key] = value
		end
	end
	return merged
end

return Util
