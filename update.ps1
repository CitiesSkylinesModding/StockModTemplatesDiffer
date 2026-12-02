Set-StrictMode -Version Latest

$ErrorActionPreference = "Stop"
$PSNativeCommandUseErrorActionPreference = $true

# Retrieve the version number from launcher-settings.json

Write-Host -ForegroundColor Blue "Detecting game version number..."

# The modding toolchain exports the game folder; fall back to Steam's default Windows location.
$gamePath = $env:CSII_INSTALLATIONPATH
if (-not $gamePath) {
    $gamePath = "C:\Program Files (x86)\Steam\steamapps\common\Cities Skylines II"
}

$launcherSettingsPath = Join-Path $gamePath "Launcher\launcher-settings.json"
if (-not (Test-Path -Path $launcherSettingsPath)) {
    Write-Host "Launcher settings file not found ($launcherSettingsPath)."
    exit 1
}

$launcherSettings = Get-Content -Path $launcherSettingsPath | Out-String | ConvertFrom-Json
$version = $launcherSettings.version

if (-not $version) {
    Write-Host "Version number not found in launcher settings."
    exit 1
}

Write-Host "Version number retrieved: $version"

# Delete previous template folders

Write-Host -ForegroundColor Blue "Deleting previous folders..."

Remove-Item -Recurse -Force -ErrorAction SilentlyContinue "dotnet"
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue "ui"

# Deploy .NET mod

Write-Host -ForegroundColor Blue "Deploying .NET mod..."

dotnet new csiimod --name StockMod --output dotnet --IncludeSetting

# Deploy UI mod

Write-Host -ForegroundColor Blue "Deploying UI mod..."

npm exec -- create-csii-ui-mod --name=StockMod --author=AuthorName

if (-not $?) {
    exit 1
}

Rename-Item -Force "StockMod" "ui"
Remove-Item -Recurse -Force "ui/node_modules"

# On Linux the toolchain's files carry the executable bit, which a Windows checkout never records.
# Line endings need nothing here: .gitattributes stores them as LF.
if ([Environment]::OSVersion.Platform -eq "Unix") {
    chmod -R a-x+X dotnet ui
}

# Ask the user to confirm changes

Write-Host -ForegroundColor Blue "Please review changes:"

git add .
git diff --staged

$confirmation = Read-Host "Do you want to proceed with committing the changes? (yes/no)"
if ($confirmation -ne "yes") {
    Write-Host "Changes not committed."
    exit 0
}

# Push the tag and commit

Write-Host -ForegroundColor Blue "Committing and pushing..."

git commit -m "chore: update templates for version $version"
git tag $version
git push origin main --tags

Write-Host -ForegroundColor Blue "Done."
