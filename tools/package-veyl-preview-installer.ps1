param([ValidatePattern('^\d+\.\d+\.\d+-preview\.\d+$')][string]$Version = '0.1.0-preview.1')
$ErrorActionPreference = 'Stop'

$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$stage = Join-Path $root "_dist\releases\Veyl-$Version-win-x64-portable"
$output = Join-Path $root "_dist\releases\Veyl-$Version-win-x64-installer.exe"
$script = Join-Path $root 'static\installers\veyl-preview.nsi'
$nsis = Join-Path $env:USERPROFILE '.mozbuild\nsis\bin\makensis.exe'
if (-not (Test-Path (Join-Path $stage 'veyl.exe'))) { throw 'Build the portable preview first' }
if (-not (Test-Path (Join-Path $stage 'browser\application.ini'))) { throw 'Portable preview lacks application.ini' }
if (Test-Path $output) { throw "Refusing to overwrite $output" }
if (-not (Test-Path $nsis)) { throw "NSIS compiler is missing: $nsis" }

& $nsis "/DSOURCE=$stage" "/DOUTPUT=$output" "/DVERSION=$Version" $script
if ($LASTEXITCODE -ne 0) { throw 'NSIS installer build failed' }
$installer = Get-Item -LiteralPath $output
if ($installer.Length -lt 1000000) { throw 'Installer is unexpectedly small' }
if ($installer.VersionInfo.ProductName -ne 'Veyl Preview') { throw 'Installer PE product name is incorrect' }
Write-Host "Experimental preview installer created at $output"
