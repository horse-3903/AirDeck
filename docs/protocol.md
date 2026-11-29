# Protocol

One TCP port serves every client. The server reads the first bytes of each connection to tell the native app from a browser. Everything is TCP, never UDP. The default port is 39268, or a random one if the setting is outside 1024 to 65535.

## Native app

Any connection whose first bytes are not `GET `.

1. Phone sends `VGPHELLO:<name>|<model>|ping|<join code>\n`. When a join code is required, nothing else is accepted first. A wrong or missing code gets `VGPREFUSED:<reason>\n` and the connection closes.
2. Server replies `VGPSLOT:<n>\n` with a controller slot from 1 to 8.
3. Phone streams Colfer-encoded `vgp_data_exchange_gamepad_reading` records, about every 80 ms (a setting). The schema is in the `VGP_Data_Exchange` submodule.
4. The server sends `VGPLAT:<ms>\n` after each ping, so the phone can show its round trip time.
5. While a game rumbles the pad, the server sends `VGPRUMBLE:<large>,<weak>\n`, each 0 to 255. Zero means stop. ViGEm only reports changes, so a long rumble arrives as one message and the phone must keep vibrating until the zero.

## Browser

Any connection whose first bytes are `GET `.

- `GET /` returns `res/web/controller.html`. The server replaces the placeholder `__VGP_V__` with a 12 character MD5 of the page.
- A request with `Upgrade: websocket` becomes a WebSocket. The handshake and framing are written by hand (RFC 6455) in `server.cpp`, with no Qt WebSockets module.

Messages from the browser:

```json
{"t":"hello","name":"My phone","model":"Pixel","code":"482913"}
{"t":"state","d":[],"u":[],"lx":0,"ly":0,"rx":0,"ry":0,"lt":0,"rt":0}
{"t":"dbg","msg":"text"}
```

`d` and `u` are button edges for that message, `lx` to `ry` are stick axes with Y positive when pushed down, and `lt` and `rt` run from 0 to 1. `dbg` is logged only in debug mode.

Messages from the server:

```json
{"t":"slot","n":1,"v":"<page version>"}
{"t":"refused","why":"reason","v":"<page version>"}
{"t":"rumble","l":255,"s":128}
{"t":"lat","ms":12.4}
```

A page whose version differs from `v` reloads itself once.

## Buttons

Bit flags from `GameButtons.h`, used in the app protocol and mapped by name in the browser.

| Button | Bit | Button | Bit |
|---|---|---|---|
| Menu | 0x1 | DPad Left | 0x100 |
| View | 0x2 | DPad Right | 0x200 |
| A | 0x4 | Left shoulder | 0x400 |
| B | 0x8 | Right shoulder | 0x800 |
| X | 0x10 | Left thumbstick | 0x1000 |
| Y | 0x20 | Right thumbstick | 0x2000 |
| DPad Up | 0x40 | DPad Down | 0x80 |

## Security

There is no encryption and no login. Anyone on the network who has the address can connect, so use it on networks you trust.

## Join code

The server shows a six digit code. The QR code is the web address with the code added, for example `http://192.168.0.6:39268/?c=482913`. The app reads the address and the code from it, and the browser page keeps the code from its address. If the code is missing or wrong, the server answers with `VGPREFUSED` (app) or a `refused` message (browser), and the browser asks for the code.

## Bluetooth

When Bluetooth is allowed, the PC advertises a classic Bluetooth serial service (UUID `6a1b2c3d-4e5f-4a6b-8c7d-41697244636b`). Each connection is relayed to the server's own TCP port on this PC, starting with a line `VGPVIA:bt:<address>\n` that says which phone it is. After that it is the same app protocol, join code included.

## Dropping silent devices

A phone that loses its connection without saying goodbye, for example by changing networks, switching to flight mode or running out of battery, leaves the server with a connection that looks open. Two things clear it:

- **TCP keepalive.** Every connection sends keepalive probes after 5 seconds of silence, so a dead link is found in about 10 seconds. This covers any client.
- **Silence timeout.** A device that answers pings (the app with `|ping` in its hello, and every browser) is dropped if nothing arrives from it for 8 seconds (12 for a browser). Dropping frees its controller slot and releases its virtual controller.

`server/idle_timeout_s` in `AirDeck.ini` overrides the silence timeouts, in seconds. It is meant for testing.
