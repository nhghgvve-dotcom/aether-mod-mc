# Among Us: CHAOS MENU

An unofficial iOS companion app for creating, saving, and sharing **private-lobby house-rule presets**.

> **Important:** This repository does not contain Among Us code, game assets, an injected menu, or a modified game IPA. The app works independently: it lets a host create a ruleset and export it as JSON to share with friends. It does not alter matchmaking or give advantages in public games.

## What works in this first build

- Create and edit a private-lobby rules preset.
- Choose a preset name, player speed multiplier, and discussion/voting settings.
- Toggle optional house rules.
- Save presets locally on the device.
- Export a preset as a shareable JSON file.

## Build

Open `ios/ChaosMenu.xcodeproj` in Xcode 16 or newer, select the `ChaosMenu` scheme, and build for an iOS Simulator or a connected iPhone.

The GitHub Actions workflow builds the app for the iOS Simulator on every push and pull request. A signed, installable IPA requires an Apple Developer signing setup and must be built through Xcode with valid signing credentials.

## Project layout

- `ios/ChaosMenu/` — SwiftUI app source.
- `.github/workflows/ios-build.yml` — simulator build check.

## Compatibility and permissions

Among Us is a trademark of Innersloth. This is an independent fan-made companion project and is not affiliated with or endorsed by Innersloth. Do not bundle or redistribute the game's proprietary files.

## License

MIT
