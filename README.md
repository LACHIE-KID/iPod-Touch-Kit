# Apple iPod Touch Kit (iKit)

A lightweight, terminal-based utility script designed for managing legacy Apple iPod Touch devices on Linux systems. Inspired by **Legacy iOS Kit**, this tool provides a fast, simple `fzf` menu interface using native `libimobiledevice` utilities.

> **Inspired by [Legacy iOS Kit](https://github.com/LukeZGD/Legacy-iOS-Kit)**

---

## Features

* **Find iPod**: Scans USB devices to detect connected Apple hardware.
* **Device Mode Detection**: Automatically identifies whether your device is in Normal, Recovery, or DFU mode.
* **Enter Recovery Mode** *(Untested)*: Sends commands to force your iPod into Recovery Mode from DFU or Normal mode.
* **Install IPA** *(Untested)*: Sideload `.ipa` applications directly to your device via `ideviceinstaller`.
* **Restore Device** *(Tested - Intel/NVIDIA only)*: 
  * Features a GUI file picker via `zenity` to select `.ipsw` firmware and `.shsh` blob files.
  * Supports custom restores with automatic fallback to standard restore if exploit attempts fail.
  * **Note:** Restores are tested and confirmed working on Intel/NVIDIA systems. *(Not supported/tested on AMD systems).*
* **Exit**: Cleanly closes the script.

---

## Dependencies

The script automatically prompts to install all necessary dependencies on its first launch for Debian/Ubuntu-based systems:

* `fzf` (Menu interface)
* `zenity` (GUI file selector)
* `libimobiledevice-utils`
* `libirecovery-utils` / `irecovery`
* `ideviceinstaller`
* `idevicerestore`
* `usbmuxd`

