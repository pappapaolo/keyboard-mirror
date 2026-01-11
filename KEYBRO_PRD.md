# Keybro - Product Requirement Document (PRD)

**Version:** 1.0  
**Status:** Draft  
**Target Platform:** macOS (Native)  

---

## 1. Product Vision
**Keybro** is a premium, standalone macOS application that mirrors keyboard input on screen in real-time. It is designed for screen-casters, presenters, and keyboard enthusiasts who want a beautiful, native, and responsive way to visualize their keystrokes. 

Keybro aims to be the "Gold Standard" of keystroke visualizers—shedding the limitations of extension-based architectures (like Raycast) in favor of a robust, standalone native implementation.

## 2. Core Philosophy
1.  **Native & Independent:** A pure Swift/SwiftUI app. No dependencies on other launchers. Runs quietly in the background.
2.  **Liquid Glass Aesthetic:** A "wow" factor design using native macOS materials (UltraThinMaterial), vibrant colors, and physics-based interactions.
3.  **Frictionless Experience:** "It just works." Global hotkey to toggle. Smart permission handling. Menubar-only mode.
4.  **Privacy First:** Inputs are visualized locally and never stored.

## 3. Key Features

### 3.1. Native macOS Window
-   **Floating Overlay:** A transparent, click-through capable window that stays on top of other apps.
-   **Liquid Glass Design:** 
    -   *Background:* `ultraThinMaterial` heavily saturated with theme colors.
    -   *Rim Light:* Crisp linear gradient strokes for a 3D glass edge effect.
    -   *Animations:* Snappy physical response (Scale: 0.96 on press) and HDR text glow (Bloom effect).
    -   *Reference:* derived from previous `GlassKeyStyle.swift` prototypes.

### 3.2. Controls & Interaction
-   **Global Hotkey:** A user-configurable global shortcut (e.g., `Hyper+K` or `Cmd+Shift+K`) to instantly toggle visibility.
-   **Menubar App:** The app lives in the Menu Bar (Status Bar) with a discrete icon.
-   **Dock Hiding:** Option to run strictly as a background agent (no Dock icon) to keep the user's workspace clean.

### 3.3. Smart Permissions Engine
*User Requirement: "Has to either really ask for permissions or really bypass them."*
-   **Active Polling:** dedicated onboarding flow that actively checks for `Input Monitoring` permissions.
-   **Guide & Verify:** If permission is missing, the app actively opens System Settings to the correct page and waits for the user to toggle the switch, restarting itself if necessary to apply changes immediately.

### 3.4. Theming & Personalization
-   **Theme Engine:** Real-time switching between distinct visual themes.
    -   *Standard:* Color-coded finger zones.
    -   *Grayscale:* Minimalist black/white/silver.
    -   *Fire:* Warm reds, oranges, and yellows.
    -   *Vaporwave:* Cyan, magenta, and neon purples.
-   **Settings Panel:** A native macOS Settings window (`Cmd+,`) to control:
    -   Theme Selection.
    -   Toggle Audio/Sound Effects (Optional "Butter" sound engine).
    -   Launch at Login.

### 3.5. Audio Engine (Optional)
-   **Low-Latency Sound:** Satisfying "thock" or "click" sounds on keypress.
-   **Velocity Sensitivity:** (Hardware dependent) Subtle volume modulation based on typing speed/intensity if possible.

## 4. Technical Requirements

### 4.1. Architecture
-   **Language:** Swift 5.0+
-   **Framework:** SwiftUI (Lifecycle: `App`).
-   **Input Handling:** `CGEventTap` (CoreGraphics) for low-level global key interception.
-   **Windowing:** `NSPanel` subclass with `nonactivatingPanel` behavior to prevent stealing focus from the active typing application.

### 4.2. File Structure Proposal
```
Keybro/
├── App/
│   ├── KeybroApp.swift         # Main Entry point, MenuBar/Dock logic
│   ├── AppDelegate.swift       # Global event tap lifecycle
│   └── SettingsView.swift      # Preferences window
├── Core/
│   ├── InputMonitor.swift      # CGEventTap wrapper
│   └── PermissionManager.swift # Robust permission handling logic
├── UI/
│   ├── KeyboardView.swift      # Main Grid Proportions
│   ├── KeyView.swift           # Individual Key Component
│   └── Styles/
│       └── GlassKeyStyle.swift # The "Refined" Liquid Glass modifier
└── Resources/
    ├── Assets.xcassets         # App Icon, Menubar Icon
    └── Sounds/                 # Audio files
```

### 4.3. Deployment
-   **Self-Contained:** Must be built as a signed `.app` bundle to ensure permissions stick (solving the "Permission Loop" issue).
-   **Notarization:** Ready for standard macOS notarization to prevent Gatekeeper warnings.

## 5. Design Specifications (The "Refined" Look)

The visual outcome must match the "Liquid Glass" prototype:
-   **Corner Radius:** 12pt (Continuous).
-   **Saturation:** High (0.8 opacity on press).
-   **Motion:** `easeInOut(duration: 0.1)` for instant feedback.
-   **Text:** `HDRTextStyle` with dynamic shadow bloom (`radius: 10`, `opacity: 0.9` on press).

---

**Success Criteria:**
1. User launches Keybro.
2. Prompts for permissions once -> User grants -> App restarts.
3. App runs silently in Menubar.
4. User hits Shortcut -> Keyboard fades in with "Liquid Glass" look.
5. Every keystroke is mirrored instantly with zero lag.
