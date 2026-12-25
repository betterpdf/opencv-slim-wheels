param(
    [Parameter(Mandatory = $true)]
    [string]$SourceDir,

    [Parameter(Mandatory = $true)]
    [string]$BuildList
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

python (Join-Path $scriptDir "patch_setup.py") (Join-Path $SourceDir "setup.py")
if ($LASTEXITCODE -ne 0) { throw "patch_setup.py failed with exit code $LASTEXITCODE" }

$env:ENABLE_HEADLESS = "1"
$env:ENABLE_CONTRIB = "0"
$env:CI_BUILD = "0"
$env:CMAKE_GENERATOR = "Ninja"

$env:CMAKE_ARGS = @(
    "-DCMAKE_BUILD_TYPE=Release"
    "-DBUILD_LIST=$BuildList"
    "-DWITH_IPP=OFF"
    "-DWITH_OPENCL=OFF"
    "-DWITH_DIRECTX=OFF"
    "-DWITH_MSMF=OFF"
    "-DWITH_DSHOW=OFF"
    "-DWITH_FFMPEG=OFF"
    "-DWITH_GSTREAMER=OFF"
    "-DWITH_JPEG=OFF"
    "-DWITH_PNG=OFF"
    "-DWITH_TIFF=OFF"
    "-DWITH_WEBP=OFF"
    "-DWITH_OPENJPEG=OFF"
    "-DWITH_JASPER=OFF"
    "-DWITH_OPENEXR=OFF"
    "-DWITH_IMGCODEC_HDR=OFF"
    "-DWITH_IMGCODEC_SUNRASTER=OFF"
    "-DWITH_IMGCODEC_PXM=OFF"
    "-DWITH_IMGCODEC_PFM=OFF"
    "-DWITH_PROTOBUF=OFF"
    "-DBUILD_PROTOBUF=OFF"
    "-DWITH_ADE=OFF"
    "-DWITH_ITT=OFF"
    "-DWITH_LAPACK=OFF"
    "-DWITH_EIGEN=OFF"
    "-DWITH_QUIRC=OFF"
    "-DWITH_FLATBUFFERS=OFF"
    "-DBUILD_TESTS=OFF"
    "-DBUILD_PERF_TESTS=OFF"
    "-DBUILD_EXAMPLES=OFF"
    "-DBUILD_DOCS=OFF"
    "-DBUILD_JAVA=OFF"
    "-DBUILD_opencv_apps=OFF"
    "-DBUILD_opencv_js=OFF"
    "-DCV_TRACE=OFF"
    "-DOPENCV_ENABLE_NONFREE=OFF"
    "-DCPU_BASELINE=SSE4_2"
    "-DCPU_DISPATCH=AVX2"
    "-DWITH_WIN32UI=OFF"
    "-DWITH_QT=OFF"
    "-DWITH_GTK=OFF"
) -join " "

Write-Host "CMAKE_GENERATOR=$env:CMAKE_GENERATOR"
Write-Host "CMAKE_ARGS=$env:CMAKE_ARGS"

Push-Location $SourceDir
try {
    New-Item -ItemType Directory -Force -Path "wheelhouse" | Out-Null
    python setup.py bdist_wheel --py-limited-api=cp37 --dist-dir=wheelhouse -v
    if ($LASTEXITCODE -ne 0) { throw "setup.py bdist_wheel failed with exit code $LASTEXITCODE" }
}
finally {
    Pop-Location
}
