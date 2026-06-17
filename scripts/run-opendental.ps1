# Run built OpenDental (expects Debug build output)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$exe = Join-Path $root "OpenDental\bin\Debug\OpenDental.exe"
$bin = Join-Path $root "OpenDental\bin\Debug"
if (-not (Test-Path $exe)) {
    Write-Error "OpenDental.exe not found. Run scripts\build-opendental.ps1 first."
    exit 1
}

# Ensure Sparks3D plugin is present for 3D tooth chart
$sparksDest = Join-Path $bin "Sparks3D"
$sparksDll = Join-Path $sparksDest "Sparks3D.dll"
if (-not (Test-Path $sparksDll)) {
    $req = Join-Path $root "Required dlls\Sparks3D"
    $trial = Join-Path ${env:ProgramFiles(x86)} "Open Dental\Sparks3D"
    $sparksSrc = if (Test-Path (Join-Path $req "Sparks3D.dll")) { $req } elseif (Test-Path (Join-Path $trial "Sparks3D.dll")) { $trial } else { $null }
    if ($sparksSrc) {
        New-Item -ItemType Directory -Force -Path $sparksDest | Out-Null
        Copy-Item (Join-Path $sparksSrc "*") $sparksDest -Force
        Write-Host "Sparks3D copied for 3D tooth chart."
    } else {
        Write-Warning "Sparks3D not found. Chart will use 2D fallback."
    }
}

Start-Process $exe -WorkingDirectory $bin
