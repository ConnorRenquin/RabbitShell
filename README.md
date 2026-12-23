# Resources
- Quickshell Site : https://quickshell.org/
- QML Language Reference : https://quickshell.org/docs/v0.1.0/guide/qml-language/
- Qt : https://doc.qt.io/


# About

https://github.com/user-attachments/assets/d5c31a74-d0c8-446a-aec3-19b4b3e868f4


This shell was built to be extremely minimal/hackable. Each file has the goal of being relevantly small and to-the-point, with basic styling to make things look pretty. Each item is intended to be modular. You can remove more or less any of 
the modules in `shell.qml` and have the rest of it work. Don't like a thing? Remove it! 

# Handles
-  Polkit
- Clipboard Management (Text only)
  - Images sometime in the future
- App Launcher
- Lock Screen

# Overview
`/` - This area contains all the core functional modules, as well as `shell.qml`
`/Services` - Primarily singletons with a few helper classes to help manage core systems
  - `PatchBay.qml` - Used to easily pass signals between components. e.g. NotificationWidget and the 
  NotificationManager
  - `Utils.qml & Time.qml` - These classes have the most dependents
`/Settings` - Just basic styling Settings. Similarly implemented like TailwindCSS
`/Components` - A few basic components to use throughout the project

# Install
1. In your `.config` clone this repo and rename it `quickshell`
2. Download the Dependenies in the dependency section.
4. Copy and import the `./quickshell.conf` file into your hyprland config.
- This file contains the defaulted keybinds.
- You can test it out before hand by running `quickshell` in your terminal

# Settings

Settings are grouped into Personalization, Shell, System, and Help. Existing
preference keys and saved values are retained. Wallpaper selection and transitions
live under **Wallpaper**; image-based palette generation and advanced color editing
live under **Themes**. Use Tab to move between controls and Ctrl+Tab / Ctrl+Shift+Tab
to move between pages.

Folder and image browsing run a small Quickshell helper using Qt's
`xdgdesktopportal` platform integration. The desktop portal selects the picker
backend (for example KDE), respecting your portal configuration rather than the
main shell's Qt theme. The Qt portal plugin and a working file-chooser portal
backend must be installed. No global platform-theme or portal preferences are
overridden, and the main shell does not need to restart to use the helper.

Implementation:
- `Settings/Settings.qml`: registration, values, and persistence.
- `Settings/SettingsCatalog.js`: labels, sections, categories, ranges, and new defaults.
- `Modules/SettingsMenu/SettingsViews/Components`: shared page layouts and editors.
- `Services/ThemeService.qml`, `WallpaperService.qml`, and `DisplayConfig.qml`:
  asynchronous system operations, status, and display rollback.

Run the isolated settings checks with:

```sh
python3 TestScripts/test-settings.py
```

These require Python 3 and Quickshell. They use a temporary config and stub system
commands, covering preference restoration, special-character filenames, async theme
operations, display-config preservation/backups, and all pages at two window sizes.
They do not apply changes to your running desktop.

Manual checks on your desktop:
- Browse for a wallpaper folder and a theme source image; verify the expected
  system picker appears, cancellation changes nothing, and Settings stays open.
- Apply a wallpaper and generate a theme with `awww` and Matugen installed.
- Preview a display change and check both keeping it and the 15-second rollback.

# Dependenies
- `ttf-roboto-mono-nerd` or another nerd font. You can configure this in the settings menu. 

```sh
hyprland
quickshell-git
pipewire
polkit
awww
hypridle
ttf-roboto-mono-nerd
```

# Nix

## flake

```nix
{
  inputs = {
    rabbit-shell = {
      url = "github:ConnorRenquin/RabbitShell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

## pkg

```nix
{
  environment.systemPackages = with pkgs; [
    inputs.rabbit-shell.packages.${pkgs.stdenv.hostPlatform.system}.default
  };
}
```
