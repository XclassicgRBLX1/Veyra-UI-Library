--!strict
-- Types: public option and control types. Import with:
--   local Veyra = require(ReplicatedStorage.Veyra)
--   local options: Veyra.ButtonOptions = { Text = "Go" }

local Signal = require(script.Parent.Signal)
local Theme = require(script.Parent.Theme)

-- Passed to every component constructor. Not part of the public API.
export type Context = {
	Theme: Theme.ThemeManager,
	Flags: { [string]: any },
	-- Window pages call this while a slider is dragged so touch drags don't also scroll the page.
	LockScroll: (locked: boolean) -> (),
	-- Set by Keybind while it is waiting for a key, so the window's own hotkey ignores that press.
	Capture: { Active: boolean, Consumed: InputObject? },
}

-- Options ---------------------------------------------------------------------------------------

export type ButtonOptions = {
	Text: string,
	Style: ("Primary" | "Secondary" | "Danger")?,
	Callback: (() -> ())?,
}

export type ToggleOptions = {
	Text: string,
	Description: string?,
	Default: boolean?,
	Flag: string?,
	Callback: ((value: boolean) -> ())?,
}

export type SliderOptions = {
	Text: string,
	Min: number,
	Max: number,
	Default: number?,
	Increment: number?,
	Suffix: string?,
	Flag: string?,
	Callback: ((value: number) -> ())?,
}

export type DropdownOptions = {
	Text: string,
	Options: { string },
	Default: (string | { string })?,
	Multi: boolean?,
	Flag: string?,
	Callback: ((value: any) -> ())?,
}

export type TextInputOptions = {
	Text: string,
	Placeholder: string?,
	Default: string?,
	Numeric: boolean?,
	ClearOnFocus: boolean?,
	MaxLength: number?,
	Flag: string?,
	Callback: ((value: any, enterPressed: boolean) -> ())?,
}

export type KeybindOptions = {
	Text: string,
	Default: Enum.KeyCode?,
	Flag: string?,
	-- Fires when the user binds a new key.
	Callback: ((keyCode: Enum.KeyCode) -> ())?,
	-- Fires every time the bound key is pressed.
	OnPressed: (() -> ())?,
}

export type LabelOptions = {
	Text: string,
	Muted: boolean?,
}

export type ParagraphOptions = {
	Title: string,
	Content: string,
}

export type NotifyOptions = {
	Title: string,
	Content: string?,
	Duration: number?,
	Type: ("Info" | "Success" | "Warning" | "Error")?,
}

export type TabOptions = {
	Order: number?,
}

export type WindowOptions = {
	Title: string?,
	Subtitle: string?,
	Theme: (string | Theme.PartialPalette)?,
	Size: Vector2?,
	ToggleKey: Enum.KeyCode?,
	Draggable: boolean?,
	Parent: Instance?,
}

-- Controls --------------------------------------------------------------------------------------

export type ControlBase = {
	Instance: GuiObject,
	SetVisible: (self: ControlBase, visible: boolean) -> (),
	Destroy: (self: ControlBase) -> (),
}

export type Button = {
	Instance: GuiObject,
	Clicked: Signal.Signal,
	SetText: (self: Button, text: string) -> (),
	SetEnabled: (self: Button, enabled: boolean) -> (),
	SetVisible: (self: Button, visible: boolean) -> (),
	Destroy: (self: Button) -> (),
}

export type Toggle = {
	Instance: GuiObject,
	Changed: Signal.Signal,
	Get: (self: Toggle) -> boolean,
	Set: (self: Toggle, value: boolean, silent: boolean?) -> (),
	SetText: (self: Toggle, text: string) -> (),
	SetVisible: (self: Toggle, visible: boolean) -> (),
	Destroy: (self: Toggle) -> (),
}

export type Slider = {
	Instance: GuiObject,
	Changed: Signal.Signal,
	Get: (self: Slider) -> number,
	Set: (self: Slider, value: number, silent: boolean?) -> (),
	SetVisible: (self: Slider, visible: boolean) -> (),
	Destroy: (self: Slider) -> (),
}

export type Dropdown = {
	Instance: GuiObject,
	Changed: Signal.Signal,
	Get: (self: Dropdown) -> any,
	Set: (self: Dropdown, value: string | { string }, silent: boolean?) -> (),
	SetOptions: (self: Dropdown, options: { string }) -> (),
	Open: (self: Dropdown) -> (),
	Close: (self: Dropdown) -> (),
	SetVisible: (self: Dropdown, visible: boolean) -> (),
	Destroy: (self: Dropdown) -> (),
}

export type TextInput = {
	Instance: GuiObject,
	Changed: Signal.Signal,
	Get: (self: TextInput) -> any,
	Set: (self: TextInput, value: string | number, silent: boolean?) -> (),
	SetVisible: (self: TextInput, visible: boolean) -> (),
	Destroy: (self: TextInput) -> (),
}

export type Keybind = {
	Instance: GuiObject,
	Changed: Signal.Signal,
	Pressed: Signal.Signal,
	Get: (self: Keybind) -> Enum.KeyCode,
	Set: (self: Keybind, keyCode: Enum.KeyCode, silent: boolean?) -> (),
	SetVisible: (self: Keybind, visible: boolean) -> (),
	Destroy: (self: Keybind) -> (),
}

export type Label = {
	Instance: GuiObject,
	SetText: (self: Label, text: string) -> (),
	SetVisible: (self: Label, visible: boolean) -> (),
	Destroy: (self: Label) -> (),
}

export type Container = {
	Instance: GuiObject,
	AddButton: (self: Container, options: ButtonOptions) -> Button,
	AddToggle: (self: Container, options: ToggleOptions) -> Toggle,
	AddSlider: (self: Container, options: SliderOptions) -> Slider,
	AddDropdown: (self: Container, options: DropdownOptions) -> Dropdown,
	AddTextInput: (self: Container, options: TextInputOptions) -> TextInput,
	AddKeybind: (self: Container, options: KeybindOptions) -> Keybind,
	AddLabel: (self: Container, options: LabelOptions) -> Label,
	AddParagraph: (self: Container, options: ParagraphOptions) -> ControlBase,
	AddDivider: (self: Container) -> ControlBase,
	AddSection: (self: Container, title: string) -> Container,
}

export type Tab = Container & {
	Select: (self: Tab) -> (),
}

export type Window = {
	Flags: { [string]: any },
	Destroyed: Signal.Signal,
	AddTab: (self: Window, name: string, options: TabOptions?) -> Tab,
	SetTheme: (self: Window, theme: string | Theme.PartialPalette) -> (),
	GetTheme: (self: Window) -> string,
	Notify: (self: Window, options: NotifyOptions) -> (),
	SetVisible: (self: Window, visible: boolean) -> (),
	Toggle: (self: Window) -> (),
	Minimize: (self: Window) -> (),
	Restore: (self: Window) -> (),
	Center: (self: Window) -> (),
	Destroy: (self: Window) -> (),
}

return {}
