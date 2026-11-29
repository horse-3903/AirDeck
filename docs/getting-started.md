# Getting started

## What you need

- A Windows 10 or later PC
- The [ViGEmBus](https://github.com/nefarius/ViGEmBus/releases) driver, for the virtual controller mode
- A phone on the same network as the PC (Android 8.0+ for the app, any modern browser otherwise)

## Install the server

1. Install ViGEmBus once and restart if it asks.
2. Download `AirDeck-PC-<version>-win64.zip` from [Releases](https://github.com/horse-3903/AirDeck-PC/releases). Check it against `SHA256SUMS.txt` with `Get-FileHash -Algorithm SHA256 <file>` if you like.
3. Unzip anywhere and run `AirDeck.exe`. Settings and profiles are saved next to it, so the folder is portable.

## Connect a phone

1. Press Start on the home screen. The server uses port 39268, or a free one if that is taken.
2. Open the Connect device tab. It shows a six digit join code and a QR code for each way your phone could reach the PC, such as Local network, USB cable or VPN. Use the card that matches how your phone connects.
3. With the [Android app](https://github.com/horse-3903/AirDeck-Mobile), press Connect to PC and scan the code. To type it instead, enter `ip:port` and the join code.
4. With a browser, scan the same code with the phone camera. The page opens and joins by itself. If you open the address by hand, it asks for the join code.
5. The phone appears as a controller card. Open Input test to watch every input live.

On Android Chrome the first touch makes the page fullscreen and landscape. iPhone Safari cannot go fullscreen in a tab, so use Share, then Add to Home Screen.

## Use a phone hotspot

If there is no shared Wi-Fi, turn on the hotspot on one phone and join the PC to it. Connect the same phone or another one to that network, and use the address the server shows for that adapter.

## Input modes

Set the mode in Preferences, General.

| Mode | Needs | Controllers | Notes |
|---|---|---|---|
| Virtual controller (ViGEm) | ViGEmBus driver | Up to 8 | Default. Choose Xbox 360 or PlayStation (DualShock 4) under Controller type. In Xbox mode slots 5 to 8 are DualShock 4 style and may not appear in XInput-only games. |
| InputInjector | Windows 10+, Administrator, Developer Mode | Up to 8 | Experimental. Crashes on some systems, but the server survives. |
| Keyboard and mouse | Nothing | 1 | Uses the active keymap profile. Games running as Administrator ignore it unless AirDeck does too. |

## Bluetooth

Turn on Allow connections over Bluetooth in Preferences, General, and restart the server. Pair your phone with the PC in Windows settings. In the app, press Connect over Bluetooth, choose the PC, and enter the join code. It is slower and less steady than Wi-Fi or USB tethering, and only the Android app can use it.

## Safety

AirDeck has no encryption or login. Anyone on the network who has the address can connect, so use it on networks you trust.

Next: [features](features.md) and [layouts](layouts.md).
