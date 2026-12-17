# TQT MOD v2 — Dark Neon RGB

An iOS floating-interface module for authorized test applications.

## Included
- Floating TQT button with animated RGB border
- Drag-and-drop positioning
- Home, Visual, Tools and Settings tabs
- Switches and slider controls
- Preferences persisted with `NSUserDefaults`
- GitHub Actions ARM64 build

## Build on GitHub
1. Create a repository named `TQT-MOD-V2`.
2. Upload this repository's files to the `main` branch.
3. Open **Actions**.
4. Select **TQT MOD v2 - iOS Dylib**.
5. Select **Run workflow**.
6. After a successful run, download artifact `TQT-MOD-v2-iOS-ARM64`.

The artifact contains `libTQTMod.dylib`.

## Integration contract
The dylib exports:

```objc
void TQTInstallMenu(UIWindow *window);
```

An authorized host app must load the library and call this function on its main UI thread after it has a valid `UIWindow`.

This repository builds an ARM64 iOS device binary with an iOS 15.0 deployment target. ARM64e devices can generally execute ARM64 binaries, but this does not produce a separate ARM64e slice.

## Important limitations
- The output is an unsigned build artifact, not a ready-to-install IPA.
- The library does not inject itself into other apps.
- The host app must embed/load and sign the library under Apple's applicable code-signing rules.
- This project is for apps you own or are authorized to test. It does not modify PUBG Mobile or implement cheats, anti-cheat bypasses, or ban evasion.
