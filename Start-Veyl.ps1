$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$exe = Join-Path $root '_dist\bin\veyl\veyl.exe'
$profile = Join-Path $root '_dist\profile\veyl'
if (-not (Test-Path $exe)) { throw 'Run tools/build-veyl-preview.ps1 first' }
New-Item -ItemType Directory -Force -Path $profile | Out-Null
$prefs = Join-Path $profile 'user.js'
if (-not (Test-Path $prefs)) {
  @'
user_pref("app.update.enabled", false);
user_pref("browser.shell.checkDefaultBrowser", false);
'@ | Set-Content $prefs
}
& $exe --no-remote --profile $profile
