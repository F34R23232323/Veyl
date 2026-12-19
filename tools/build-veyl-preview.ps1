$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$source = Join-Path $root '_dist\bin\floorp'
$target = Join-Path $root '_dist\bin\veyl'
$brand = 'C:\TayCode\Browser\Veyl\firefox\browser\branding\veyl'
$kit = 'C:\TayCode\Browser\Veyl\branding'
if (-not (Test-Path (Join-Path $source 'floorp.exe'))) { throw 'Build the Floorp Runtime first' }
if (-not (Test-Path (Join-Path $brand 'content\about-logo.png'))) { throw 'Veyl branding source is missing' }
if (Test-Path $target) {
  $resolved = (Resolve-Path -LiteralPath $target).Path
  if ($resolved -ne 'C:\TayCode\Browser\VeylV2\_dist\bin\veyl') { throw 'Unexpected output path' }
  Remove-Item -LiteralPath $resolved -Recurse -Force
}
New-Item -ItemType Directory -Path $target | Out-Null
Get-ChildItem -LiteralPath $source -Force |
  Where-Object { $_.Name -notin @('moz-src', 'noraneko-devdir', 'installation_dir_layout') } |
  ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $target -Recurse -Force }
foreach ($directory in 'moz-src', 'noraneko-devdir', 'installation_dir_layout') {
  New-Item -ItemType Junction -Path (Join-Path $target $directory) -Target (Join-Path $source $directory) | Out-Null
}
$content = Join-Path $target 'browser\chrome\browser\content\branding'
Copy-Item (Join-Path $brand 'content\about*') $content -Force
Copy-Item (Join-Path $brand 'content\firefox-wordmark.svg') $content -Force
foreach ($size in 16,32,48,64,128) {
  Copy-Item (Join-Path $brand "default$size.png") (Join-Path $content "icon$size.png") -Force
}
Copy-Item (Join-Path $kit 'veyl-wallpaper-dark.png') (Join-Path $content 'floorp-background.png') -Force
foreach ($name in 'VisualElements_150.png', 'VisualElements_70.png', 'PrivateBrowsing_150.png', 'PrivateBrowsing_70.png') {
  Copy-Item (Join-Path $brand $name) (Join-Path $target "browser\VisualElements\$name") -Force
}
Copy-Item (Join-Path $brand 'veyl.VisualElementsManifest.xml') (Join-Path $target 'firefox.VisualElementsManifest.xml') -Force
Copy-Item (Join-Path $brand 'private_browsing.VisualElementsManifest.xml') (Join-Path $target 'private_browsing.VisualElementsManifest.xml') -Force
$locale = Join-Path $target 'browser\localization\en-US\branding'
Copy-Item (Join-Path $brand 'locales\en-US\brand.ftl') $locale -Force
$oldLocale = Join-Path $target 'browser\chrome\en-US\locale\branding'
(Get-Content (Join-Path $oldLocale 'brand.dtd') -Raw).Replace('Floorp', 'Veyl').Replace('Ablaze', 'Veyl') |
  Set-Content (Join-Path $oldLocale 'brand.dtd')
Copy-Item (Join-Path $brand 'locales\en-US\brand.properties') $oldLocale -Force
$exe = Join-Path $target 'floorp.exe'
node (Join-Path $root 'tools\set-veyl-exe.cjs') $exe (Join-Path $kit 'veyl.ico')
if ($LASTEXITCODE -ne 0) { throw 'PE branding failed' }
Copy-Item $exe (Join-Path $target 'veyl.exe') -Force
Write-Host "Veyl preview created at $target"
