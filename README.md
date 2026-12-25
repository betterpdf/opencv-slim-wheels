# opencv-slim-wheels

Minimal headless OpenCV Python wheels for Windows (x64), built from `opencv/opencv-python` tag `84` (`4.10.0.84`) via GitHub Actions.

## Variants

- `core-imgproc-photo`: `-DBUILD_LIST=core,imgproc,photo,python3`
- `core-imgproc`: `-DBUILD_LIST=core,imgproc,python3`

Both variants are built with:

- `ENABLE_HEADLESS=1`, `ENABLE_CONTRIB=0`
- GUI, video I/O, image codecs, protobuf, ADE, ITT, IPP, OpenCL, LAPACK, Eigen, quirc, FlatBuffers, tests, docs, apps, and nonfree features disabled
- `CPU_BASELINE=SSE4_2`, `CPU_DISPATCH=AVX2`
- Python 3.12 (x64) with Limited API (`cp37`)
