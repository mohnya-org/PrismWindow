<p align="center">
  <img src="Resources/AppIcon.png" width="96" alt="">
</p>

<h1 align="center">Prism Window</h1>

<p align="center">
  Give each Mac app a home display.<br>
  Move the focused window from the menu bar, or let a rule place it when you switch apps.
</p>

<p align="center">
  <a href="https://github.com/mohnya-org/PrismWindow/releases/latest"><strong>Download for macOS</strong></a>
  &nbsp;·&nbsp; macOS 14 or later
</p>

## Move a window from the menu bar

Open Prism Window from the menu bar and click a display in the map. The map mirrors your monitor arrangement, so moving a window to the lower screen is as simple as clicking the lower rectangle. With **Auto-apply rules on focus** enabled, a move also saves that destination for the focused app.

<p align="center">
  <img src="docs/screenshots/menu-bar.png" width="400" alt="Prism Window menu bar panel with Zed on the upper display and a second display below it">
</p>

## Give an app a rule

Open **Settings… → Rules**, select an app in the sidebar, then click its destination display. Choose **Fullscreen** if you want the app to fill that screen. In the setup below, switching to Zed places its window fullscreen on the Dell monitor, while Discord is assigned to the Sidecar display.

![Rules settings showing Zed selected, Fullscreen enabled, and apps assigned to the Dell and Sidecar displays](docs/screenshots/settings.png)

Rules belong to a **profile** for the connected display arrangement. Keep a Work and a Presentation profile for the same desk, then switch profiles to change which rules apply. To clear just the focused app’s assignment, use the × on its display in the menu panel.

## Getting started

1. Download the latest release and open **Prism Window**. [GitHub Releases](https://github.com/mohnya-org/PrismWindow/releases/latest)
2. Click its menu bar icon and choose **Grant Access**. Enable Prism Window under **System Settings → Privacy & Security → Accessibility** so it can read and move windows. Everyday use requires only Accessibility.
3. Focus a window, open the menu panel again and click its destination display.

Official builds include **Automatically check for updates** and **Check for Updates…** in the menu panel.

## How fullscreen moves work

Prism Window uses the macOS Accessibility API to reposition and resize ordinary windows. For a fullscreen move, it exits fullscreen, moves the window, then re-enters fullscreen when the rule calls for it. macOS public APIs offer no direct transfer between fullscreen Spaces. Some apps restrict resizing or fullscreen changes, and Space transitions, Mission Control or Stage Manager can leave a momentary snapshot on the original display.

## Development

Quit any running copy of Prism Window, then build and open the app bundle. The bundle includes the Sparkle framework required at launch.

```sh
./scripts/build-app.sh
open ".build/release/Prism Window.app"
```

Local builds use ad-hoc signing and hide update controls unless an update feed is configured. Official builds use Developer ID signing and Apple notarization. Signing, notarization and update-feed instructions are in the [release guide](docs/RELEASING.md).

### Refresh the screenshots

With Prism Window running on macOS, focus the app you want to feature and run the following command. The script opens the menu panel, captures it, opens **Settings… → Rules** and captures the settings window. The images reflect your current apps, rules and display names.

```sh
swift scripts/capture-screenshots.swift
```

The capture terminal needs Accessibility to operate the controls and Screen Recording to save the two windows. Review the PNGs in `docs/screenshots/` before publishing.
