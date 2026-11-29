# Features

Both the Android app and the browser controller have the features below unless noted.

## The server

- **Xbox or PlayStation, per controller** - each controller card has a button to switch that device between an Xbox 360 pad (XInput) and a PlayStation DualShock 4, and the choice is remembered for that device. Preferences, Controller type sets the default for new devices. A DualShock 4 gives PlayStation button prompts in games that support it, but XInput-only games may not see it. Any controller number can be either type, with at most four Xbox pads at a time because Windows only has four XInput numbers.
- **Slots** - each phone gets a controller number from 1 to 8 with its own colour. Switching between Xbox and DualShock 4 keeps the number.
- **Approve new devices** - an optional prompt on the PC before a new address can connect. Allow once, or Always allow to remember it, and forget remembered devices in Preferences.
- **Latency readout** - each controller card shows the round trip time to its device, measured twice a second. Hover it for the best, average and worst of the last 120 pings.
- **Server page** - slot cards show address, protocol and output type. Input test draws every stick, trigger and button live.
- **Restart and Stop** - Restart drops every client, releases the virtual pads and listens again on the same port. Stop shuts the server down without leaving the page, and the button then reads Start server.
- **Connect device** - a join code and a card with its own QR code for every usable address, labelled by connection type. The AirDeck app reads the code to connect and a phone camera opens the browser controller.
- **Join code** - a six digit code, shown on the Connect device page and built into the QR codes. Devices must send it to join, so a stranger who finds the address cannot connect. It changes each time the server starts, or press New code. Turn it off in Preferences.
- **Bluetooth** - an optional way to connect the Android app over Bluetooth. Slower and less steady than Wi-Fi.
- **Ping on every device** - the PC measures the round trip twice a second and shows it on the controller card, and the app and browser show it in the connection badge.
- **Clean start** - starting or restarting removes every leftover virtual pad, so the first controller is XInput 1. Windows asks for administrator approval once. If the first controller still gets another number, the server restarts once.
- **Several controllers per device** - off by default, so one phone holds one controller.
- **Tray** - closing the window while the server runs keeps it in the tray, with a toast that has a Stop button.
- **Keymap profiles** - per-game button and stick mappings for keyboard and mouse mode. The Default profile cannot be deleted.
- **Debug mode** - logs connections, requests, input and errors to `debug.log` in `%APPDATA%\horse-3903\AirDeck`, capped at 8 MiB with one rotated copy.

## Controls

- **Layout** - two sticks, D-pad, four face buttons, bumpers, analog triggers, View and Start, plus a connection badge and settings button.
- **Button styles** - Xbox, PlayStation or Joy-Con. The Joy-Con style keeps the positions but relabels the face buttons and uses L, R, ZL, ZR, minus and plus.
- **Theme** - system, light or dark, with an edge glow in your slot colour.
- **Portrait** - the browser turns the whole stage a quarter turn instead of asking you to rotate.

## Sticks

- **Fixed, snap or floating** - fixed sticks stay put. Snap sticks jump to where you touch. Floating sticks move their base to your first touch.
- **Touch area** - snap and floating sticks listen in a rounded rectangle you can resize in the layout editor.
- **Hold to click** - hold still for 450 ms (adjustable) to press L3 or R3.
- **Dead zone, sensitivity, invert** - per stick where it makes sense.
- **Response curves** - Linear, Precise, Quick or a custom curve of up to 10 points, joined smooth or linear. Graphs show sensitivity and how you use the stick. Copy a curve as text and paste it elsewhere.

## Tilt steering

Steer with the accelerometer on either stick. It calibrates when switched on and again from Quick settings or the Calibrate tilt button. Set the range in degrees, a dead zone, invert, and a tilt curve. The stick tilt takes over is hidden while you play. iPhone asks for motion permission and reports the sensor with the opposite sign, which the page corrects.

## Triggers

- **Button** - full press or nothing.
- **Drag** - slide to set how far the trigger is pulled.
- **Gradient** - the first touch sets the starting pull and you can still drag.
- **Curve** - give the trigger its own response curve.

## D-pad

Several directions at once by default, so a thumb near a diagonal holds two and two fingers hold two. One direction at a time is a setting, with an adjustable diagonal zone.

## Haptics and rumble

- **Game rumble** - when a game vibrates the controller, the phone vibrates until the game stops. Works in the app and in Android Chrome.
- **Press feedback** - vibration on presses, releases, sticks and triggers, each switchable.
- **Trigger click points** - a haptic click as an analog trigger passes a set point (light ticks every quarter, at 50%, or at full pull), both going down and coming back.
- **App** - system touch feedback or custom strength and length.
- **Browser** - fixed pulses with an adjustable length. iPhone only gives a system tick, not the Taptic Engine, and does not buzz for sticks, triggers or a second finger.

## Staying connected

- **App** - a foreground service with Wi-Fi and wake locks, plus a notification showing state and controller number.
- **Browser** - a silent audio loop keeps Chrome alive with the screen off and gives Android a media notification. Pausing it does not disconnect.
- **Reconnect** - the badge shows an hourglass and keeps trying for a time you set, then leaves.
- **Badge** - shows connection state and player number. Tap it to disconnect with a confirmation, and tap again to reconnect.

See [layouts](layouts.md) for the editor and per-layout settings.
