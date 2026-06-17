# Facial Filter App — environment setup for Windows
# Run once:  powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1

$ErrorActionPreference = "Stop"

$flutterHome = Join-Path $env:USERPROFILE "flutter"
$androidHome = Join-Path $env:LOCALAPPDATA "Android\Sdk"
$javaHome = "C:\Program Files\Java\jdk-17.0.2"

if (-not (Test-Path (Join-Path $flutterHome "bin\flutter.bat"))) {
    Write-Host "Flutter not found at $flutterHome"
    Write-Host "Install from https://docs.flutter.dev/get-started/install/windows"
    exit 1
}

# Persist user PATH entries (Flutter + Android SDK)
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$toAdd = @(
    (Join-Path $flutterHome "bin"),
    (Join-Path $androidHome "platform-tools"),
    (Join-Path $androidHome "cmdline-tools\latest\bin")
)
foreach ($p in $toAdd) {
    if ($userPath -notlike "*$p*") {
        $userPath = "$userPath;$p"
    }
}
[Environment]::SetEnvironmentVariable("Path", $userPath, "User")
[Environment]::SetEnvironmentVariable("ANDROID_HOME", $androidHome, "User")
[Environment]::SetEnvironmentVariable("JAVA_HOME", $javaHome, "User")

$env:PATH = "$($toAdd -join ';');$env:PATH"
$env:ANDROID_HOME = $androidHome
$env:JAVA_HOME = $javaHome

Set-Location (Split-Path $PSScriptRoot -Parent)

Write-Host "`n==> flutter pub get"
& (Join-Path $flutterHome "bin\flutter.bat") pub get

Write-Host "`n==> flutter doctor"
& (Join-Path $flutterHome "bin\flutter.bat") doctor

Write-Host @"

Setup complete.

Run the app:
  flutter run -d chrome          # Web (fastest, no device needed)
  flutter run                    # Android device/emulator
  flutter build apk --debug      # Build installable APK

Note: Enable Windows Developer Mode for Android plugin symlinks:
  start ms-settings:developers

"@
