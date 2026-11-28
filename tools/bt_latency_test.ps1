<#
.SYNOPSIS
Times a Bluetooth round trip between this PC and a phone running the AirDeck app's Bluetooth latency test.

.DESCRIPTION
Windows PowerShell 5.1 only (it uses the Windows Bluetooth API, which PowerShell 7 cannot load).
1. Pair the phone with this PC in Windows Settings, Bluetooth and devices.
2. On the phone, open AirDeck, Settings, Connection, and switch on Bluetooth latency test.
3. Run this script. Use -List first to see the paired devices, then -Device with part of the phone's name.

Each packet is 16 bytes, sent to the phone, echoed straight back, and timed. This measures the Bluetooth link and
the phone's Bluetooth stack. It is not the controller connection: AirDeck cannot play over Bluetooth yet.

.EXAMPLE
powershell.exe -File bt_latency_test.ps1 -List
powershell.exe -File bt_latency_test.ps1 -Device "S25" -Count 300
#>
param(
    [switch]$List,
    [string]$Device = "",
    [int]$Count = 200,
    [double]$GapMs = 20
)

$ErrorActionPreference = "Stop"
if ($PSVersionTable.PSVersion.Major -ne 5) { throw "Run this with Windows PowerShell 5.1 (powershell.exe), not PowerShell 7." }

Add-Type -AssemblyName System.Runtime.WindowsRuntime
[void][Windows.Devices.Enumeration.DeviceInformation, Windows.Devices.Enumeration, ContentType = WindowsRuntime]
[void][Windows.Devices.Bluetooth.BluetoothDevice, Windows.Devices.Bluetooth, ContentType = WindowsRuntime]
[void][Windows.Devices.Bluetooth.Rfcomm.RfcommServiceId, Windows.Devices.Bluetooth, ContentType = WindowsRuntime]
[void][Windows.Networking.Sockets.StreamSocket, Windows.Networking.Sockets, ContentType = WindowsRuntime]
[void][Windows.Storage.Streams.DataWriter, Windows.Storage.Streams, ContentType = WindowsRuntime]
[void][Windows.Storage.Streams.DataReader, Windows.Storage.Streams, ContentType = WindowsRuntime]
[void][Windows.Storage.Streams.IOutputStream, Windows.Storage.Streams, ContentType = WindowsRuntime]
[void][Windows.Storage.Streams.IInputStream, Windows.Storage.Streams, ContentType = WindowsRuntime]

# The service UUID the phone advertises. It matches BluetoothLatencyTest.kt in the app.
$ServiceUuid = [Guid]"7f6d2a10-5b1c-4c1e-9d2a-41697244636b"

$asTaskOp = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    $_.Name -eq "AsTask" -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq "IAsyncOperation``1" } | Select-Object -First 1
$asTaskAction = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    $_.Name -eq "AsTask" -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq "IAsyncAction" } | Select-Object -First 1

function Wait-Op($op, [Type]$resultType, [int]$timeoutMs = -1) {
    $task = $asTaskOp.MakeGenericMethod($resultType).Invoke($null, @($op))
    if (-not $task.Wait($timeoutMs)) { return $null }
    return $task.Result
}
function Wait-Action($action, [int]$timeoutMs = -1) {
    $task = $asTaskAction.Invoke($null, @($action))
    return $task.Wait($timeoutMs)
}

$selector = [Windows.Devices.Bluetooth.BluetoothDevice]::GetDeviceSelectorFromPairingState($true)
$found = Wait-Op ([Windows.Devices.Enumeration.DeviceInformation]::FindAllAsync($selector)) ([Windows.Devices.Enumeration.DeviceInformationCollection])
if ($List -or -not $Device) {
    "Paired Bluetooth devices:"
    foreach ($d in $found) { "  " + $d.Name }
    if (-not $List) { "`nRun again with -Device and part of the phone's name." }
    return
}

$match = @($found | Where-Object { $_.Name -like "*$Device*" })
if ($match.Count -eq 0) { throw "No paired device matches '$Device'. Pair the phone in Windows settings first, or run with -List." }
if ($match.Count -gt 1) { throw "More than one device matches '$Device': " + (($match | ForEach-Object Name) -join ", ") }
"Device: " + $match[0].Name

