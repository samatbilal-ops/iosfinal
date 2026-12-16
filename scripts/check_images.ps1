# Run from the project root:  powershell -ExecutionPolicy Bypass -File .\scripts\check_images.ps1
# Prints OK / FAIL for every Unsplash photo id used in lib\data\products_data.dart
$ids = Select-String -Path "lib\data\products_data.dart" -Pattern "_photo\('([0-9a-z\-]+)'\)" -AllMatches |
  ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
foreach ($id in $ids) {
  $url = "https://images.unsplash.com/photo-$($id)?w=200"
  try {
    $r = Invoke-WebRequest -Uri $url -Method Head -UseBasicParsing -TimeoutSec 20
    Write-Host "OK    $id"
  } catch {
    Write-Host "FAIL  $id"
  }
}
