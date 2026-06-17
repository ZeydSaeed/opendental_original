# Build OpenDental from source (Debug|x86)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$msbuild = "C:\BuildTools\MSBuild\Current\Bin\MSBuild.exe"
if (-not (Test-Path $msbuild)) {
    $msbuild = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -requires Microsoft.Component.MSBuild -find "MSBuild\**\Bin\MSBuild.exe" | Select-Object -First 1
}
if (-not $msbuild) { throw "MSBuild not found. Install Visual Studio 2022 Build Tools." }

$trial = "C:\Program Files (x86)\Open Dental"
$external = Join-Path $root "ExternalDlls"
$req = Join-Path $root "Required dlls"
New-Item -ItemType Directory -Force -Path $external | Out-Null
$dlls = @('Bridges.dll','CDT.dll','ImagingDeviceManager.dll','ODApi.dll','VirtualWeb.dll','Direct2dWrapper.dll','ODCrypt.dll','EHR.dll')
foreach ($d in $dlls) {
    Copy-Item (Join-Path $trial $d) $external -Force -ErrorAction SilentlyContinue
}
Copy-Item (Join-Path $req "OpenDentalHelp.dll") $external -Force -ErrorAction SilentlyContinue

& $msbuild (Join-Path $root "OpenDental\OpenDental.csproj") /p:Configuration=Debug /p:Platform=x86 /m /v:minimal
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$bin = Join-Path $root "OpenDental\bin\Debug"
Copy-Item (Join-Path $root "FreeDentalConfig.xml") $bin -Force
Copy-Item (Join-Path $req "Hunspellx86.dll"),(Join-Path $req "Hunspellx64.dll"),(Join-Path $req "NHunspell.dll") $bin -Force -ErrorAction SilentlyContinue
$native = @('Direct2dWrapper.dll','WebView2Loader.dll','vcruntime140.dll','freeglut.dll','Tao.OpenGl.dll','Tao.FreeGlut.dll','Tao.Platform.Windows.dll','SharpDX.dll','SharpDX.Direct3D9.dll','SharpDX.Mathematics.dll','Dicom.Native.dll','Microsoft.DirectX.dll','Microsoft.DirectX.Direct3D.dll','Microsoft.DirectX.Direct3DX.dll')
foreach ($n in $native) { Copy-Item (Join-Path $trial $n) $bin -Force -ErrorAction SilentlyContinue }

# Sparks3D — required for the 3D graphical tooth chart (DirectX 11)
$sparksDest = Join-Path $bin "Sparks3D"
New-Item -ItemType Directory -Force -Path $sparksDest | Out-Null
$sparksSrc = Join-Path $req "Sparks3D"
if (-not (Test-Path (Join-Path $sparksSrc "Sparks3D.dll")) -and (Test-Path (Join-Path $trial "Sparks3D"))) {
    $sparksSrc = Join-Path $trial "Sparks3D"
}
if (Test-Path $sparksSrc) {
    Copy-Item (Join-Path $sparksSrc "*") $sparksDest -Force -ErrorAction SilentlyContinue
    Write-Host "Sparks3D copied to $sparksDest"
} else {
    Write-Warning "Sparks3D folder not found. Tooth chart will fall back to 2D/DirectX9."
}

Write-Host "Build complete: $bin\OpenDental.exe"
