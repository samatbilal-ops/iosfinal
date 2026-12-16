# Splits the project into logical commits (feature by feature) so the
# repository history is readable. Does NOT push: run `git push` yourself.
#   powershell -ExecutionPolicy Bypass -File .\git_commit_plan.ps1

$ErrorActionPreference = "Continue"

if (-not (Test-Path ".git")) { git init; git branch -M main }

function Commit-Group([string]$message, [string[]]$paths) {
  foreach ($p in $paths) { if (Test-Path $p) { git add -- $p } }
  git diff --cached --quiet
  if ($LASTEXITCODE -ne 0) {
    git commit -m $message | Out-Null
    Write-Host "committed: $message"
  } else {
    Write-Host "skipped (nothing new): $message"
  }
}

Commit-Group "chore: Flutter project setup and dependencies" @("pubspec.yaml","pubspec.lock","analysis_options.yaml",".gitignore",".metadata","android","ios","web","linux","macos","windows")
Commit-Group "feat(models): Product and CartItem with JSON serialization" @("lib/models","lib/data")
Commit-Group "feat(state): CartProvider and FavoritesProvider (ChangeNotifier)" @("lib/providers")
Commit-Group "feat(storage): SharedPreferences cart and favorites cache" @("lib/services")
Commit-Group "feat(ui): reusable widgets (cards, badge, chips, tiles)" @("lib/widgets","lib/utils")
Commit-Group "feat(ui): registration, feed, favorites, profile and cart screens" @("lib/screens")
Commit-Group "feat(api): cloud explorer with REST API, 3 UI states and retry" @("lib/explorer")
Commit-Group "feat(vault): dark mode pre-load, username and JSON notes" @("lib/vault")
Commit-Group "feat(bloc): AuthCubit, CartBloc and BlocConsumer shop" @("lib/lw12","lib/main_lw12.dart")
Commit-Group "feat(media): geotagged photo diary (camera, gallery, GPS)" @("lib/lw13","lib/main_lw13.dart")
Commit-Group "feat(app): app entry, theme pre-load, deep links, search debounce" @("lib/main.dart")
Commit-Group "test: unit tests for providers, storage, API and BLoC" @("test")
Commit-Group "chore(branding): app icon and native splash configuration" @("assets","flutter_native_splash.yaml","flutter_launcher_icons.yaml")
Commit-Group "docs: README, defense notes and setup scripts" @("README.md","DEFENSE_LW11_KZ.md","DEFENSE_LW12_KZ.md","DEFENSE_LW13_KZ.md","DEFENSE_FINAL_KZ.md","DEFENSE_ALL_KZ.md","LW13_SETUP.md","apply_lw13_permissions.ps1","apply_final_config.ps1","install_into_project.ps1","git_commit_plan.ps1")

git add -A
git diff --cached --quiet
if ($LASTEXITCODE -ne 0) { git commit -m "chore: final polish" | Out-Null; Write-Host "committed: final polish" }

Write-Host ""
git log --oneline
Write-Host ""
Write-Host "Commits: " (git rev-list --count HEAD)
