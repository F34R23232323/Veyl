param([ValidatePattern('^veyl(?:-[a-z0-9]+)?$')][string]$PreviewName = 'veyl-next')
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$exe = Join-Path $root "_dist\bin\$PreviewName\veyl.exe"
$app = Join-Path $root "_dist\bin\$PreviewName\browser\application.ini"
$profile = Join-Path $root "_dist\profile\$PreviewName"
if (-not (Test-Path $exe)) { throw 'Run tools/build-veyl-preview.ps1 first' }
if (-not (Test-Path $app)) { throw 'Rebuild the Veyl preview to create browser/application.ini' }
New-Item -ItemType Directory -Force -Path $profile | Out-Null
$prefs = Join-Path $profile 'user.js'
if (-not (Test-Path $prefs)) {
  @'
user_pref("browser.shell.checkDefaultBrowser", false);
'@ | Set-Content $prefs
}
$userPrefs = [IO.File]::ReadAllText($prefs)
$updatePref = 'user_pref("app.update.enabled", false);'
if ($userPrefs -match 'user_pref\("app\.update\.enabled",\s*(?:true|false)\);') {
  $userPrefs = [regex]::Replace($userPrefs, 'user_pref\("app\.update\.enabled",\s*(?:true|false)\);', $updatePref)
} else {
  $userPrefs = $userPrefs.TrimEnd() + [Environment]::NewLine + $updatePref + [Environment]::NewLine
}
[IO.File]::WriteAllText($prefs, $userPrefs)
& $exe -app $app --no-remote --profile $profile
