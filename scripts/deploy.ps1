<#
.SYNOPSIS
  Deploy sov-postwar-ett1960 mod to local HoI4 for testing.

.DESCRIPTION
  Generates descriptor.mod, creates .mod file in HoI4 user directory,
  and registers the mod in the Paradox Launcher playset.

.PARAMETER PlaysetName
  Name of the playset to add the mod to. Overrides $env:HOI4_PLAYSET.

.EXAMPLE
  .\deploy.ps1
  Deploys to default playset "SOV Postwar Test"

.EXAMPLE
  $env:HOI4_PLAYSET = "WW2 Historical"
  .\deploy.ps1

.EXAMPLE
  .\deploy.ps1 -PlaysetName "My Test Playset"

.NOTES
  Requires: PowerShell 5.1+ (built into Windows 10/11)
  Encoding: UTF-8 without BOM for descriptor.mod
#>

param(
    [string]$PlaysetName = ""
)

$ErrorActionPreference = "Stop"
$script:Warnings = @()
$script:Errors = @()

# ============================================================
# HELPERS
# ============================================================

function Write-Step {
    param([string]$Message, [string]$Status)
    switch ($Status) {
        "ok"    { Write-Host "  ✓ " -ForegroundColor Green -NoNewline; Write-Host $Message }
        "warn"  { Write-Host "  ⚠ " -ForegroundColor Yellow -NoNewline; Write-Host $Message -ForegroundColor Yellow }
        "err"   { Write-Host "  ✗ " -ForegroundColor Red -NoNewline; Write-Host $Message -ForegroundColor Red }
        "info"  { Write-Host "  ℹ " -ForegroundColor Cyan -NoNewline; Write-Host $Message }
        default { Write-Host "    $Message" }
    }
}

function Get-HoI4UserDir {
    $docs = [Environment]::GetFolderPath('MyDocuments')
    $dir = Join-Path $docs "Paradox Interactive\Hearts of Iron IV"
    if (-not (Test-Path $dir)) {
        Write-Step "HoI4 user directory not found: $dir" "err"
        $script:Errors += "HoI4 user directory missing"
        return $null
    }
    return $dir
}

function Get-HoI4GameDir {
    # Try registry first
    $regPath = "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 394360"
    try {
        $installPath = (Get-ItemProperty -Path $regPath -Name "InstallLocation" -ErrorAction Stop).InstallLocation
        if (Test-Path $installPath) {
            return $installPath
        }
    } catch {
        # Registry key not found — try common paths
    }

    # Fallback: common Steam paths
    $commonPaths = @(
        "C:\Program Files (x86)\Steam\steamapps\common\Hearts of Iron IV",
        "D:\Steam\steamapps\common\Hearts of Iron IV",
        "E:\Steam\steamapps\common\Hearts of Iron IV"
    )
    foreach ($p in $commonPaths) {
        if (Test-Path $p) { return $p }
    }

    Write-Step "HoI4 game directory not found in registry or common paths" "warn"
    $script:Warnings += "HoI4 game directory not found — mod will still work if installed"
    return $null
}

# ============================================================
# MAIN
# ============================================================

Write-Host ""
Write-Host "╔══════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║   SOV Postwar ETT 1960 — Mod Deploy         ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# --- Resolve paths ---
$projectRoot = (Get-Item $PSScriptRoot).Parent.FullName
$srcDir = Join-Path $projectRoot "src"

Write-Step "Project root: $projectRoot" "info"
Write-Step "Source dir:   $srcDir" "info"

if (-not (Test-Path $srcDir)) {
    Write-Step "src/ directory not found — are we in the right project?" "err"
    exit 1
}

$userDir = Get-HoI4UserDir
if (-not $userDir) { exit 1 }
Write-Step "HoI4 user dir: $userDir" "info"

$modDir = Join-Path $userDir "mod"
if (-not (Test-Path $modDir)) {
    New-Item -ItemType Directory -Path $modDir -Force | Out-Null
    Write-Step "Created mod directory: $modDir" "ok"
}

# --- Config ---
$modName = "SOV: Postwar 1945-1960"
$modFileName = "sov_postwar_ett1960"
$modRegistryId = "mod/$modFileName.mod"
$supportedVersion = "1.19.*"
$tags = @("Alternative History", "Events", "National Focuses")
$picture = "thumbnail.png"

# --- Playset name ---
if ($PlaysetName) {
    $playsetName = $PlaysetName
} elseif ($env:HOI4_PLAYSET) {
    $playsetName = $env:HOI4_PLAYSET
} else {
    $playsetName = "SOV Postwar Test"
}
Write-Step "Target playset: $playsetName" "info"

