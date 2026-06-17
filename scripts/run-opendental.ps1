# Run built OpenDental (expects Debug build output)
$root = Split-Path -Parent $PSScriptRoot
$exe = Join-Path $root "OpenDental\bin\Debug\OpenDental.exe"
if (-not (Test-Path $exe)) {
    Write-Error "OpenDental.exe not found. Run scripts\build-opendental.ps1 first."
    exit 1
}
Start-Process $exe
