# Measuring latency

AirDeck has two ways to see how long input takes: the live readout in the app, and a test script for repeatable numbers.

## Live readout

Each controller card on the server page shows the round trip time to its phone or browser, measured every two seconds. Hover it for the best, average and worst of the last 30 pings. With Debug mode on, the log also gets a summary every 30 seconds. This is the real figure for your Wi-Fi, hotspot or USB tethering, because it includes the phone.

## Test script

`tools/latency_test.py` needs Python 3 and nothing else.

```bash
python tools/latency_test.py <server address> <port>
python tools/latency_test.py 127.0.0.1 39268 --xinput
```

It connects as a browser, so you do not need a phone. It prints the minimum, median, mean, 95th and 99th percentile, maximum and jitter in milliseconds.

| Test | What it measures | What it leaves out |
|---|---|---|
| Round trip to the server | WebSocket ping frames and their answers: the network and the server's event loop | The phone or browser, and the game |
| Input to XInput (`--xinput`) | Sending an A press and waiting until Windows shows it on the virtual pad: the server and ViGEm | The network, if run on the same PC, and the game |

Options: `--count` sets the number of pings (default 200) and `--gap` the seconds between them (default 0.02).

### Before you use `--xinput`

- It sends real A presses and releases to the virtual controller, so close games first.
- Run it on the PC that runs the server, with the server in the virtual controller mode set to Xbox 360. Never use it with keyboard and mouse, where A becomes a key press.
- It looks for the virtual pad among XInput controllers 1 to 4 and reports which number it found.

### Reading the numbers

On the same PC, a round trip is usually under a millisecond, so anything larger over Wi-Fi comes from the network. Jitter matters as much as the average: a connection that averages 5 ms but spikes to 60 ms feels worse than a steady 15 ms. Compare the median with the 99th percentile.

## What is not measured yet

Nothing here times a touch on the phone through to a game reacting, and the numbers come from a single run. The roadmap lists a latency history graph and published measurements for jitter.

## Bluetooth test

AirDeck cannot play over Bluetooth yet. To see whether it would be practical, the Android app has an experimental echo server and `tools/bt_latency_test.ps1` times a Bluetooth round trip to it.

1. Pair the phone with the PC in Windows settings.
2. In the app, open Settings, Connection, Experimental, and switch on Bluetooth latency test until it says Waiting for the PC.
3. Run it with Windows PowerShell 5.1 (not PowerShell 7):

```bash
powershell.exe -File tools/bt_latency_test.ps1 -List
powershell.exe -File tools/bt_latency_test.ps1 -Device "S25" -Count 200
```

Two runs on one phone and PC, with the screen on and nothing else playing over Bluetooth:

| Packets | Median | 95th percentile | 99th percentile | Max | Jitter |
|---|---|---|---|---|---|
| 200, 20 ms apart | 26.9 ms | 68.2 ms | 99.3 ms | 107.4 ms | 18.0 ms |
| 400, 12 ms apart | 25.0 ms | 64.4 ms | 144.8 ms | 292.4 ms | 23.9 ms |

The typical round trip is about 25 ms and the best case is about 9 ms, but one in twenty packets takes over 60 ms and the worst reach hundreds. Spikes like that are what make a controller feel unreliable, so Bluetooth would suit casual games better than fast ones. This is a small test: other Bluetooth devices, the phone's power saving and the radio environment can all change it. Compare it with the live readout over Wi-Fi or USB tethering on the same setup.
