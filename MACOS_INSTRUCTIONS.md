# How to Run Vile for macOS

This project is a native Swift application that provides a system-wide privacy blur with a "Sneak" (flashlight) reveal effect.

## Prerequisites
- A Mac running macOS 12.0 or later.
- **Xcode** installed (available on the Mac App Store).

## Loading the Project in Xcode

1. **Open Xcode.**
2. **Select "Open another project..."** from the welcome screen or go to `File > Open...` in the menu bar.
3. **Navigate to the `macos/Vile` folder** in this project.
4. **Select the `Package.swift` file** and click "Open".
5. Xcode will automatically resolve the project structure.

## Running the Application

1. **Wait for SPM to load**: You'll see "Resolving Packages" in the top bar. Wait until it finishes.
2. **Select the Scheme**: In the top bar of Xcode, ensure "Vile" is selected as the target next to the play button.
3. **Click the "Run" button (Play icon)** or press `Cmd + R`.

## Usage Instructions

1. **Menu Bar Icon**: Once running, a "V" icon will appear in your macOS Menu Bar.
2. **Enable Shield**: Click the Menu Bar icon and select **"Enable Privacy Shield"**. Your entire screen (below the menu bar) will become blurred.
3. **Sneak Mode**: Move your mouse. A clear radial "flashlight" will follow your cursor, revealing the content beneath.
4. **Adjust Radius**: Change the size of the reveal area via the **"Sneak Radius"** submenu.
5. **Transparency/Interaction**: The blur overlay is non-interactive. You can still click through it to interact with apps, folders, and windows as usual.

## Permissions (First Run)
If the app doesn't follow your mouse correctly, macOS might require you to grant it **Accessibility** or **Input Monitoring** permissions in `System Settings > Privacy & Security`.
