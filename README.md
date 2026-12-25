# opencv-slim-wheels

Minimal headless OpenCV Python wheels for Windows (x64), built from `opencv/opencv-python` tag `84` (`4.10.0.84`) via GitHub Actions.

## Variants

- `core-imgproc-photo`: `-DBUILD_LIST=core,imgproc,photo,python3`
- `core-imgproc`: `-DBUILD_LIST=core,imgproc,python3`

Both variants are built with:

- `ENABLE_HEADLESS=1`, `ENABLE_CONTRIB=0`
- GUI, video I/O, image codecs, protobuf, ADE, ITT, IPP, OpenCL, LAPACK, Eigen, quirc, FlatBuffers, tests, docs, apps, and nonfree features disabled
- `CPU_BASELINE=SSE4_2`, `CPU_DISPATCH=AVX2`
- Windows Server 2022 (MSVC 2022, Ninja), Python 3.12 (x64) with Limited API (`cp37`)

## Repository layout

- `.github/workflows/build-wheels.yml` — thin CI orchestration workflow
- `scripts/build_wheel.ps1` — patches `setup.py`, configures CMake options, and builds the wheel
- `scripts/patch_setup.py` — minimal `setup.py` adjustments for headless Ninja builds
- `scripts/test_wheel.ps1` — installs the wheel in a clean venv, runs smoke tests, and reports sizes
- `scripts/smoke_test.py` — OpenCV runtime smoke test and build info printout