# ============================================================
# STEP 1: Generate descriptor.mod
# ============================================================

Write-Host ""
Write-Host "--- Descriptor ---" -ForegroundColor Cyan

$descriptorPath = Join-Path $projectRoot "descriptor.mod"
$srcPathForward = $srcDir -replace '\\', '/'

# Check for ETT 1960
$ettModFile = Join-Path $modDir "ugc_1778255798.mod"
$dependencies = @()

if (Test-Path $ettModFile) {
    Write-Step "ETT 1960 found at: $ettModFile" "ok"
    # Try to extract the actual mod name from the file
    $ettContent = Get-Content $ettModFile -Raw -Encoding UTF8
    if ($ettContent -match 'name\s*=\s*"([^"]+)"') {
        $ettName = $Matches[1]
        Write-Step "ETT 1960 name: $ettName" "info"
    } else {
        $ettName = "Extended Tech Tree 1960"
    }
    $dependencies += $ettName
} else {
    Write-Step "ETT 1960 NOT FOUND — install via Steam Workshop (id: 1778255798)" "warn"
    Write-Step "  https://steamcommunity.com/sharedfiles/filedetails/?id=1778255798" "info"
    $script:Warnings += "ETT 1960 not found — mod may not work without base mod"
}

# Build descriptor content
$descriptorLines = @(
    'name="{0}"' -f $modName,
    'path="{0}"' -f $srcPathForward,
    'supported_version="{0}"' -f $supportedVersion,
    'tags={',
    ($tags | ForEach-Object { '    "{0}"' -f $_ }) -join "`n",
    '}',
    'picture="{0}"' -f $picture
)

if ($dependencies.Count -gt 0) {
    $descriptorLines += 'dependencies={'
    $descriptorLines += ($dependencies | ForEach-Object { '    "{0}"' -f $_ })
    $descriptorLines += '}'
}

# Write descriptor.mod — UTF-8 WITHOUT BOM
$descriptorContent = $descriptorLines -join "`n"
$utf8NoBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllText($descriptorPath, $descriptorContent, $utf8NoBom)
Write-Step "descriptor.mod written (UTF-8 no BOM)" "ok"

# ============================================================
# STEP 2: Create .mod file in HoI4 mod directory
# ============================================================

Write-Host ""
Write-Host "--- Mod Registration ---" -ForegroundColor Cyan

$modFilePath = Join-Path $modDir "$modFileName.mod"
$modFileLines = @(
    'name="{0}"' -f $modName,
    'path="{0}"' -f $srcPathForward,
    'supported_version="{0}"' -f $supportedVersion,
    'remote_file_id="{0}"' -f $modFileName,
    'tags={',
    ($tags | ForEach-Object { '    "{0}"' -f $_ }) -join "`n",
    '}',
    'picture="{0}"' -f $picture
)
if ($dependencies.Count -gt 0) {
    $modFileLines += 'dependencies={'
    $modFileLines += ($dependencies | ForEach-Object { '    "{0}"' -f $_ })
    $modFileLines += '}'
}

$modFileContent = $modFileLines -join "`n"
[System.IO.File]::WriteAllText($modFilePath, $modFileContent, $utf8NoBom)
Write-Step ".mod file created: $modFilePath" "ok"

# ============================================================
# STEP 3: Register in Paradox Launcher
# ============================================================

Write-Host ""
Write-Host "--- Launcher Registration ---" -ForegroundColor Cyan

$launcherSettingsPath = Join-Path $userDir "launcher-settings.json"

if (-not (Test-Path $launcherSettingsPath)) {
    Write-Step "launcher-settings.json not found — creating new" "warn"
    $settings = @{
        mods = @()
        playsets = @{
            playsets = @()
        }
    }
} else {
    try {
        $rawJson = Get-Content $launcherSettingsPath -Raw -Encoding UTF8
        $settings = $rawJson | ConvertFrom-Json -Depth 10
    } catch {
        Write-Step "Failed to parse launcher-settings.json: $_" "err"
        Write-Step "Backing up and creating new" "warn"
        Copy-Item $launcherSettingsPath "$launcherSettingsPath.bak" -Force
        $settings = @{
            mods = @()
            playsets = @{
                playsets = @()
            }
        }
    }
}

# Ensure mods array exists
if (-not $settings.mods) {
    $settings | Add-Member -MemberType NoteProperty -Name "mods" -Value @() -Force
}

