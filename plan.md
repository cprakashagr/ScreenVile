# Plan: Vile Privacy Suite

Vile is a professional-grade privacy protection suite designed to shield your screen content from prying eyes.

## 1. Vile for Browser (Chrome/Safari)
- **Features**: Flipboard animation, line-by-line "Sneak" reveal, configurable line depth.
- **Tech**: JavaScript/CSS injection via Manifest V3.

## 2. Vile for macOS
- **Mission**: Apply a system-wide privacy shield over the entire desktop, excluding the Menu Bar.
- **Features**:
  - **Global Blur**: A "frosted glass" overlay that covers all windows and the desktop.
  - **Menu Bar Exclusion**: The Menu Bar remains clear for easy access to system stats and the Vile control icon.
  - **Radial Sneak Mode**: A "flashlight" effect that follows the mouse, revealing a clear circular area.
  - **Configurable Radius**: Adjust the size of the reveal circle from the Menu Bar menu.
  - **Toggle Animation**: Smooth fade-in/out when enabling the shield.

### Architecture (macOS)
- **Language**: Swift (Native AppKit).
- **Overlay**: A high-level `NSWindow` (`.screenSaver` level) that is ignored by mouse clicks (pass-through) except for the "Sneak" logic.
- **Visual Effect**: `NSVisualEffectView` with `behindWindow` material for the native macOS blur look.
- **Masking**: A `CAShapeLayer` mask on the blur view, updated on `mouseMoved` events to create the radial reveal.
- **Status Item**: A Menu Bar icon to toggle the shield and adjust settings.

## Implementation Steps (macOS)
1. **Swift Project Setup**: Create the core application delegate and status bar menu.
2. **Overlay Window**: Implement the full-screen, non-interactive blurred window.
3. **Radial Mask logic**: Track global mouse coordinates and update the mask position/size.
4. **Settings Integration**: Connect the Menu Bar slider/options to the mask properties.
5. **Permissions**: Handle necessary "Accessibility" or "Screen Recording" prompts if required for specific overlay behaviors.
