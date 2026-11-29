<div align="center">

![AirDeck banner: wireless control, your way. Use your phone as a PC game controller with a virtual Xbox 360 or PlayStation DualShock 4 gamepad over Wi-Fi.](assets/banner.svg)

# AirDeck

Use your phone as a PC game controller. AirDeck turns an Android phone or iPhone into a virtual Xbox 360 or PlayStation gamepad over Wi-Fi, with a full browser controller that needs no app.

![Windows](https://img.shields.io/badge/Windows-10%2B-0078D6?style=flat-square&logo=windows&logoColor=white)
![Emulates](https://img.shields.io/badge/Emulates-Xbox%20360%20%7C%20DualShock%204-107C10?style=flat-square&logo=xbox&logoColor=white)
![Phones](https://img.shields.io/badge/Phones-Android%20%7C%20iPhone-3DDC84?style=flat-square)
![License](https://img.shields.io/github/license/horse-3903/AirDeck?style=flat-square)
![Last Commit](https://img.shields.io/github/last-commit/horse-3903/AirDeck?style=flat-square)

[Download the PC server](https://github.com/horse-3903/AirDeck-PC/releases) | [Download the Android app](https://github.com/horse-3903/AirDeck-Mobile/releases) | [Try it in your browser](https://horse-3903.github.io/demos/airdeck-demo.html) | [Docs](docs/README.md)

</div>

---

## Why AirDeck

Run the server on your Windows PC, connect a phone, and your games see a normal Xbox controller. Up to eight phones can join at once, so local multiplayer needs nothing but phones. Use the Android app, or open the server's address in any phone browser. iPhones work through the browser.

- **Xbox or PlayStation, your pick** - choose how games detect your phone: as an Xbox 360 controller or a DualShock 4. PlayStation mode brings PlayStation button prompts and support in games that have it.
- **App or browser** - the browser controller has the same layout editor and settings as the app.
- **Fully editable** - move, resize, hide and group every control, then save the result as a named layout.
- **Tuned for the game** - suggested layouts for racing, platformers, shooters, fighting and party games.
- **Feels right** - game rumble on your phone, tilt steering, custom response curves and three button styles.
- **Made for sharing** - eight player slots, one QR code to join from the app or a camera, and layouts that import and export as text.

![AirDeck controller layout on a phone: two analog sticks, D-pad, face buttons, triggers and a connection badge](assets/controller.png)

For every option, see the [feature guide](docs/features.md).

---

## The pieces

| Repo | What it is |
|---|---|
| [AirDeck-PC](https://github.com/horse-3903/AirDeck-PC) | The Windows server. Qt 6 and C++, creates the virtual controller and hosts the browser controller. |
| [AirDeck-Mobile](https://github.com/horse-3903/AirDeck-Mobile) | The Android app. Kotlin and Jetpack Compose. |
| This repo | The user docs, the protocol, and the place for issues and ideas. |

---

## Quick start

1. Install the [ViGEmBus](https://github.com/nefarius/ViGEmBus/releases) driver once.
2. Download the zip from the [PC releases](https://github.com/horse-3903/AirDeck-PC/releases), unzip it and run `AirDeck.exe`.
3. Press Start, open Connect device, and scan a QR code with your phone.

The phone and PC need to share a network. Details and fixes are in [getting started](docs/getting-started.md) and [troubleshooting](docs/troubleshooting.md).

---

## Download and requirements

| Part | Requirement |
|---|---|
| PC | Windows 10 or later, 64-bit |
| Virtual controller mode | [ViGEmBus](https://github.com/nefarius/ViGEmBus/releases) driver |
| Android phone | Android 8.0 or later, for the app. Any modern browser works without it |
| iPhone | Safari, through the browser controller |
| Network | Phone and PC on the same network, or a phone hotspot the PC has joined |

Each release has a `SHA256SUMS.txt` and notes that say what was and was not tested.

---

## What works where

| Feature | Android app | Browser |
|---|---|---|
| Full controller, three button styles | Yes | Yes |
| Layout editor and layout library | Yes | Yes |
| Suggested layouts | Yes | Yes |
| Per-layout settings and response curves | Yes | Yes |
| Floating and snap sticks | Yes | Yes |
| Tilt steering | Yes | Yes |
| Game rumble | Yes | Android Chrome only |
| Strength-adjustable haptics | Yes | No, fixed-length pulses |
| Runs with the screen off | Foreground service | Silent audio loop |
| Install needed | APK | None |
| iPhone | No | Yes, in Safari |

---

## Documentation

| Page | What is in it |
|---|---|
| [Getting started](docs/getting-started.md) | Install, connect, input modes, hotspot use |
| [Features](docs/features.md) | Every control and option, in detail |
| [Layouts](docs/layouts.md) | The editor, groups, per-layout settings, import and export |
| [Troubleshooting](docs/troubleshooting.md) | Controller numbering, admin prompts, connection problems |
| [Protocol](docs/protocol.md) | The wire format for the app and the browser |
| [Measuring latency](docs/latency.md) | The live readout and a test script |
| [Roadmap](ROADMAP.md) | Where AirDeck is heading and the research behind it |

Building from source is covered in each repo: the [PC server](https://github.com/horse-3903/AirDeck-PC/tree/main/docs) and the [Android app](https://github.com/horse-3903/AirDeck-Mobile/tree/main/docs).

---

## Support and contributing

Check [troubleshooting](docs/troubleshooting.md) first. For bugs and ideas, [open an issue here](https://github.com/horse-3903/AirDeck/issues) and say whether it is the server, the app or the browser controller. Include the Windows version, input mode and, if you can, the Debug mode log. Pull requests go to the repo that holds the code.

---

## Credits and licence

Built on [VirtualGamePad](https://kitswas.github.io/VirtualGamePad/) by [kitswas](https://github.com/kitswas). Released under the GNU General Public License v3.0, see [LICENSE](LICENSE).
