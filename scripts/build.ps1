<#
.SYNOPSIS  Build a local, double-clickable LanWhodis for Windows (PyInstaller, one folder + zip).
.EXAMPLE   powershell -File scripts\build.ps1 [-Clean] [-NoTests] [-NoZip]
Output: dist\LanWhodis\LanWhodis.exe (GUI), dist\LanWhodis\lanwhodis-cli.exe, dist\LanWhodis-<version>-win64.zip
#>
param([switch]$Clean, [switch]$NoTests, [switch]$NoZip)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$py = Join-Path $root ".venv\Scripts\python.exe"
if (-not (Test-Path $py)) {
    python -m venv .venv
    if ($LASTEXITCODE) { throw "venv creation failed" }
}
& $py -m pip install -q -e ".[gui,dev,build]"
if ($LASTEXITCODE) { throw "dependency install failed" }

if (-not $NoTests) {
    & $py -m pytest -q
    if ($LASTEXITCODE) { throw "tests failed; not building" }
}
if ($Clean) { Remove-Item -Recurse -Force build, dist -ErrorAction SilentlyContinue }

& $py -m PyInstaller --noconfirm lanwhodis.spec
if ($LASTEXITCODE) { throw "PyInstaller failed" }

$version = & $py -c "from importlib.metadata import version; print(version('lanwhodis'))"
$out = Join-Path $root "dist\LanWhodis"
# Smoke test the frozen CLI so a broken bundle (missing data files) fails the build, not the demo.
& (Join-Path $out "lanwhodis-cli.exe") --check-rules | Out-Null
if ($LASTEXITCODE) { throw "frozen CLI smoke test failed" }

if (-not $NoZip) {
    $zip = Join-Path $root "dist\LanWhodis-$version-win64.zip"
    Remove-Item $zip -ErrorAction SilentlyContinue
    Compress-Archive -Path $out -DestinationPath $zip
    Write-Host "zip:  $zip"
}
Write-Host "exe:  $out\LanWhodis.exe"
