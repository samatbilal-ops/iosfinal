# Pre-exam check: run from the project root BEFORE the defense.
#   powershell -ExecutionPolicy Bypass -File .\scripts\preflight.ps1
# It does not change anything, it only reports.

function Ok($m)   { Write-Host "[ OK ] $m" -ForegroundColor Green }
function Warn($m) { Write-Host "[WARN] $m" -ForegroundColor Yellow }
function Bad($m)  { Write-Host "[FAIL] $m" -ForegroundColor Red }

Write-Host "== 1. Folder structure (Architecture 5 pts)"
foreach ($d in @("lib\models","lib\providers","lib\services","lib\screens","lib\widgets")) {
  if (Test-Path $d) { Ok $d } else { Bad "$d is missing" }
}
$dart = @(Get-ChildItem lib -Recurse -Filter *.dart).Count
if ($dart -ge 10) { Ok "$dart Dart files (not a monolith)" } else { Bad "only $dart Dart files" }

Write-Host "== 2. No path_provider (breaks the Windows build)"
if (Select-String -Path "pubspec.yaml" -Pattern "path_provider" -Quiet) { Bad "path_provider is in pubspec.yaml: flutter pub remove path_provider" } else { Ok "no path_provider" }

Write-Host "== 3. GitHub (10+ commits, public repo)"
if (Test-Path ".git") {
  $n = [int](git rev-list --count HEAD 2>$null)
  if ($n -ge 10) { Ok "$n commits" } else { Bad "$n commits (need 10+): run scripts\git_commit_plan.ps1" }
  $remote = git remote get-url origin 2>$null
  if ($remote) { Ok "remote: $remote  (make sure the repo is PUBLIC)" } else { Warn "no remote: git remote add origin <url>" }
} else { Bad "not a git repository" }

Write-Host "== 4. README with screenshots and dependencies"
if (Test-Path "README.md") {
  $readme = Get-Content README.md -Raw
  if ($readme -match "Dependencies") { Ok "README has a Dependencies section" } else { Bad "README has no Dependencies section" }
} else { Bad "README.md missing" }
$shots = @(Get-ChildItem docs\screenshots -Filter *.png -ErrorAction SilentlyContinue).Count
if ($shots -ge 6) { Ok "$shots screenshots in docs\screenshots" } else { Bad "$shots screenshots in docs\screenshots (add at least 6, names are in README)" }

Write-Host "== 5. Static analysis and tests"
flutter analyze
if ($LASTEXITCODE -eq 0) { Ok "flutter analyze: no issues" } else { Warn "flutter analyze found issues (try: dart fix --apply)" }
flutter test
if ($LASTEXITCODE -eq 0) { Ok "flutter test: all passed" } else { Bad "some tests failed" }

Write-Host ""
Write-Host "Manual checks: (a) Kill App and Restart, (b) window 320 px wide: no yellow/red stripes, (c) offline -> Cloud tab -> Retry."
