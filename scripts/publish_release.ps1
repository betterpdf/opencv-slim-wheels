param(
    [Parameter(Mandatory = $true)]
    [string]$WheelDir,
    [Parameter(Mandatory = $true)]
    [string]$Tag
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

if (-not (Test-Path -LiteralPath $WheelDir)) {
    throw "Wheel directory not found: $WheelDir"
}

$wheels = @(Get-ChildItem -LiteralPath $WheelDir -Filter "opencv_python_headless-*.whl" -File)
if ($wheels.Count -ne 1) {
    throw "Expected exactly 1 wheel in $WheelDir, found $($wheels.Count)"
}

$wheel = $wheels[0]
$hash = (Get-FileHash -LiteralPath $wheel.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
$sumsPath = Join-Path $wheel.DirectoryName "SHA256SUMS.txt"
"$hash  $($wheel.Name)" | Set-Content -LiteralPath $sumsPath -Encoding ascii -NoNewline
"`n" | Add-Content -LiteralPath $sumsPath -Encoding ascii -NoNewline

Write-Host "Wheel: $($wheel.Name) ($($wheel.Length) bytes)"
Write-Host "SHA256: $hash"

$exists = $true
try {
    & gh release view $Tag --json tagName *> $null
    if ($LASTEXITCODE -ne 0) { $exists = $false }
} catch {
    $exists = $false
}

if ($exists) {
    Write-Host "Updating existing release $Tag..."
    & gh release upload $Tag $wheel.FullName $sumsPath --clobber
    if ($LASTEXITCODE -ne 0) { throw "gh release upload failed" }
} else {
    Write-Host "Creating release $Tag..."
    & gh release create $Tag $wheel.FullName $sumsPath `
        --title $Tag `
        --notes "Minimal headless OpenCV 4.10.0.84 Windows x64 wheel (core, imgproc, photo)."
    if ($LASTEXITCODE -ne 0) { throw "gh release create failed" }
}

Write-Host "Release $Tag published successfully."
