param([ValidatePattern('^veyl(?:-[a-z0-9]+)?$')][string]$PreviewName = 'veyl-next')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$source = Join-Path $root '_dist\bin\floorp'
$target = Join-Path $root "_dist\bin\$PreviewName"
$brand = Join-Path $root 'veyl-branding\native'
$kit = Join-Path $root 'veyl-branding'
if (-not (Test-Path (Join-Path $source 'floorp.exe'))) { throw 'Build the Floorp Runtime first' }
if (-not (Test-Path (Join-Path $brand 'content\about-logo.png'))) { throw 'Veyl branding source is missing' }
$runningPreview = Get-Process -Name veyl -ErrorAction SilentlyContinue |
  Where-Object { -not $_.Path -or $_.Path.StartsWith((Join-Path $root '_dist\bin\'), [StringComparison]::OrdinalIgnoreCase) }
if ($runningPreview) { throw 'Close running Veyl previews before rebuilding shared Runtime assets' }
$injector = 'import * as Injector from "./tools/src/injector.ts"; Injector.run("stage"); await Injector.injectXhtmlFromTs({devPages:true,allowBrowserHttpLoader:false});'
Push-Location $root
try {
  & deno eval -A $injector
  if ($LASTEXITCODE -ne 0) { throw 'Could not restore static Veyl page mounts' }
} finally {
  Pop-Location
}
$glue = Join-Path $source 'moz-src\browser\components\BrowserGlue.sys.mjs'
$glueSource = [IO.File]::ReadAllText($glue)
if ($glueSource -notmatch 'NoranekoStartup\.sys\.mjs') {
  $anchor = 'const lazy = {};'
  if ($glueSource.IndexOf($anchor) -ne $glueSource.LastIndexOf($anchor) -or -not $glueSource.Contains($anchor)) {
    throw 'BrowserGlue startup anchor does not match the staged Runtime'
  }
  $startup = @'
try {
  ChromeUtils.importESModule("resource://noraneko/modules/NoranekoStartup.sys.mjs");
} catch (error) {
  console.error("Veyl startup module failed:", error);
}

'@
  [IO.File]::WriteAllText($glue, $glueSource.Replace($anchor, $startup + $anchor))
}
if (Test-Path $target) {
  $resolved = (Resolve-Path -LiteralPath $target).Path
  if ($resolved -ne $target) { throw 'Unexpected output path' }
  $previewExe = Join-Path $resolved 'veyl.exe'
  $runningPreview = Get-Process -Name veyl -ErrorAction SilentlyContinue |
    Where-Object { $_.Path -eq $previewExe -or -not $_.Path }
  if ($runningPreview) { throw "Close $previewExe before rebuilding this preview" }
  foreach ($directory in 'moz-src', 'noraneko-devdir', 'installation_dir_layout') {
    $junction = Join-Path $resolved $directory
    if (Test-Path -LiteralPath $junction) {
      $item = Get-Item -LiteralPath $junction -Force
      if (-not ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Expected junction at $junction" }
      Remove-Item -LiteralPath $junction -Force
    }
  }
  Remove-Item -LiteralPath $resolved -Recurse -Force
}
New-Item -ItemType Directory -Path $target | Out-Null
Get-ChildItem -LiteralPath $source -Force |
  Where-Object { $_.Name -notin @('moz-src', 'noraneko-devdir', 'installation_dir_layout') } |
  ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $target -Recurse -Force }
# The preview deliberately has no update feed. Firefox's privacy card otherwise
# treats the failed check as a security warning even when updates are disabled.
$privacyCard = Join-Path $target 'browser\chrome\browser\content\browser\preferences\widgets\security-privacy-card.mjs'
$privacyCardSource = [IO.File]::ReadAllText($privacyCard)
$okStatusAnchor = '  #okUpdateStatus() {'
$updateElementAnchor = '  buildUpdateElement() {'
foreach ($anchor in @($okStatusAnchor, $updateElementAnchor)) {
  if (($privacyCardSource.Split([string[]]@($anchor), [StringSplitOptions]::None)).Length -ne 2) {
    throw "Privacy card anchor no longer matches the staged Runtime: $anchor"
  }
}
$privacyCardSource = $privacyCardSource.Replace(
  $okStatusAnchor,
  $okStatusAnchor + "`n    if (!Services.prefs.getBoolPref('app.update.enabled', true)) return true;"
)
$privacyCardSource = $privacyCardSource.Replace(
  $updateElementAnchor,
  $updateElementAnchor + @'

    if (!Services.prefs.getBoolPref("app.update.enabled", true)) {
      return html`<li class="status-info">
        <div>
          <p data-l10n-id="security-privacy-status-veyl-preview-update-label"></p>
          <moz-box-link
            href="https://github.com/F34R23232323/Veyl/releases"
            data-l10n-id="security-privacy-status-veyl-preview-update-button"
          ></moz-box-link>
        </div>
      </li>`;
    }
'@
)
[IO.File]::WriteAllText($privacyCard, $privacyCardSource)
$previewPreferences = Join-Path $target 'browser\localization\en-US\browser\preferences\preferences.ftl'
$previewPreferencesSource = [IO.File]::ReadAllText($previewPreferences)
if ($previewPreferencesSource.Contains('security-privacy-status-veyl-preview-update-label')) {
  throw 'Preview update strings already exist in the staged Runtime'
}
$previewPreferencesSource += @'

security-privacy-status-veyl-preview-update-label = Automatic updates are unavailable in this Veyl development preview.
security-privacy-status-veyl-preview-update-button =
  .label = Check Veyl releases
'@
[IO.File]::WriteAllText($previewPreferences, $previewPreferencesSource)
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
$sourceApp = Join-Path $source 'application.ini'
$previewApp = Join-Path $target 'browser\application.ini'
$appConfig = [IO.File]::ReadAllText($sourceApp)
foreach ($change in @(@('Vendor=Ablaze', 'Vendor=Veyl'), @('Name=Floorp', 'Name=Veyl'), @('RemotingName=floorp', 'RemotingName=veyl'), @('Profile=Floorp', 'Profile=Veyl'))) {
  if (-not $appConfig.Contains($change[0])) { throw "Runtime application.ini is missing $($change[0])" }
  $appConfig = $appConfig.Replace($change[0], $change[1])
}
[IO.File]::WriteAllText($previewApp, $appConfig)
Write-Host "Veyl preview created at $target"
