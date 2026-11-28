# Troubleshooting

## The phone cannot connect

- Check the phone and PC are on the same network. A guest network that isolates devices will block it.
- Allow AirDeck through Windows Firewall when it asks, on private networks.
- Use the address from the server's Connect device tab. If the PC has several adapters, pick the one on the phone's network.
- The app has a diagnostics screen that explains failed connections.
- Restart on the server page drops every client and listens again on the same port.

## A game does not see the controller

- Check Preferences, General, is on Virtual Controller and that ViGEmBus is installed.
- If the game only supports XInput, set Controller type to Xbox 360. A PlayStation pad needs the game to support DualShock 4.
- Slots 5 to 8 are DualShock 4 style and may not appear in XInput-only games.
- Open Windows `joy.cpl` or the server's Input test to confirm input arrives.

## Controller 1 is not XInput 1

Leftover virtual pads can push the first pad to another number. AirDeck removes them on start and restarts once if the first pad is still wrong. If Windows still numbers the only pad as 2 or 3, restart the PC.

## Windows asks for administrator approval

AirDeck needs it only to remove leftover virtual pads. Approve it once, or turn on Always run as administrator in Preferences.

## Keyboard and mouse mode does nothing in a game

Games running as Administrator ignore input from a normal app. Run AirDeck as administrator too.

## InputInjector crashes

The InputInjector mode is experimental and crashes on some systems. The server survives, so switch to the Virtual Controller mode.

## Vibration does nothing

- The game must send rumble. Test from the controller's tester first.
- On the phone, check system vibration intensity is not off. A browser that reports vibration succeeded but does not buzz points to the phone's settings.
- iPhone only gives a light tick for presses, never for sticks or triggers.

## The browser page goes to sleep

Touch the screen once so the silent audio loop starts. Over plain `http` the browser cannot use wake lock or notifications, so only the media notification appears.

## Collect logs

Turn on Debug mode in Preferences, General. The log is `%APPDATA%\horse-3903\AirDeck\debug.log`, and the server's own log sits next to the executable.
