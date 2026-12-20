param([ValidatePattern('^\d+\.\d+\.\d+-preview\.\d+$')][string]$Version = '0.1.0-preview.1')
$ErrorActionPreference = 'Stop'

$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$source = Join-Path $root '_dist\bin\veyl-next'
$output = Join-Path $root '_dist\releases'
$name = "Veyl-$Version-win-x64-portable"
$stage = Join-Path $output $name
$archive = Join-Path $output "$name.zip"
if (-not (Test-Path (Join-Path $source 'veyl.exe'))) { throw 'Build the Veyl preview first' }
if (Test-Path $stage) { throw "Refusing to overwrite $stage" }
if (Test-Path $archive) { throw "Refusing to overwrite $archive" }

New-Item -ItemType Directory -Force -Path $stage | Out-Null
$junctions = @('moz-src', 'noraneko-devdir', 'installation_dir_layout')
Get-ChildItem -LiteralPath $source -Force |
  Where-Object { $_.Name -notin $junctions } |
  ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $stage -Recurse -Force }
foreach ($directory in $junctions) {
  $link = Get-Item -LiteralPath (Join-Path $source $directory) -Force
  if (-not ($link.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
    throw "Expected preview junction at $($link.FullName)"
  }
  $destination = Join-Path $stage $directory
  New-Item -ItemType Directory -Path $destination | Out-Null
  Get-ChildItem -LiteralPath $link.Target -Force |
    ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $destination -Recurse -Force }
}

# A direct executable launch must not pick up the original Floorp app.ini.
Copy-Item -LiteralPath (Join-Path $stage 'browser\application.ini') -Destination (Join-Path $stage 'application.ini') -Force
@'
@echo off
setlocal
set "VEYL_PREVIEW_DIR=%~dp0"
if not exist "%VEYL_PREVIEW_DIR%profile" mkdir "%VEYL_PREVIEW_DIR%profile"
start "" "%VEYL_PREVIEW_DIR%veyl.exe" -app "%VEYL_PREVIEW_DIR%browser\application.ini" --no-remote --profile "%VEYL_PREVIEW_DIR%profile"
'@ | Set-Content -LiteralPath (Join-Path $stage 'Start-Veyl-Preview.cmd')
@'
VEYL EXPERIMENTAL PORTABLE PREVIEW

This is a development preview, not an installer or stable browser release.
The compiled Firefox Runtime still has Floorp identity in some places.
Automatic updates are unavailable. Download a newer preview manually from
https://github.com/F34R23232323/Veyl/releases

Extract the full ZIP into a writable folder, then run Start-Veyl-Preview.cmd.
The launcher creates an isolated profile in the extracted folder.
Keep the profile folder if you want to retain your preview browsing data.
'@ | Set-Content -LiteralPath (Join-Path $stage 'README-PREVIEW.txt')

Compress-Archive -LiteralPath $stage -DestinationPath $archive -CompressionLevel Optimal
Write-Host "Portable preview created at $archive"
