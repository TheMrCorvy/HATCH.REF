param(
    [string]$EmulatorPath,
    [string]$AvdName,
    [string]$LogDirectory,
    [switch]$Headless
)

$ErrorActionPreference = 'Stop'
# Give the SDK launcher and QEMU a hidden console to share on Windows.
$emulatorArgs = @('-avd', ('"{0}"' -f $AvdName), '-no-snapshot-load')
if ($Headless) { $emulatorArgs += @('-no-window', '-no-audio') }
$launcher = Start-Process -FilePath $EmulatorPath -ArgumentList $emulatorArgs -WindowStyle Hidden -PassThru `
    -RedirectStandardOutput (Join-Path $LogDirectory 'startup.log') `
    -RedirectStandardError (Join-Path $LogDirectory 'startup-error.log')
$launcher.Id
