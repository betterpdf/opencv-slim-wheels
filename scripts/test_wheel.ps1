param(
    [Parameter(Mandatory = $true)]
    [string]$WheelDir,

    [Parameter(Mandatory = $true)]
    [ValidateSet("0", "1")]
    [string]$HasPhoto,

    [string]$TempRoot = $env:RUNNER_TEMP
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

if (-not $TempRoot) {
    $TempRoot = [System.IO.Path]::GetTempPath()
}

$whl = Get-ChildItem -Path $WheelDir -Filter "opencv*.whl" | Select-Object -First 1
if (-not $whl) { throw "No wheel produced in $WheelDir" }
Write-Host "Wheel: $($whl.FullName)"

$venvDir = Join-Path $TempRoot "verify-venv"
if (Test-Path $venvDir) { Remove-Item $venvDir -Recurse -Force }
python -m venv $venvDir
if ($LASTEXITCODE -ne 0) { throw "venv creation failed" }

$vpy = Join-Path $venvDir "Scripts\python.exe"
& $vpy -m pip install --upgrade pip
if ($LASTEXITCODE -ne 0) { throw "pip upgrade failed" }
& $vpy -m pip install "numpy==2.0.2" $whl.FullName
if ($LASTEXITCODE -ne 0) { throw "wheel install failed" }

$smokeScript = Join-Path $scriptDir "smoke_test.py"
if ($HasPhoto -eq "1") {
    & $vpy $smokeScript --with-photo
} else {
    & $vpy $smokeScript
}
if ($LASTEXITCODE -ne 0) { throw "smoke test failed with exit code $LASTEXITCODE" }

$whlBytes = $whl.Length
Write-Host ("WHL size: {0:N0} bytes ({1:N2} MB)" -f $whlBytes, ($whlBytes / 1MB))

$extractDir = Join-Path $TempRoot "extract-whl"
if (Test-Path $extractDir) { Remove-Item $extractDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $extractDir | Out-Null
python -m zipfile -e $whl.FullName $extractDir
if ($LASTEXITCODE -ne 0) { throw "zipfile extract failed" }

$pyd = Get-ChildItem -Path $extractDir -Recurse -Filter "cv2.pyd" | Select-Object -First 1
if (-not $pyd) { throw "cv2.pyd not found inside wheel!" }
$pydBytes = $pyd.Length
Write-Host ("cv2.pyd raw size: {0:N0} bytes ({1:N2} MB)" -f $pydBytes, ($pydBytes / 1MB))

$zipOut = Join-Path $TempRoot "cv2.zip"
if (Test-Path $zipOut) { Remove-Item $zipOut -Force }
7z a -tzip -mx=5 -mmt=on $zipOut $pyd.FullName | Out-Null
if ($LASTEXITCODE -ne 0) { throw "7z failed with exit code $LASTEXITCODE" }
$zipBytes = (Get-Item $zipOut).Length
Write-Host ("cv2.pyd ZIP (-mx=5) size: {0:N0} bytes ({1:N2} MB)" -f $zipBytes, ($zipBytes / 1MB))

Write-Host "Wheel contents:"
Get-ChildItem -Path $extractDir -Recurse -File | ForEach-Object {
    "{0,12:N0}  {1}" -f $_.Length, $_.FullName.Substring($extractDir.Length + 1)
}