# Check if mod entry already exists
$existingMod = $settings.mods | Where-Object { $_.gameRegistryId -eq $modRegistryId }
if ($existingMod) {
    $existingMod.enabled = $true
    Write-Step "Mod already registered — enabled" "ok"
} else {
    $newMod = @{
        displayName = $modName
        enabled = $true
        gameRegistryId = $modRegistryId
        steamId = $null
    }
    $settings.mods += $newMod
    Write-Step "Mod added to launcher mods list" "ok"
}

# Ensure playsets container
if (-not $settings.playsets) {
    $settings | Add-Member -MemberType NoteProperty -Name "playsets" -Value @{} -Force
}
if (-not $settings.playsets.playsets) {
    $settings.playsets | Add-Member -MemberType NoteProperty -Name "playsets" -Value @() -Force
}

# Find or create playset
$playsets = [System.Collections.ArrayList]@($settings.playsets.playsets)
$targetPlayset = $null
foreach ($ps in $playsets) {
    if ($ps.name -eq $playsetName) {
        $targetPlayset = $ps
        break
    }
}

if ($targetPlayset) {
    Write-Step "Playset '$playsetName' found" "ok"
} else {
    $playsetId = [guid]::NewGuid().ToString()
    $targetPlayset = @{
        id = $playsetId
        name = $playsetName
        mods = @()
    }
    $playsets.Add($targetPlayset) | Out-Null
    Write-Step "Playset '$playsetName' created (id: $playsetId)" "ok"
}

# Add mod to playset mods array
if (-not $targetPlayset.mods) {
    $targetPlayset | Add-Member -MemberType NoteProperty -Name "mods" -Value @() -Force
}
$playsetMods = [System.Collections.ArrayList]@($targetPlayset.mods)
if ($modRegistryId -notin $playsetMods) {
    $playsetMods.Add($modRegistryId) | Out-Null
    $targetPlayset.mods = $playsetMods.ToArray()
    Write-Step "Mod added to playset '$playsetName'" "ok"
} else {
    Write-Step "Mod already in playset '$playsetName'" "ok"
}

# Update playsets array
$settings.playsets.playsets = $playsets.ToArray()

# Set as active playset
$settings | Add-Member -MemberType NoteProperty -Name "activePlaysetId" -Value $targetPlayset.id -Force
Write-Step "Playset '$playsetName' set as active" "ok"

# Save JSON
try {
    $jsonOutput = $settings | ConvertTo-Json -Depth 10
    [System.IO.File]::WriteAllText($launcherSettingsPath, $jsonOutput, $utf8NoBom)
    Write-Step "launcher-settings.json saved" "ok"
} catch {
    Write-Step "Failed to save launcher-settings.json: $_" "err"
    $script:Errors += "Could not write launcher-settings.json — is the launcher running?"
}

# ============================================================
# SUMMARY
# ============================================================

Write-Host ""
Write-Host "╔══════════════════════════════════════════════╗" -ForegroundColor $(if ($script:Errors.Count -gt 0) { "Red" } else { "Green" })
Write-Host "║   Deploy " -ForegroundColor $(if ($script:Errors.Count -gt 0) { "Red" } else { "Green" }) -NoNewline

if ($script:Errors.Count -eq 0) {
    Write-Host "Complete ✓" -ForegroundColor Green
} else {
    Write-Host "Complete with errors ✗" -ForegroundColor Red
}

Write-Host "╚══════════════════════════════════════════════╝" -ForegroundColor $(if ($script:Errors.Count -gt 0) { "Red" } else { "Green" })
Write-Host ""

Write-Host "  Descriptor:  " -NoNewline -ForegroundColor Gray
Write-Host $descriptorPath -ForegroundColor White
Write-Host "  Mod file:    " -NoNewline -ForegroundColor Gray
Write-Host $modFilePath -ForegroundColor White
Write-Host "  Playset:     " -NoNewline -ForegroundColor Gray
Write-Host $playsetName -ForegroundColor White
Write-Host "  Launcher:    " -NoNewline -ForegroundColor Gray
Write-Host $launcherSettingsPath -ForegroundColor White
Write-Host ""

if ($script:Warnings.Count -gt 0) {
    Write-Host "Warnings:" -ForegroundColor Yellow
    foreach ($w in $script:Warnings) {
        Write-Host "  ⚠ $w" -ForegroundColor Yellow
    }
    Write-Host ""
}

if ($script:Errors.Count -gt 0) {
    Write-Host "Errors:" -ForegroundColor Red
    foreach ($e in $script:Errors) {
        Write-Host "  ✗ $e" -ForegroundColor Red
    }
    Write-Host ""
    exit 1
}

Write-Host "Next: " -ForegroundColor Cyan -NoNewline
Write-Host "Restart Paradox Launcher and launch HoI4" -ForegroundColor White
Write-Host ""
