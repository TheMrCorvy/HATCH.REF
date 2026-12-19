$ErrorActionPreference = 'Stop'
$mobileDirectory = Join-Path $PSScriptRoot '..\apps\mobile'

function Get-FlutterJson([string[]]$Arguments) {
    $output = & flutter @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "flutter $($Arguments -join ' ') failed with exit code $LASTEXITCODE"
    }

    $json = $output -join [Environment]::NewLine
    if ([string]::IsNullOrWhiteSpace($json)) {
        return @()
    }
    $parsedJson = ConvertFrom-Json -InputObject $json
    return $parsedJson
}

function Get-AndroidEmulatorIds {
    $sdkDirectory = $env:ANDROID_HOME
    if (-not $sdkDirectory) { $sdkDirectory = $env:ANDROID_SDK_ROOT }
    if (-not $sdkDirectory) {
        $propertiesFile = Join-Path $mobileDirectory 'android\local.properties'
        if (Test-Path $propertiesFile) {
            $sdkLine = Get-Content $propertiesFile | Where-Object { $_ -match '^sdk\.dir=' } | Select-Object -First 1
            if ($sdkLine) { $sdkDirectory = ($sdkLine -replace '^sdk\.dir=', '').Replace('\\', '\') }
        }
    }
    if (-not $sdkDirectory -and $env:LOCALAPPDATA) {
        $sdkDirectory = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
    }

    $emulatorExecutable = if ($sdkDirectory) { Join-Path $sdkDirectory 'emulator\emulator.exe' }
    if (-not $emulatorExecutable -or -not (Test-Path $emulatorExecutable)) {
        throw 'Could not find the Android emulator executable. Set ANDROID_HOME or ANDROID_SDK_ROOT to your Android SDK directory.'
    }

    return @(& $emulatorExecutable -list-avds)
}

try {
    $devices = @(Get-FlutterJson -Arguments @('devices', '--machine'))
    $androidDevice = $null
    foreach ($device in $devices) {
        if ($device.targetPlatform -like 'android-*' -or $device.id -like 'emulator-*') {
            $androidDevice = $device
            break
        }
    }

    if (-not $androidDevice) {
        $emulatorIds = @(Get-AndroidEmulatorIds)
        if ($emulatorIds.Count -eq 0) {
            throw 'No Android emulator is configured. Create one in Android Studio Device Manager, then run pnpm start again.'
        }

        $emulatorId = $env:ANDROID_AVD
        if ($emulatorId) {
            if ($emulatorId -notin $emulatorIds) {
                $available = $emulatorIds -join ', '
                throw "ANDROID_AVD '$emulatorId' was not found. Available emulators: $available"
            }
        } else {
            $emulatorId = $emulatorIds[0]
        }

        Write-Host "Starting Android emulator '$emulatorId'..."
        & flutter emulators --launch "$emulatorId"
        if ($LASTEXITCODE -ne 0) {
            throw "Could not launch Android emulator '$emulatorId' (exit code $LASTEXITCODE)."
        }

        $deadline = (Get-Date).AddSeconds(120)
        do {
            Start-Sleep -Seconds 2
            $devices = @(Get-FlutterJson -Arguments @('devices', '--machine'))
            foreach ($device in $devices) {
                if ($device.targetPlatform -like 'android-*' -or $device.id -like 'emulator-*') {
                    $androidDevice = $device
                    break
                }
            }
        } while (-not $androidDevice -and (Get-Date) -lt $deadline)

        if (-not $androidDevice) {
            throw "Android emulator '$emulatorId' did not connect within 120 seconds."
        }
    }

    Write-Host "Running on Android device '$($androidDevice.name)'..."
    Set-Location $mobileDirectory
    & flutter run -d "$($androidDevice.id)"
    exit $LASTEXITCODE
} catch {
    Write-Error $_
    exit 1
}
