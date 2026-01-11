# Keybro 🎹

**Keybro** (formerly Keyboard Mirror) is a premium, standalone macOS application that visualizes your keystrokes in real-time with a stunning "Liquid Glass" aesthetic.

Designed for screen-casters, presenters, and keyboard enthusiasts, Keybro runs natively on macOS to provide a frictionless, responsive, and beautiful typing visualization experience.

![Keybro Preview](https://via.placeholder.com/800x400?text=Keybro+Preview+Coming+Soon)

## ✨ Features

- **Liquid Glass Aesthetic**: A beautiful, native "glassmorphism" design that feels right at home on macOS.
- **Native Performance**: Built with Swift and SwiftUI for zero-latency input monitoring using dedicated `CGEventTap`.
- **Global Hotkey**: Toggle the visualizer instantly from anywhere (Default: `Hyper+K` or `Cmd+Shift+K`).
- **Privacy First**: All keystrokes are processed locally. No data ever leaves your machine.
- **Menu Bar App**: Runs quietly in the background without cluttering your Dock.

## 🚀 Installation

### Option 1: Download Binary
1. Go to the [Releases](https://github.com/yourusername/keybro/releases) page.
2. Download `Keybro.zip`.
3. Unzip and drag `Keybro.app` to your Applications folder.
4. Launch Keybro. You may need to grant **Input Monitoring** permissions in System Settings.

### Option 2: Build from Source
1. Clone this repository.
2. Navigate to `KeyboardMirror/`.
3. Run the validaton/build script:
   ```bash
   ./bundle.sh
   ```
4. Find the app in the `Apps/` directory.

## 🛠 Tech Stack

- **Language**: Swift 5.10
- **Framework**: SwiftUI
- **API**: CoreGraphics (`CGEventTap`)
- **Architecture**: SPM (Swift Package Manager)

## 🤝 Contributing

Pull requests are welcome! For major changes, please open an issue first to discuss what you would like to change.

## 📄 License

[MIT](https://choosealicense.com/licenses/mit/)
