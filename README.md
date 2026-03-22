# Theme Control Finder

A **Godot 4** editor plugin that lists every `Control` that customizes appearance through a **Theme** resource, a **theme type variation**, or **per-control theme overrides** (colors, constants, fonts, sizes, icons, styleboxes).

Use it to quickly find and jump to controls that affect theming without hunting through the scene tree.

![image.png](./doc/showcase.gif)

## Requirements

- **Godot 4.x** 

## Installation

1. Copy the `addons/theme_control_finder` folder into your project’s `addons/` directory (so the path is `res://addons/theme_control_finder/`).
- Alternatively, you can add a git submodule to your project's root directory, as long as the addon's path is `addons/theme_control_finder`.
2. Open **Project → Project Settings → Plugins**.
3. Enable **Theme Control Finder**.

## Usage

1. Open or switch to a scene in the editor, presumably a UI control scene.
2. Find the **Theme Finder** dock (default placement: **right dock, bottom slot**).
3. The list refreshes when the **edited scene changes**. Each row shows the control’s path from the scene root and tags such as `Theme`, `variation:…`, and/or `overrides`.
4. **Click** a row (or double-click) to **select that control** in the Scene dock and **focus it in the Inspector** so you can edit theme and overrides.
5. Click **Refresh** if you changed theme or overrides in the current scene without switching scenes—the plugin does not rescan every frame, so manual refresh keeps work efficient.

## License

This project is licensed under the **MIT License**. See [LICENSE](LICENSE).