$bt = Wait-Op ([Windows.Devices.Bluetooth.BluetoothDevice]::FromIdAsync($match[0].Id)) ([Windows.Devices.Bluetooth.BluetoothDevice])
if (-not $bt) { throw "Could not open the device." }
$serviceId = [Windows.Devices.Bluetooth.Rfcomm.RfcommServiceId]::FromUuid($ServiceUuid)
$result = Wait-Op ($bt.GetRfcommServicesForIdAsync($serviceId, [Windows.Devices.Bluetooth.BluetoothCacheMode]::Uncached)) ([Windows.Devices.Bluetooth.Rfcomm.RfcommDeviceServicesResult])
if (-not $result -or $result.Error -ne [Windows.Devices.Bluetooth.BluetoothError]::Success -or @($result.Services).Count -lt 1) {
    throw "The phone is not offering the test service. Check that Bluetooth is on and the phone is nearby, then open AirDeck on the phone, Settings, Connection, and switch on Bluetooth latency test until it says Waiting for the PC."
}
$service = $result.Services[0]

$socket = New-Object Windows.Networking.Sockets.StreamSocket
if (-not (Wait-Action ($socket.ConnectAsync($service.ConnectionHostName, $service.ConnectionServiceName, [Windows.Networking.Sockets.SocketProtectionLevel]::BluetoothEncryptionAllowNullAuthentication) ) 10000)) {
    throw "Timed out connecting to the phone."
}
"Connected. Sending $Count packets, $GapMs ms apart."

# The streams are wrapped as ordinary .NET streams by reflection, because PowerShell cannot convert the Windows
# Runtime stream objects itself.
$ext = [System.IO.WindowsRuntimeStreamExtensions]
$outStream = $ext.GetMethod("AsStreamForWrite", [Type[]]@([Windows.Storage.Streams.IOutputStream])).Invoke($null, @($socket.OutputStream))
$inStream = $ext.GetMethod("AsStreamForRead", [Type[]]@([Windows.Storage.Streams.IInputStream])).Invoke($null, @($socket.InputStream))

$samples = New-Object System.Collections.Generic.List[double]
$lost = 0
$freq = [Diagnostics.Stopwatch]::Frequency
for ($i = 0; $i -lt $Count; $i++) {
    $payload = New-Object byte[] 16
    [BitConverter]::GetBytes([int]$i).CopyTo($payload, 0)
    $t0 = [Diagnostics.Stopwatch]::GetTimestamp()
    $outStream.Write($payload, 0, 16)
    $outStream.Flush()
    $got = 0
    $reply = New-Object byte[] 16
    while ($got -lt 16) {
        $task = $inStream.ReadAsync($reply, $got, 16 - $got)
        if (-not $task.Wait(1000)) { break }
        if ($task.Result -le 0) { break }
        $got += $task.Result
    }
    $t1 = [Diagnostics.Stopwatch]::GetTimestamp()
    if ($got -ge 16) { $samples.Add(($t1 - $t0) * 1000.0 / $freq) } else { $lost++ }
    Start-Sleep -Milliseconds $GapMs
}
$socket.Dispose()

if ($samples.Count -eq 0) { "No answers came back." ; return }
$sorted = $samples | Sort-Object
$pick = { param($p) $sorted[[Math]::Min($sorted.Count - 1, [int][Math]::Floor($sorted.Count * $p))] }
$mean = ($samples | Measure-Object -Average).Average
$var = ($samples | ForEach-Object { ($_ - $mean) * ($_ - $mean) } | Measure-Object -Average).Average
"Bluetooth round trip: {0} samples, {1} lost" -f $samples.Count, $lost
"  min {0:N1}  median {1:N1}  mean {2:N1}  p95 {3:N1}  p99 {4:N1}  max {5:N1} ms   jitter {6:N1} ms" -f `
    $sorted[0], (& $pick 0.5), $mean, (& $pick 0.95), (& $pick 0.99), $sorted[-1], [Math]::Sqrt($var)
