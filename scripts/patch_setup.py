import re
import sys
from pathlib import Path


def main() -> None:
    setup_py = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("setup.py")
    text = setup_py.read_text(encoding="utf-8")

    # 1. Remove mandatory ffmpeg DLL expectation (not built with WITH_FFMPEG=OFF)
    old_ffmpeg_re = r'\[r"bin/opencv_videoio_ffmpeg\\d\{4\}%s\\\.dll" % \("_64" if is64 else ""\)\]'
    text, n_ffmpeg = re.subn(old_ffmpeg_re, "[]", text, count=1)
    assert n_ffmpeg == 1, f"ffmpeg pattern matched {n_ffmpeg} times"

    # 2. Do not fail when optional files are absent in minimal builds
    old_check = 'if not found and "gapi" not in relpath_re:'
    new_check = (
        'if not found and not any(k in relpath_re for k in '
        '("gapi", "haarcascades", "py.typed", "typing")):'
    )
    assert old_check in text, "not-found check not found in setup.py"
    text = text.replace(old_check, new_check, 1)

    # 3. Disable unconditional BUILD_OPENEXR=ON from setup.py defaults
    old_exr = '"-DBUILD_OPENEXR=ON",'
    new_exr = '"-DBUILD_OPENEXR=OFF",'
    assert old_exr in text, "BUILD_OPENEXR=ON not found in setup.py"
    text = text.replace(old_exr, new_exr, 1)

    # 4. Ninja does not accept -DCMAKE_GENERATOR_PLATFORM=x64
    old_plat = 'else ["-DCMAKE_GENERATOR_PLATFORM=x64"] if is64 and sys.platform == "win32"'
    new_plat = 'else [] if is64 and sys.platform == "win32"'
    assert old_plat in text, "CMAKE_GENERATOR_PLATFORM=x64 line not found in setup.py"
    text = text.replace(old_plat, new_plat, 1)

    setup_py.write_text(text, encoding="utf-8")
    print(f"Patched {setup_py} successfully")


if __name__ == "__main__":
    main()
