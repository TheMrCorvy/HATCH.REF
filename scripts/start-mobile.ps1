$ErrorActionPreference = 'Stop'
$targetJson = & node (Join-Path $PSScriptRoot 'android-target.mjs')
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$target = ConvertFrom-Json -InputObject $targetJson
if (-not $target.serial) { throw 'Android did not return a device serial.' }
if ($target.started) { Write-Host "Started emulator session $($target.session)" }
Write-Host "Running on Android device '$($target.serial)'..."
Set-Location (Join-Path $PSScriptRoot '..\apps\mobile')
& flutter run -d "$($target.serial)"
exit $LASTEXITCODE
