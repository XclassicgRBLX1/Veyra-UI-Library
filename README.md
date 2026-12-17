# Veyra

A lightweight, themeable UI library for Roblox, written in strict Luau.

Veyra builds a draggable window with tabs, sections and a set of ready-made controls (buttons, toggles, sliders, dropdowns, text inputs, keybinds), plus toast notifications and four built-in themes. It creates every instance from code, so there are no assets to upload and no models to insert.

- Strict Luau with exported types, so you get autocomplete and type checking for every option
- Four themes (Dark, Light, Ocean, Rose) and custom palettes, switchable live
- Touch friendly: the window scales down to fit small screens, and sliders lock page scrolling while you drag
- Clean teardown: every connection is owned and released when a control or window is destroyed
- Client-side only, with no dependencies

> **Status:** v1.0.0. It was written against current Roblox APIs but has not been playtested in Studio yet. If something looks off in your place, please open an issue.

---

## Installation

Veyra lives in `ReplicatedStorage` as a ModuleScript named `Veyra`, and you require it from a **LocalScript**.

### Option A: Rojo (recommended)

1. Install [Rojo](https://rojo.space/docs/v7/getting-started/installation/) (the VS Code extension or the CLI) and the Rojo plugin for Roblox Studio. Use a recent Rojo 7.x release (it needs to understand `.luau` files).
2. Clone this repo:
   ```bash
   git clone https://github.com/XclassicgRBLX1/Veyra-UI-Library.git
   cd Veyra-UI-Library
   ```
3. Try the demo:
   ```bash
   rojo serve demo.project.json
   ```
   In Studio, open a Baseplate, click **Rojo** in the Plugins tab, then **Connect**. Press **Play**. A Veyra window appears with every control.

   Or build a place file instead of live syncing:
   ```bash
   rojo build demo.project.json -o Veyra-Demo.rbxl
   ```
4. To use Veyra in your own game, sync the `src` folder into `ReplicatedStorage.Veyra`. In your own `default.project.json`:
   ```json
   {
     "name": "MyGame",
     "tree": {
       "$className": "DataModel",
       "ReplicatedStorage": {
         "$className": "ReplicatedStorage",
         "Veyra": { "$path": "path/to/Veyra-UI-Library/src" }
       }
     }
   }
   ```

To get a single model file, run `rojo build default.project.json -o Veyra.rbxm`. Drag the `.rbxm` into Studio, then move the `Veyra` ModuleScript into `ReplicatedStorage`.

### Option B: Manual (no Rojo)

Recreate this tree in Studio and paste each file's contents from `src/`. Folder names are case sensitive.

```
ReplicatedStorage
└── Veyra                 (ModuleScript)  <- src/init.luau
    ├── Signal            (ModuleScript)  <- src/Signal.luau
    ├── Maid              (ModuleScript)  <- src/Maid.luau
    ├── Util              (ModuleScript)  <- src/Util.luau
    ├── Theme             (ModuleScript)  <- src/Theme.luau
    ├── Types             (ModuleScript)  <- src/Types.luau
    ├── Notifications     (ModuleScript)  <- src/Notifications.luau
    ├── Window            (ModuleScript)  <- src/Window.luau
    └── Components        (Folder)
        ├── Common        (ModuleScript)  <- src/Components/Common.luau
        ├── Button        (ModuleScript)  <- src/Components/Button.luau
        ├── Toggle        (ModuleScript)  <- src/Components/Toggle.luau
        ├── Slider        (ModuleScript)  <- src/Components/Slider.luau
        ├── Dropdown      (ModuleScript)  <- src/Components/Dropdown.luau
        ├── TextInput     (ModuleScript)  <- src/Components/TextInput.luau
        ├── Keybind       (ModuleScript)  <- src/Components/Keybind.luau
        ├── Text          (ModuleScript)  <- src/Components/Text.luau
        └── Container     (ModuleScript)  <- src/Components/Container.luau
```

Steps:

1. In **ReplicatedStorage**, insert a **ModuleScript** and name it `Veyra`. Paste `src/init.luau` into it.
2. Insert the seven ModuleScripts (`Signal`, `Maid`, `Util`, `Theme`, `Types`, `Notifications`, `Window`) **inside** `Veyra` and paste their files.
3. Insert a **Folder** named `Components` inside `Veyra`, then insert the nine component ModuleScripts inside that folder.
4. Insert a **LocalScript** in **StarterPlayer > StarterPlayerScripts** and paste `examples/Demo.client.luau`.
5. Press **Play**.

### Option C: Wally

`wally.toml` is included, but Veyra is **not published** to the Wally registry yet. If you fork the repo you can change the scope in `wally.toml` and publish it under your own account.

---

## Quick start

Put this in a **LocalScript** (for example in `StarterPlayerScripts`):

```luau
--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Veyra = require(ReplicatedStorage:WaitForChild("Veyra"))

local window = Veyra.CreateWindow({
	Title = "My Game",
	Subtitle = "v1.0",
	Theme = "Dark",
})

local tab = window:AddTab("Main")

tab:AddButton({
	Text = "Say hello",
	Callback = function()
		window:Notify({ Title = "Hello!", Content = "Veyra is working.", Type = "Success" })
	end,
})

tab:AddToggle({
	Text = "Auto collect",
	Default = false,
	Flag = "AutoCollect",
	Callback = function(enabled)
		print("Auto collect:", enabled)
	end,
})

tab:AddSlider({ Text = "Speed", Min = 0, Max = 100, Default = 50, Suffix = "%", Flag = "Speed" })
```

Press **RightShift** to hide or show the window (change it with `ToggleKey`).

---

## API reference

### `Veyra`

| Member | Description |
|---|---|
| `Veyra.CreateWindow(options?) -> Window` | Creates a window with its own `ScreenGui`. |
| `Veyra.Notify(options)` | Shows a toast without a window (uses the Dark theme). |
| `Veyra.Themes` | Table of the built-in palettes, by name. |
| `Veyra.Version` | Library version string. |
| `Veyra.Signal` | The signal class used for `Changed` events. |

### `WindowOptions`

| Option | Type | Default | Description |
|---|---|---|---|
| `Title` | `string?` | `"Veyra"` | Title bar text. |
| `Subtitle` | `string?` | none | Muted text next to the title. |
| `Theme` | `string \| PartialPalette?` | `"Dark"` | Preset name or custom palette. |
| `Size` | `Vector2?` | `580 x 400` | Window size in pixels. It scales down on small screens. |
| `ToggleKey` | `Enum.KeyCode?` | `RightShift` | Show/hide key. Use `Enum.KeyCode.Unknown` to disable. |
| `Draggable` | `boolean?` | `true` | Drag by the title bar. |
| `Parent` | `Instance?` | `PlayerGui` | Where the `ScreenGui` is created. |

### `Window`

| Method / field | Description |
|---|---|
| `window:AddTab(name, options?) -> Tab` | Adds a sidebar tab. The first tab is selected automatically. |
| `window:SetTheme(nameOrPalette)` | Re-skins the whole window live. |
| `window:GetTheme() -> string` | Current theme name (`"Custom"` for a custom palette). |
| `window:Notify(options)` | Shows a toast in this window's theme. Toasts still appear while the window is hidden. |
| `window:SetVisible(bool)` / `window:Toggle()` | Show or hide. |
| `window:Minimize()` / `window:Restore()` | Collapse to the title bar. |
| `window:Center()` | Re-center the window. |
| `window:Destroy()` | Remove the window and release all connections. |
| `window.Flags` | Table of current control values, keyed by each control's `Flag`. |
| `window.Destroyed` | Signal fired when the window is destroyed. |

### Tabs and sections

`Tab` and `Section` share the same `Add*` methods. `tab:AddSection("Title")` returns a section with a small heading; add controls to it exactly as you would to a tab.

| Method | Options |
|---|---|
| `AddButton` | `Text`, `Style` (`"Primary"` / `"Secondary"` / `"Danger"`), `Callback` |
| `AddToggle` | `Text`, `Description?`, `Default?`, `Flag?`, `Callback(value)` |
| `AddSlider` | `Text`, `Min`, `Max`, `Default?`, `Increment?`, `Suffix?`, `Flag?`, `Callback(value)` |
| `AddDropdown` | `Text`, `Options`, `Default?`, `Multi?`, `Flag?`, `Callback(value)` |
| `AddTextInput` | `Text`, `Placeholder?`, `Default?`, `Numeric?`, `ClearOnFocus?`, `MaxLength?`, `Flag?`, `Callback(value, enterPressed)` |
| `AddKeybind` | `Text`, `Default?`, `Flag?`, `Callback(keyCode)`, `OnPressed()` |
| `AddLabel` | `Text`, `Muted?` |
| `AddParagraph` | `Title`, `Content` |
| `AddDivider` | none |
| `AddSection` | `title` (string argument) |

Tabs also have `tab:Select()` to switch to them in code, and `AddTab` takes `{ Order = number }` to control sidebar order. Tabs and sections do not have `SetVisible` or `Destroy`; use their `.Instance` if you need to hide or remove one.

Every control returns an object. Common members:

| Member | Controls | Description |
|---|---|---|
| `control.Instance` | all | The root `GuiObject`. |
| `control:Get()` | Toggle, Slider, Dropdown, TextInput, Keybind | Current value. A multi dropdown returns `{string}`. |
| `control:Set(value, silent?)` | Toggle, Slider, Dropdown, TextInput, Keybind | Set the value. Pass `true` as the second argument to skip callbacks. |
| `control.Changed` | Toggle, Slider, Dropdown, TextInput, Keybind | Signal: `control.Changed:Connect(function(value) ... end)`. |
| `control.Clicked` | Button | Signal fired on click. |
| `control.Pressed` | Keybind | Signal fired when the bound key is pressed. |
| `control:SetText(text)` | Button, Toggle, Label | Change the label text. |
| `control:SetEnabled(bool)` | Button | Enable or disable clicks. |
| `control:SetOptions(list)` | Dropdown | Replace the option list. Duplicate names are dropped. |
| `control:Open()` / `control:Close()` | Dropdown | Expand or collapse the list. |
| `control:SetVisible(bool)` | all | Show or hide. |
| `control:Destroy()` | all | Remove the control. |

### Notifications

```luau
window:Notify({
	Title = "Saved",
	Content = "Your settings were saved.", -- optional
	Duration = 4,                          -- optional, seconds
	Type = "Success",                      -- "Info" | "Success" | "Warning" | "Error"
})
```

Toasts stack in the bottom-right corner (up to five at once). Click one to dismiss it early.

---

## Theming

Switch presets at any time. All existing controls update immediately:

```luau
window:SetTheme("Ocean") -- "Dark" | "Light" | "Ocean" | "Rose"
```

Pass a table to override individual colors. Anything you leave out falls back to the Dark preset:

```luau
window:SetTheme({
	Accent = Color3.fromRGB(255, 140, 0),
	AccentText = Color3.fromRGB(20, 20, 20),
})
```

Palette keys: `Background`, `Surface`, `SurfaceHover`, `Elevated`, `Accent`, `AccentText`, `Text`, `TextMuted`, `Stroke`, `Success`, `Warning`, `Danger`.

---

## Flags

Give a control a `Flag` and its value is mirrored into `window.Flags` (including `Set(value, true)` calls that skip callbacks), so you can read settings anywhere without holding onto the control. A destroyed control leaves its last value in `Flags`.

```luau
tab:AddToggle({ Text = "Auto collect", Flag = "AutoCollect" })

task.spawn(function()
	while true do
		if window.Flags.AutoCollect then
			-- do the thing
		end
		task.wait(0.5)
	end
end)
```

---

## Notes

- **Client only.** `CreateWindow` and `Notify` error if called from a server `Script`. UI runs on the client, so treat everything it sends as untrusted: validate every `RemoteEvent` on the server.
- **Fonts.** Veyra uses the Gotham font family from `Enum.Font`.
- **Shadows.** The window uses the native `UIShadow` instance when your Studio and client support it, and skips it quietly otherwise.
- **Saving settings.** `window.Flags` is in-memory only. To persist it, send the table to your server and save it with a DataStore.

## Project layout

```
Veyra-UI-Library/
├── default.project.json    Rojo project for the library only
├── demo.project.json       Rojo project: library + demo LocalScript
├── wally.toml              Wally package manifest (not published)
├── src/
│   ├── init.luau           Public API (Veyra)
│   ├── Window.luau         Window, tabs, dragging, scaling
│   ├── Theme.luau          Palettes and live re-theming
│   ├── Notifications.luau  Toasts
│   ├── Signal.luau, Maid.luau, Util.luau, Types.luau
│   └── Components/         Button, Toggle, Slider, Dropdown, TextInput, Keybind, Text, Container, Common
└── examples/
    └── Demo.client.luau    Every control in one window
```

## License

MIT. See [LICENSE](LICENSE).
