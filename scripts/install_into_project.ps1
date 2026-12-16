# One-shot installer: copies lib/, test/, docs, scripts and branding into your
# Flutter project, fixes the packages, adds native permissions + deep link,
# generates the app icon and splash screen.
#
# Usage (any folder):
#   powershell -ExecutionPolicy Bypass -File .\scripts\install_into_project.ps1
#   powershell -ExecutionPolicy Bypass -File .\scripts\install_into_project.ps1 -Project "C:\dev\solestore_lw12"

param([string]$Project = "C:\dev\solestore_lw12")

$ErrorActionPreference = "Stop"
$src = Split-Path -Parent $PSScriptRoot   # package root (one level above scripts\)

if (-not (Test-Path (Join-Path $Project "pubspec.yaml"))) {
  Write-Host "ERROR: pubspec.yaml not found in $Project"
  Write-Host "Pass the Flutter project folder: -Project C:\path\to\solestore_lw12"
  exit 1
}

Write-Host "1/7 Copying lib, test, docs, scripts, assets ..."
# lib and test are replaced completely (stale files must not stay)
foreach ($dir in @("lib", "test")) {
  $dest = Join-Path $Project $dir
  if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
  Copy-Item -Recurse -Force (Join-Path $src $dir) $dest
}
# docs and scripts are MERGED (your screenshots in docs\screenshots stay)
foreach ($dir in @("docs", "scripts")) {
  $dest = Join-Path $Project $dir
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  Copy-Item -Recurse -Force (Join-Path $src "$dir\*") $dest
}
$assetsDest = Join-Path $Project "assets\branding"
New-Item -ItemType Directory -Force -Path $assetsDest | Out-Null
Copy-Item -Force (Join-Path $src "assets\branding\*") $assetsDest
foreach ($file in @("README.md", "flutter_native_splash.yaml", "flutter_launcher_icons.yaml")) {
  $from = Join-Path $src $file
  if (Test-Path $from) { Copy-Item -Force $from $Project }
}

Push-Location $Project
try {
  Write-Host "2/7 Removing path_provider (not needed, breaks the build) ..."
  if (Select-String -Path "pubspec.yaml" -Pattern "path_provider" -Quiet) {
    flutter pub remove path_provider
  }

  Write-Host "3/7 Adding packages ..."
  flutter pub add provider http "shared_preferences:^2.2.2" "flutter_bloc:^8.1.3" "equatable:^2.0.5" image_picker geolocator permission_handler
  flutter pub add --dev flutter_native_splash flutter_launcher_icons

  Write-Host "4/7 Camera / location permissions ..."
  powershell -ExecutionPolicy Bypass -File .\scripts\apply_lw13_permissions.ps1

  Write-Host "5/7 Deep link (narxoz://store/product/<id>) ..."
  powershell -ExecutionPolicy Bypass -File .\scripts\apply_final_config.ps1

  Write-Host "6/7 flutter pub get ..."
  flutter pub get

  Write-Host "7/7 App icon + splash screen ..."
  dart run flutter_launcher_icons
  dart run flutter_native_splash:create
}
finally {
  Pop-Location
}

Write-Host ""
Write-Host "DONE. Run from $Project :"
Write-Host "  flutter run -d chrome --web-port 5000                 (the whole SoleStore app)"
Write-Host "  flutter run -d chrome -t lib/main_lw12.dart           (LW12 BLoC shop)"
Write-Host "  flutter run -d chrome -t lib/main_lw13.dart           (LW13 photo diary)"
